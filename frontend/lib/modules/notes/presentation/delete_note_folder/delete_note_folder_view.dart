import 'package:flutter/material.dart';
import 'package:frontend/modules/notes/application/folder/note_folder_read_model.dart';
import 'package:frontend/modules/notes/application/folder/note_move_target.dart';
import 'package:frontend/modules/notes/application/note/note_read_model.dart';
import 'package:pixelarticons/pixel.dart';

/// Choice in the "Move selected to…" menu.
sealed class DeleteFolderMoveChoice {
  const DeleteFolderMoveChoice();
}

class MoveToFolderChoice extends DeleteFolderMoveChoice {
  const MoveToFolderChoice(this.folderId);

  final String folderId;
}

class MoveToNewFolderChoice extends DeleteFolderMoveChoice {
  const MoveToNewFolderChoice();
}

class DontMoveChoice extends DeleteFolderMoveChoice {
  const DontMoveChoice();
}

/// Deleting a folder: pick notes, send them to other folders (existing or
/// new), and whatever is left is deleted with the folder. Laid out like
/// the other notes pages (fills its pane, 16px padding).
class DeleteNoteFolderView extends StatelessWidget {
  const DeleteNoteFolderView({
    required this.folderName,
    required this.otherFolders,
    required this.notes,
    required this.selectedIds,
    required this.moves,
    required this.isDeleting,
    required this.errorMessage,
    required this.onToggleSelected,
    required this.onToggleSelectAll,
    required this.onMoveChoice,
    required this.onDelete,
    required this.onCancel,
    super.key,
  });

  final String folderName;

  /// Every folder but the one being deleted: where notes can go.
  final List<NoteFolderReadModel> otherFolders;
  final List<NoteReadModel> notes;
  final Set<String> selectedIds;
  final Map<String, NoteMoveTarget> moves;
  final bool isDeleting;
  final String? errorMessage;
  final ValueChanged<String> onToggleSelected;
  final VoidCallback onToggleSelectAll;
  final ValueChanged<DeleteFolderMoveChoice> onMoveChoice;
  final VoidCallback onDelete;
  final VoidCallback onCancel;

  int get _movedCount => notes.where((n) => moves.containsKey(n.id)).length;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final moved = _movedCount;
    final deleted = notes.length - moved;
    final error = errorMessage;
    final allSelected =
        notes.isNotEmpty && notes.every((n) => selectedIds.contains(n.id));

    // Its own Material, like NoteFormView: checkbox and row ink are
    // painted here, not on the app shell's Material.
    return Material(
      type: MaterialType.transparency,
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Row(
            children: [
              IconButton(
                onPressed: isDeleting ? null : onCancel,
                icon: const Icon(Pixel.arrowleft),
                tooltip: 'Back',
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  'Delete "$folderName"',
                  style: theme.textTheme.headlineSmall?.copyWith(
                    color: theme.colorScheme.error,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            notes.isEmpty
                ? 'This folder is empty.'
                : 'Select the notes you want to keep and move them to '
                      'another folder. Notes you don\'t move are deleted '
                      'with the folder.',
            style: theme.textTheme.bodyMedium,
          ),
          if (notes.isNotEmpty) ...[
            const SizedBox(height: 16),
            Row(
              children: [
                Checkbox(
                  key: const ValueKey('select-all'),
                  value: allSelected,
                  onChanged: isDeleting ? null : (_) => onToggleSelectAll(),
                ),
                Text(
                  selectedIds.isEmpty
                      ? 'Select all'
                      : '${selectedIds.length} selected',
                ),
                const Spacer(),
                _MoveMenu(
                  enabled: !isDeleting && selectedIds.isNotEmpty,
                  otherFolders: otherFolders,
                  onChoice: onMoveChoice,
                ),
              ],
            ),
            const Divider(),
            for (final note in notes)
              _NoteRow(
                key: ValueKey('delete-folder-note-${note.id}'),
                note: note,
                selected: selectedIds.contains(note.id),
                destination: _destinationLabel(moves[note.id]),
                enabled: !isDeleting,
                onToggle: () => onToggleSelected(note.id),
              ),
            const Divider(),
          ],
          const SizedBox(height: 8),
          Text(
            _summary(moved, deleted),
            key: const ValueKey('delete-folder-summary'),
            style: theme.textTheme.bodyMedium?.copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),
          if (error != null) ...[
            const SizedBox(height: 16),
            Text(error, style: TextStyle(color: theme.colorScheme.error)),
          ],
          const SizedBox(height: 24),
          Wrap(
            spacing: 12,
            runSpacing: 12,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              FilledButton.icon(
                key: const ValueKey('delete-folder'),
                onPressed: isDeleting ? null : onDelete,
                style: FilledButton.styleFrom(
                  backgroundColor: theme.colorScheme.error,
                  foregroundColor: theme.colorScheme.onError,
                ),
                icon: isDeleting
                    ? const SizedBox.square(
                        dimension: 18,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(Pixel.trash),
                label: const Text('Delete folder'),
              ),
              TextButton(
                onPressed: isDeleting ? null : onCancel,
                child: const Text('Cancel'),
              ),
            ],
          ),
        ],
      ),
    );
  }

