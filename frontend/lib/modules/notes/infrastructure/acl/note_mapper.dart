import 'package:frontend/modules/notes/application/note/note_read_model.dart';
import 'package:frontend/modules/notes/infrastructure/acl/firestore_date_util.dart';

class NoteMapper {
  static NoteReadModel toReadModel(String id, Map<String, dynamic> data) {
    return NoteReadModel(
      id: id,
      ownerId: data['owner_id'] as String,
      folderId: data['folder_id'] as String? ?? '',
      title: data['title'] as String? ?? '',
      body: data['body'] as String? ?? '',
      pinned: data['pinned'] as bool? ?? false,
      createdAt: firestoreDateUtil(data['created_at']),
      updatedAt: firestoreDateUtil(data['updated_at']),
    );
  }
}
