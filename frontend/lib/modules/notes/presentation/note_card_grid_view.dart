import 'package:core/modules/notes/domain/value_objects/note_importance.dart';
import 'package:flutter/material.dart';
import 'package:frontend/modules/notes/application/note/note_read_model.dart';
import 'package:frontend/modules/notes/presentation/note_card_view.dart';

class NoteCardGridView extends StatelessWidget {
  const NoteCardGridView({
    required this.notes,
    required this.onNoteTap,
    this.onTogglePin,
    this.onImportanceChanged,
    super.key,
  });

  final List<NoteReadModel> notes;
  final void Function(NoteReadModel note) onNoteTap;
  final void Function(NoteReadModel note)? onTogglePin;
  final void Function(NoteReadModel note, NoteImportance importance)?
  onImportanceChanged;

  @override
  Widget build(BuildContext context) {
    final onTogglePin = this.onTogglePin;
    final onImportanceChanged = this.onImportanceChanged;
    return GridView.builder(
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
          onTogglePin: onTogglePin == null ? null : () => onTogglePin(note),
          onImportanceChanged: onImportanceChanged == null
              ? null
              : (importance) => onImportanceChanged(note, importance),
        );
      },
    );
  }
}
