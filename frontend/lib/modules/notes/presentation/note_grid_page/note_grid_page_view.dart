import 'package:core/modules/notes/domain/value_objects/note_importance.dart';
import 'package:flutter/material.dart';
import 'package:frontend/modules/notes/application/note/note_read_model.dart';
import 'package:frontend/modules/notes/presentation/note_card_view.dart';

class NoteGridPageView extends StatelessWidget {
  const NoteGridPageView({
    required this.title,
    required this.emptyMessage,
    required this.notes,
    required this.onNoteTap,
    required this.onTogglePin,
    required this.onImportanceChanged,
    super.key,
  });

  final String title;
  final String emptyMessage;
  final List<NoteReadModel> notes;
  final void Function(NoteReadModel note) onNoteTap;
  final void Function(NoteReadModel note) onTogglePin;
  final void Function(NoteReadModel note, NoteImportance importance)
  onImportanceChanged;

  static const _padding = EdgeInsets.all(16);

  @override
  Widget build(BuildContext context) {
    final header = _header(Theme.of(context));
    if (notes.isEmpty) {
      return ListView(
        padding: _padding,
        children: [
          header,
          Padding(
            padding: const EdgeInsets.all(24),
            child: Center(child: Text(emptyMessage)),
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
                itemBuilder: (context, index) {
                  final note = notes[index];
                  return NoteCardView(
                    key: ValueKey(note.id),
                    note: note,
                    onTap: () => onNoteTap(note),
                    onTogglePin: () => onTogglePin(note),
                    onImportanceChanged: (importance) =>
                        onImportanceChanged(note, importance),
                  );
                },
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
        Text(
          title,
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
      ],
    );
  }
}
