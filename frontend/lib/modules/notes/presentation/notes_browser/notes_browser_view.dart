import 'package:flutter/material.dart';
import 'package:frontend/modules/notes/application/folder/note_folder_read_model.dart';
import 'package:frontend/modules/notes/application/note/note_read_model.dart';
import 'package:frontend/modules/notes/presentation/note_tile_view.dart';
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

  /// New note in the selected folder.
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
      onRenameFolder: selectedFolder == null
          ? null
          : () => onRenameFolder(selectedFolder),
      onDeleteFolder: selectedFolder == null
          ? null
          : () => onDeleteFolder(selectedFolder),
    );
    // On wide screens the folder sidebar is drawn by NotesShellContainer,
    // so it stays on screen when a note is opened.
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

    // Floating "new note" button, in the same place as the catalog's
    // add-item one (which AppShellView hides on notes routes). A nested
    // Scaffold, transparent, just to place it.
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
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
      child: Row(
        children: [
          for (final folder in folders) ...[
            ChoiceChip(
              key: ValueKey('folder-${folder.id}'),
              avatar: const Icon(Pixel.folder, size: 18),
              label: Text(folder.name),
              // Selection shows as the chip's background only.
              showCheckmark: false,
              selected: folder.id == selectedFolderId,
              onSelected: (_) => onFolderSelected(folder.id),
            ),
            const SizedBox(width: 8),
          ],
          ActionChip(
            key: const ValueKey('new-folder'),
            avatar: const Icon(Pixel.folderplus, size: 18),
            label: const Text('New folder'),
            onPressed: onNewFolder,
          ),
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
    required this.onRenameFolder,
    required this.onDeleteFolder,
  });

  final String folderName;
  final List<NoteReadModel> notes;
  final bool loading;
  final void Function(NoteReadModel note) onNoteTap;
  final void Function(NoteReadModel note) onTogglePin;
  final VoidCallback? onRenameFolder;
  final VoidCallback? onDeleteFolder;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return ListView(
      // Bottom room for the floating "new note" button.
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 96),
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
        if (loading)
          const Padding(
            padding: EdgeInsets.all(24),
            child: Center(child: CircularProgressIndicator()),
          )
        else if (notes.isEmpty)
          const Padding(
            padding: EdgeInsets.all(24),
            child: Center(child: Text('No notes in this folder.')),
          )
        else
          for (final note in notes)
            NoteTileView(
              key: ValueKey(note.id),
              note: note,
              onTap: () => onNoteTap(note),
              onTogglePin: () => onTogglePin(note),
            ),
      ],
    );
  }
}
