import 'package:core/modules/notes/domain/value_objects/note_importance.dart';
import 'package:flutter/material.dart';
import 'package:frontend/modules/notes/application/note/note_read_model.dart';
import 'package:frontend/modules/notes/presentation/note_card_grid_view.dart';
import 'package:frontend/shared/layout/item_view_mode.dart';

const latestNotesTitle = 'Latest notes';

const latestNotesWideCount = 4;

class LatestNotesView extends StatelessWidget {
  const LatestNotesView({
    required this.notes,
    required this.onNoteTap,
    required this.onSeeAll,
    this.onTogglePin,
    this.onImportanceChanged,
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
       onTogglePin = null,
       onImportanceChanged = null;

  const LatestNotesView.error(
    String message, {
    required this.onNoteTap,
    required this.onSeeAll,
    super.key,
  }) : notes = const [],
       loading = false,
       errorMessage = message,
       onTogglePin = null,
       onImportanceChanged = null;

  final List<NoteReadModel> notes;
  final bool loading;
  final String? errorMessage;
  final void Function(NoteReadModel note) onNoteTap;
  final VoidCallback onSeeAll;

  final void Function(NoteReadModel note)? onTogglePin;

  final void Function(NoteReadModel note, NoteImportance importance)?
  onImportanceChanged;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isWide =
        MediaQuery.sizeOf(context).width >= itemViewModeWideBreakpoint;
    final shown = isWide ? notes.take(latestNotesWideCount).toList() : notes;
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
        ..._body(theme, shown),
      ],
    );
  }

  List<Widget> _body(ThemeData theme, List<NoteReadModel> notes) {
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
      NoteCardGridView(
        notes: notes,
        onNoteTap: onNoteTap,
        onTogglePin: onTogglePin,
        onImportanceChanged: onImportanceChanged,
      ),
    ];
  }
}
