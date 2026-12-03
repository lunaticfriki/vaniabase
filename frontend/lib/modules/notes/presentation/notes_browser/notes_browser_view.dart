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
    super.key,
  });

  final List<NoteFolderReadModel> folders;
  final String? selectedFolderId;
  final List<NoteReadModel> notes;
  final bool notesLoading;
  final ValueChanged<String> onFolderSelected;
  final void Function(NoteReadModel note) onNoteTap;

  @override
  Widget build(BuildContext context) {
    if (folders.isEmpty) {
      return const Center(child: Text('No folders yet.'));
    }
    final notesPane = _NotesPane(
      folderName: _selectedFolderName,
      notes: notes,
      loading: notesLoading,
      onNoteTap: onNoteTap,
    );
    // On wide screens the folder sidebar is drawn by NotesShellContainer,
    // so it stays on screen when a note is opened.
    if (isNotesWideLayout(context)) return notesPane;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _FolderChips(
          folders: folders,
          selectedFolderId: selectedFolderId,
          onFolderSelected: onFolderSelected,
        ),
        Expanded(child: notesPane),
      ],
    );
  }

  String get _selectedFolderName {
    for (final folder in folders) {
      if (folder.id == selectedFolderId) return folder.name;
    }
    return '';
  }
}

class _FolderChips extends StatelessWidget {
  const _FolderChips({
    required this.folders,
    required this.selectedFolderId,
    required this.onFolderSelected,
  });

  final List<NoteFolderReadModel> folders;
  final String? selectedFolderId;
  final ValueChanged<String> onFolderSelected;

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
              selected: folder.id == selectedFolderId,
              onSelected: (_) => onFolderSelected(folder.id),
            ),
            const SizedBox(width: 8),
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
  });

  final String folderName;
  final List<NoteReadModel> notes;
  final bool loading;
  final void Function(NoteReadModel note) onNoteTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Text(
          folderName,
          style: theme.textTheme.headlineSmall?.copyWith(
            color: theme.colorScheme.primary,
          ),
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
            ),
      ],
    );
  }
}
