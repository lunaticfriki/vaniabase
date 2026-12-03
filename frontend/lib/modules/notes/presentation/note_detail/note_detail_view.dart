import 'package:flutter/material.dart';
import 'package:frontend/modules/notes/application/note/note_read_model.dart';
import 'package:frontend/modules/notes/application/shared/format_note_date_util.dart';
import 'package:pixelarticons/pixel.dart';

/// Fills its pane, left-aligned with the same 16px padding as the notes
/// list, so on desktop the note sits right next to the folder sidebar.
class NoteDetailView extends StatelessWidget {
  const NoteDetailView({
    required this.note,
    required this.onBack,
    required this.onEdit,
    super.key,
  });

  final NoteReadModel note;
  final VoidCallback onBack;
  final VoidCallback onEdit;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Row(
          children: [
            IconButton(
              onPressed: onBack,
              icon: const Icon(Pixel.arrowleft),
              tooltip: 'Back',
            ),
            const Spacer(),
            if (note.pinned) Icon(Pixel.pin, color: theme.colorScheme.primary),
            const SizedBox(width: 8),
            IconButton(
              key: const ValueKey('edit-note'),
              onPressed: onEdit,
              icon: const Icon(Pixel.edit),
              tooltip: 'Edit',
            ),
          ],
        ),
        const SizedBox(height: 8),
        Text(
          formatNoteDateUtil(note.updatedAt),
          style: theme.textTheme.bodySmall?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 8),
        SelectableText(
          note.title.isEmpty ? 'Untitled' : note.title,
          style: theme.textTheme.headlineSmall?.copyWith(
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 16),
        SelectableText(note.body, style: theme.textTheme.bodyLarge),
      ],
    );
  }
}
