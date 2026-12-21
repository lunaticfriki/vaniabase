import 'package:frontend/modules/notes/application/folder/note_folder_read_model.dart';
import 'package:frontend/modules/notes/application/note/note_read_model.dart';

abstract class NotesBackupReadService {
  Future<List<NoteReadModel>> fetchAllNotes();

  Future<List<NoteFolderReadModel>> fetchAllFolders();
}
