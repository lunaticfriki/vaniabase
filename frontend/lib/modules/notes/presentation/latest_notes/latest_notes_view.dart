import 'package:flutter/material.dart';
import 'package:frontend/modules/notes/application/note/note_read_model.dart';
import 'package:frontend/modules/notes/presentation/note_card_view.dart';

const latestNotesTitle = 'Latest notes';

/// Home's notes section. The title is always shown, whatever the state, so
/// the section is recognisable even while loading or when it fails.
class LatestNotesView extends StatelessWidget {
  const LatestNotesView({
    required this.notes,
    required this.onNoteTap,
    required this.onSeeAll,
    this.onTogglePin,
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
       errorMessage = null,
       onTogglePin = null;

  const LatestNotesView.error(
    String message, {
    required this.onNoteTap,
    required this.onSeeAll,
    super.key,
  }) : notes = const [],
       loading = false,
       errorMessage = message,
       onTogglePin = null;

  final List<NoteReadModel> notes;
  final bool loading;
  final String? errorMessage;
  final void Function(NoteReadModel note) onNoteTap;
  final VoidCallback onSeeAll;

  /// Shows a pin/unpin button on each note when given.
  final void Function(NoteReadModel note)? onTogglePin;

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
      GridView.builder(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        padding: EdgeInsets.zero,
        gridDelegate: noteCardGridDelegate,
        itemCount: notes.length,
        itemBuilder: (context, index) {
          final note = notes[index];
          return NoteCardView(
            key: ValueKey(note.id),
            note: note,
            onTap: () => onNoteTap(note),
            onTogglePin: onTogglePin == null ? null : () => onTogglePin!(note),
          );
        },
      ),
    ];
  }
}
