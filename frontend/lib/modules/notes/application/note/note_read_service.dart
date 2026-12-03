import 'package:frontend/modules/notes/application/note/note_read_model.dart';

abstract class NoteReadService {
  /// Notes of the current user, most recently updated first.
  Stream<List<NoteReadModel>> watchAll({String? folderId, int? limit});

  Future<NoteReadModel> getById({required String id});
}
