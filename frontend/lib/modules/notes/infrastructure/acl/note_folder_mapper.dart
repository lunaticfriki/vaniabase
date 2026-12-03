import 'package:frontend/modules/notes/application/folder/note_folder_read_model.dart';
import 'package:frontend/modules/notes/infrastructure/acl/firestore_date_util.dart';

class NoteFolderMapper {
  static NoteFolderReadModel toReadModel(String id, Map<String, dynamic> data) {
    return NoteFolderReadModel(
      id: id,
      ownerId: data['owner_id'] as String,
      name: data['name'] as String? ?? '',
      createdAt: firestoreDateUtil(data['created_at']),
      updatedAt: firestoreDateUtil(data['updated_at']),
    );
  }
}
