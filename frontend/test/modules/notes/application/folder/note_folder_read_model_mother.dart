import 'package:frontend/modules/notes/application/folder/note_folder_read_model.dart';

class NoteFolderReadModelMother {
  static NoteFolderReadModel random({
    String id = 'folder-1',
    String name = 'Notes',
  }) {
    final now = DateTime.now();
    return NoteFolderReadModel(
      id: id,
      ownerId: 'owner-1',
      name: name,
      createdAt: now,
      updatedAt: now,
    );
  }
}
