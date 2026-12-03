import 'package:frontend/modules/notes/application/note/note_read_model.dart';

abstract class NoteReadService {
  Stream<List<NoteReadModel>> watchAll({
    String? folderId,
    bool? pinned,
    int? limit,
  });

  Future<NoteReadModel> getById({required String id});
}
