import 'package:frontend/modules/notes/application/folder/note_folder_read_model.dart';

abstract class NoteFolderReadService {
  Stream<List<NoteFolderReadModel>> watchFolders();
}
