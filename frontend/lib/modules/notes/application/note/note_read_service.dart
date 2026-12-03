import 'package:frontend/modules/notes/application/note/note_read_model.dart';

abstract class NoteReadService {
  /// Notes of the current user, most recently updated first. [pinned]
  /// keeps only pinned (true) or unpinned (false) notes.
  Stream<List<NoteReadModel>> watchAll({
    String? folderId,
    bool? pinned,
    int? limit,
  });

  Future<NoteReadModel> getById({required String id});
}
