import 'package:flutter/material.dart';
import 'package:frontend/modules/notes/application/note/note_read_model.dart';
import 'package:frontend/modules/notes/presentation/note_card_view.dart';

const pinnedNotesTitle = 'Pinned';

/// `/notes/pinned`: pinned notes from every folder, as the same card grid
/// as a folder's notes (fills its pane, 16px padding).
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

  static const _padding = EdgeInsets.all(16);

  @override
  Widget build(BuildContext context) {
    final header = _header(Theme.of(context));
    if (notes.isEmpty) {
      return ListView(
        padding: _padding,
        children: [
          header,
          const Padding(
            padding: EdgeInsets.all(24),
            child: Center(child: Text('No pinned notes.')),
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
      ],
    );
  }
}
