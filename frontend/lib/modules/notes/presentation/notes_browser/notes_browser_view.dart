import 'package:core/modules/notes/domain/value_objects/note_importance.dart';
import 'package:flutter/material.dart';
import 'package:frontend/modules/notes/application/folder/note_folder_read_model.dart';
import 'package:frontend/modules/notes/application/note/note_read_model.dart';
import 'package:frontend/modules/notes/presentation/note_card_view.dart';
import 'package:pixelarticons/pixel.dart';

const notesBrowserWideBreakpoint = 700.0;

bool isNotesWideLayout(BuildContext context) =>
    MediaQuery.sizeOf(context).width >= notesBrowserWideBreakpoint;

class NotesBrowserView extends StatelessWidget {
  const NotesBrowserView({
    required this.folders,
    required this.selectedFolderId,
    required this.notes,
    required this.notesLoading,
    required this.onFolderSelected,
    required this.onNoteTap,
    required this.onTogglePin,
    required this.onImportanceChanged,
    required this.onReorder,
    required this.onNewNote,
    required this.onNewFolder,
    required this.onRenameFolder,
    required this.onDeleteFolder,
    super.key,
  });

  final List<NoteFolderReadModel> folders;
  final String? selectedFolderId;
  final List<NoteReadModel> notes;
  final bool notesLoading;
  final ValueChanged<String> onFolderSelected;
  final void Function(NoteReadModel note) onNoteTap;
  final void Function(NoteReadModel note) onTogglePin;
  final void Function(NoteReadModel note, NoteImportance importance)
  onImportanceChanged;

  final void Function(int oldIndex, int newIndex) onReorder;

  final VoidCallback onNewNote;
  final VoidCallback onNewFolder;
  final void Function(NoteFolderReadModel folder) onRenameFolder;
  final void Function(NoteFolderReadModel folder) onDeleteFolder;

  @override
  Widget build(BuildContext context) {
    if (folders.isEmpty) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('No folders yet.'),
            const SizedBox(height: 16),
            FilledButton.icon(
              onPressed: onNewFolder,
              icon: const Icon(Pixel.folderplus),
              label: const Text('New folder'),
            ),
          ],
        ),
      );
    }
    final selectedFolder = _selectedFolder;
    final notesPane = _NotesPane(
      folderName: selectedFolder?.name ?? '',
      notes: notes,
      loading: notesLoading,
      onNoteTap: onNoteTap,
      onTogglePin: onTogglePin,
      onImportanceChanged: onImportanceChanged,
      onReorder: onReorder,
      onRenameFolder: selectedFolder == null
          ? null
          : () => onRenameFolder(selectedFolder),
      onDeleteFolder: selectedFolder == null
          ? null
          : () => onDeleteFolder(selectedFolder),
    );
    final body = isNotesWideLayout(context)
        ? notesPane
        : Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _FolderChips(
                folders: folders,
                selectedFolderId: selectedFolderId,
                onFolderSelected: onFolderSelected,
                onNewFolder: onNewFolder,
              ),
              Expanded(child: notesPane),
            ],
          );
    if (selectedFolder == null) return body;

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: body,
      floatingActionButton: FloatingActionButton(
        key: const ValueKey('new-note'),
        onPressed: onNewNote,
        tooltip: 'New note',
        child: const Icon(Pixel.fileplus),
      ),
    );
  }

  NoteFolderReadModel? get _selectedFolder {
    for (final folder in folders) {
      if (folder.id == selectedFolderId) return folder;
    }
    return null;
  }
}

class _FolderChips extends StatelessWidget {
  const _FolderChips({
    required this.folders,
    required this.selectedFolderId,
    required this.onFolderSelected,
    required this.onNewFolder,
  });

  final List<NoteFolderReadModel> folders;
  final String? selectedFolderId;
  final ValueChanged<String> onFolderSelected;
  final VoidCallback onNewFolder;

  @override
  Widget build(BuildContext context) {
    final sorted = [...folders]
      ..sort((a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()));
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
      child: Row(
        children: [
          ActionChip(
            key: const ValueKey('new-folder'),
            avatar: const Icon(Pixel.folderplus, size: 18),
            label: const Text('New folder'),
            onPressed: onNewFolder,
          ),
          for (final folder in sorted) ...[
            const SizedBox(width: 8),
            ChoiceChip(
              key: ValueKey('folder-${folder.id}'),
              avatar: const Icon(Pixel.folder, size: 18),
              label: Text(folder.name),
              showCheckmark: false,
              selected: folder.id == selectedFolderId,
              onSelected: (_) => onFolderSelected(folder.id),
            ),
          ],
        ],
      ),
    );
  }
}

class _NotesPane extends StatelessWidget {
  const _NotesPane({
    required this.folderName,
    required this.notes,
    required this.loading,
    required this.onNoteTap,
    required this.onTogglePin,
    required this.onImportanceChanged,
    required this.onReorder,
    required this.onRenameFolder,
    required this.onDeleteFolder,
  });

