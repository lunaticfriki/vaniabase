import 'package:core/modules/notes/domain/value_objects/note_id.dart';
import 'package:core/shared/errors/domain_error.dart';

class NoteLockedError extends DomainError {
  NoteLockedError(NoteId id)
      : super('note "${id.value}" is locked; unlock it to edit');
}
