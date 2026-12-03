import 'package:core/modules/identity/domain/value_objects/user_id.dart';
import 'package:core/modules/notes/domain/entities/note.dart';
import 'package:core/modules/notes/domain/value_objects/note_folder_id.dart';
import 'package:core/modules/notes/domain/value_objects/note_id.dart';

abstract class NoteRepository {
  Future<Note?> findById(NoteId id);

  /// Most recently updated first.
  Future<List<Note>> listByOwner(UserId ownerId, {NoteFolderId? folderId});

  Future<void> save(Note note);

  Future<void> delete(NoteId id);
}