  final String folderName;
  final List<NoteReadModel> notes;
  final bool loading;
  final void Function(NoteReadModel note) onNoteTap;
  final void Function(NoteReadModel note) onTogglePin;
  final void Function(NoteReadModel note, NoteImportance importance)
  onImportanceChanged;
  final void Function(int oldIndex, int newIndex) onReorder;
  final VoidCallback? onRenameFolder;
  final VoidCallback? onDeleteFolder;

  static const _padding = EdgeInsets.fromLTRB(16, 16, 16, 96);

  @override
  Widget build(BuildContext context) {
    final header = _header(Theme.of(context));
    if (loading || notes.isEmpty) {
      return ListView(
        padding: _padding,
        children: [
          header,
          Padding(
            padding: const EdgeInsets.all(24),
            child: Center(
              child: loading
                  ? const CircularProgressIndicator()
                  : const Text('No notes in this folder.'),
            ),
          ),
        ],
      );
    }
    return CustomScrollView(
      slivers: [
        SliverPadding(
          padding: _padding,
          sliver: SliverMainAxisGroup(
            slivers: [
              SliverToBoxAdapter(child: header),
              SliverGrid.builder(
                gridDelegate: noteCardGridDelegate,
                itemCount: notes.length,
                itemBuilder: (context, index) => _DraggableNoteCard(
                  key: ValueKey(notes[index].id),
                  note: notes[index],
                  index: index,
                  onTap: () => onNoteTap(notes[index]),
                  onTogglePin: () => onTogglePin(notes[index]),
                  onImportanceChanged: (importance) =>
                      onImportanceChanged(notes[index], importance),
                  onReorder: onReorder,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _header(ThemeData theme) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Flexible(
              child: Text(
                folderName,
                style: theme.textTheme.headlineSmall?.copyWith(
                  color: theme.colorScheme.primary,
                ),
              ),
            ),
            if (onRenameFolder != null)
              IconButton(
                key: const ValueKey('rename-folder'),
                onPressed: onRenameFolder,
                icon: const Icon(Pixel.edit, size: 20),
                tooltip: 'Rename folder',
              ),
            if (onDeleteFolder != null)
              IconButton(
                key: const ValueKey('delete-folder'),
                onPressed: onDeleteFolder,
                icon: const Icon(Pixel.trash, size: 20),
                tooltip: 'Delete folder',
              ),
          ],
        ),
        const SizedBox(height: 4),
        Text(
          loading
              ? ' '
              : '${notes.length} ${notes.length == 1 ? 'note' : 'notes'}',
          style: theme.textTheme.bodySmall?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 12),
      ],
    );
  }
}

class _DraggableNoteCard extends StatelessWidget {
  const _DraggableNoteCard({
    required this.note,
    required this.index,
    required this.onTap,
    required this.onTogglePin,
    required this.onImportanceChanged,
    required this.onReorder,
    super.key,
  });

  final NoteReadModel note;
  final int index;
  final VoidCallback onTap;
  final VoidCallback onTogglePin;
  final ValueChanged<NoteImportance> onImportanceChanged;
  final void Function(int oldIndex, int newIndex) onReorder;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return LayoutBuilder(
      builder: (context, constraints) {
        final size = constraints.biggest;
        Widget card({Widget? leading, bool highlighted = false}) =>
            NoteCardView(
              note: note,
              onTap: onTap,
              onTogglePin: onTogglePin,
              onImportanceChanged: onImportanceChanged,
              leading: leading,
              highlighted: highlighted,
            );
        final feedback = Material(
          type: MaterialType.transparency,
          child: SizedBox.fromSize(
            size: size,
            child: Opacity(opacity: 0.9, child: card()),
          ),
        );
        final placeholder = Opacity(opacity: 0.3, child: card());
        final handle = Draggable<int>(
          key: ValueKey('drag-${note.id}'),
          data: index,
          feedback: feedback,
          child: MouseRegion(
            cursor: SystemMouseCursors.grab,
            child: Tooltip(
              message: 'Drag to reorder',
              child: Icon(
                Pixel.draganddrop,
                size: 18,
                color: theme.colorScheme.onSurfaceVariant.withValues(
                  alpha: 0.6,
                ),
              ),
            ),
          ),
        );
        return DragTarget<int>(
          onWillAcceptWithDetails: (details) => details.data != index,
          onAcceptWithDetails: (details) => onReorder(details.data, index),
          builder: (context, candidates, _) => LongPressDraggable<int>(
            data: index,
            feedback: feedback,
            childWhenDragging: placeholder,
            child: card(leading: handle, highlighted: candidates.isNotEmpty),
          ),
        );
      },
    );
  }
}
