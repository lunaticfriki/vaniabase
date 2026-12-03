import 'package:frontend/modules/notes/application/folder/note_move_target.dart';

abstract class NoteFolderWriteService {
  Future<String> createFolder({required String name});

  Future<void> renameFolder({required String id, required String name});

  Future<void> deleteFolder({
    required String id,
    required Map<String, NoteMoveTarget> moves,
  });
}
