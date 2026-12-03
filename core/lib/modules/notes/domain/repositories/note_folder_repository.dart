import 'package:core/modules/identity/domain/value_objects/user_id.dart';
import 'package:core/modules/notes/domain/entities/note_folder.dart';
import 'package:core/modules/notes/domain/value_objects/note_folder_id.dart';

abstract class NoteFolderRepository {
  Future<NoteFolder?> findById(NoteFolderId id);

  Future<List<NoteFolder>> listByOwner(UserId ownerId);

  Future<void> save(NoteFolder folder);

  Future<void> delete(NoteFolderId id);
}
