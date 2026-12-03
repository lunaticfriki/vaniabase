import 'package:core/modules/notes/domain/entities/note.dart';
import 'package:core/shared/value_objects/timestamp.dart';
import 'package:frontend/modules/notes/application/note/note_read_model.dart';
import 'package:frontend/modules/notes/infrastructure/acl/firestore_date_util.dart';

class NoteMapper {
  static NoteReadModel toReadModel(String id, Map<String, dynamic> data) {
    final createdAt = firestoreDateUtil(data['created_at']);
    return NoteReadModel(
      id: id,
      ownerId: data['owner_id'] as String,
      folderId: data['folder_id'] as String? ?? '',
      title: data['title'] as String? ?? '',
      body: data['body'] as String? ?? '',
      pinned: data['pinned'] as bool? ?? false,
      locked: data['locked'] as bool? ?? false,
      // Notes written before free ordering have no position: they keep
      // newest-first among themselves, as when they were created.
      position:
          (data['position'] as num?)?.toDouble() ??
          Note.topPositionFor(Timestamp.at(createdAt)),
      createdAt: createdAt,
      updatedAt: firestoreDateUtil(data['updated_at']),
    );
  }
}
