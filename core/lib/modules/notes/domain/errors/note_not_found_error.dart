import 'package:core/modules/notes/domain/value_objects/note_id.dart';
import 'package:core/shared/errors/domain_error.dart';

class NoteNotFoundError extends DomainError {
  NoteNotFoundError(NoteId id) : super('note "${id.value}" not found');
}
