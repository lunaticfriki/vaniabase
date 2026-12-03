import 'package:frontend/modules/notes/application/folder/note_move_target.dart';

/// Method names say "folder" because one repository implements this and
/// NoteWriteService together.
abstract class NoteFolderWriteService {
  /// Returns the new folder's id.
  Future<String> createFolder({required String name});

  Future<void> renameFolder({required String id, required String name});

  /// Deletes folder [id]. Its notes listed in [moves] are moved first (new
  /// folders created as needed); every other note in it is deleted with it.
  Future<void> deleteFolder({
    required String id,
    required Map<String, NoteMoveTarget> moves,
  });
}
