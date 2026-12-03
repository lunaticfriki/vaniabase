import 'package:core/modules/notes/domain/value_objects/note_body.dart';
import 'package:core/modules/notes/domain/value_objects/note_title.dart';

/// Applies the domain's rules to a note form: the title is required
/// (1-200 characters), the body is optional (up to 100000). Both come back
/// trimmed. Throws the domain's error when a rule is broken.
({String title, String body}) validateNoteInputUtil({
  required String title,
  required String body,
}) {
  final validTitle = NoteTitle.create(title).value;
  final validBody = body.trim().isEmpty ? '' : NoteBody.create(body).value;
  return (title: validTitle, body: validBody);
}
