import 'package:frontend/modules/notes/application/folder/note_folder_read_model.dart';

abstract class NoteFolderReadService {
  /// Folders of the current user, sorted by name.
  Stream<List<NoteFolderReadModel>> watchFolders();
}
