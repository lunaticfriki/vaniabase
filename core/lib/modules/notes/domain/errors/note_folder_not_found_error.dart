import 'package:core/modules/notes/domain/value_objects/note_folder_id.dart';
import 'package:core/shared/errors/domain_error.dart';

class NoteFolderNotFoundError extends DomainError {
  NoteFolderNotFoundError(NoteFolderId id)
      : super('note folder "${id.value}" not found');
}
