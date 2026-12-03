import 'package:flutter/material.dart';
import 'package:frontend/modules/notes/application/note/note_read_model.dart';
import 'package:frontend/modules/notes/presentation/note_tile_view.dart';

const pinnedNotesTitle = 'Pinned';

/// `/notes/pinned`: pinned notes from every folder. Laid out like a
/// folder's notes (fills its pane, 16px padding).
class PinnedNotesView extends StatelessWidget {
  const PinnedNotesView({
    required this.notes,
    required this.onNoteTap,
    required this.onTogglePin,
    super.key,
  });

  final List<NoteReadModel> notes;
  final void Function(NoteReadModel note) onNoteTap;
  final void Function(NoteReadModel note) onTogglePin;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Text(
          pinnedNotesTitle,
          style: theme.textTheme.headlineSmall?.copyWith(
            color: theme.colorScheme.primary,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          '${notes.length} ${notes.length == 1 ? 'note' : 'notes'}',
          style: theme.textTheme.bodySmall?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 12),
        if (notes.isEmpty)
          const Padding(
            padding: EdgeInsets.all(24),
            child: Center(child: Text('No pinned notes.')),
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
