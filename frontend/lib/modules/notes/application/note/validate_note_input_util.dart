import 'package:core/modules/notes/domain/value_objects/note_body.dart';
import 'package:core/modules/notes/domain/value_objects/note_title.dart';

({String title, String body}) validateNoteInputUtil({
  required String title,
  required String body,
}) {
  final validTitle = NoteTitle.create(title).value;
  final validBody = body.trim().isEmpty ? '' : NoteBody.create(body).value;
  return (title: validTitle, body: validBody);
}