  String? _destinationLabel(NoteMoveTarget? target) => switch (target) {
    null => null,
    ExistingFolderTarget(:final folderId) => 'Move to ${_folderName(folderId)}',
    NewFolderTarget(:final name) => 'Move to new folder "$name"',
  };

  String _folderName(String id) {
    for (final folder in otherFolders) {
      if (folder.id == id) return folder.name;
    }
    return 'another folder';
  }

  static String _summary(int moved, int deleted) {
    String notesWord(int n) => n == 1 ? 'note' : 'notes';
    if (moved == 0 && deleted == 0) return 'Only the folder will be deleted.';
    final parts = [
      if (moved > 0) '$moved ${notesWord(moved)} will be moved',
      if (deleted > 0) '$deleted ${notesWord(deleted)} will be deleted',
    ];
    return '${parts.join(', ')}.';
  }
}

class _MoveMenu extends StatelessWidget {
  const _MoveMenu({
    required this.enabled,
    required this.otherFolders,
    required this.onChoice,
  });

  final bool enabled;
  final List<NoteFolderReadModel> otherFolders;
  final ValueChanged<DeleteFolderMoveChoice> onChoice;

  @override
  Widget build(BuildContext context) {
    return PopupMenuButton<DeleteFolderMoveChoice>(
      key: const ValueKey('move-selected'),
      enabled: enabled,
      tooltip: 'Move selected notes',
      onSelected: onChoice,
      itemBuilder: (context) => [
        for (final folder in otherFolders)
          PopupMenuItem(
            value: MoveToFolderChoice(folder.id),
            child: ListTile(
              leading: const Icon(Pixel.folder),
              title: Text(folder.name),
            ),
          ),
        const PopupMenuItem(
          value: MoveToNewFolderChoice(),
          child: ListTile(
            leading: Icon(Pixel.folderplus),
            title: Text('New folder…'),
          ),
        ),
        const PopupMenuDivider(),
        const PopupMenuItem(
          value: DontMoveChoice(),
          child: ListTile(
            leading: Icon(Pixel.trash),
            title: Text("Don't move (delete)"),
          ),
        ),
      ],
      child: IgnorePointer(
        child: OutlinedButton.icon(
          onPressed: enabled ? () {} : null,
          icon: const Icon(Pixel.move),
          label: const Text('Move selected to…'),
        ),
      ),
    );
  }
}

class _NoteRow extends StatelessWidget {
  const _NoteRow({
    required this.note,
    required this.selected,
    required this.destination,
    required this.enabled,
    required this.onToggle,
    super.key,
  });

  final NoteReadModel note;
  final bool selected;

  /// Null when the note is deleted with the folder.
  final String? destination;
  final bool enabled;
  final VoidCallback onToggle;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final destination = this.destination;
    return InkWell(
      onTap: enabled ? onToggle : null,
      borderRadius: BorderRadius.circular(8),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: Row(
          children: [
            Checkbox(
              value: selected,
              onChanged: enabled ? (_) => onToggle() : null,
            ),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    note.title.isEmpty ? 'Untitled' : note.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.titleMedium,
                  ),
                  Text(
                    destination ?? 'Will be deleted',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: destination == null
                          ? theme.colorScheme.error
                          : theme.colorScheme.primary,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
