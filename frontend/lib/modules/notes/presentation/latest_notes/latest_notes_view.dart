import 'package:flutter/material.dart';
import 'package:frontend/modules/notes/application/note/note_read_model.dart';
import 'package:frontend/modules/notes/presentation/note_tile_view.dart';

const latestNotesTitle = 'Latest notes';

/// Home's notes section. The title is always shown, whatever the state, so
/// the section is recognisable even while loading or when it fails.
class LatestNotesView extends StatelessWidget {
  const LatestNotesView({
    required this.notes,
    required this.onNoteTap,
    required this.onSeeAll,
    this.loading = false,
    this.errorMessage,
    super.key,
  });

  const LatestNotesView.loading({
    required this.onNoteTap,
    required this.onSeeAll,
    super.key,
  }) : notes = const [],
       loading = true,
       errorMessage = null;

  const LatestNotesView.error(
    String message, {
    required this.onNoteTap,
    required this.onSeeAll,
    super.key,
  }) : notes = const [],
       loading = false,
       errorMessage = message;

  final List<NoteReadModel> notes;
  final bool loading;
  final String? errorMessage;
  final void Function(NoteReadModel note) onNoteTap;
  final VoidCallback onSeeAll;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                latestNotesTitle,
                style: theme.textTheme.headlineSmall?.copyWith(
                  color: theme.colorScheme.primary,
                ),
              ),
            ),
            TextButton(onPressed: onSeeAll, child: const Text('See all')),
          ],
        ),
        const SizedBox(height: 8),
        ..._body(theme),
      ],
    );
  }

  List<Widget> _body(ThemeData theme) {
    if (loading) {
      return const [
        Padding(
          padding: EdgeInsets.symmetric(vertical: 16),
          child: Center(child: CircularProgressIndicator()),
        ),
      ];
    }
    final error = errorMessage;
    if (error != null) {
      return [
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 16),
          child: Text(
            error,
            textAlign: TextAlign.center,
            style: TextStyle(color: theme.colorScheme.error),
          ),
        ),
      ];
    }
    if (notes.isEmpty) {
      return const [
        Padding(
          padding: EdgeInsets.symmetric(vertical: 16),
          child: Center(child: Text('No notes yet.')),
        ),
      ];
    }
    return [
      for (final note in notes)
        NoteTileView(
          key: ValueKey(note.id),
          note: note,
          onTap: () => onNoteTap(note),
        ),
    ];
  }
}
