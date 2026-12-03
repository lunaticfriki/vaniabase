import 'package:core/shared/generate_uuid_util.dart';
import 'package:frontend/modules/notes/application/note/note_read_model.dart';

class NoteReadModelMother {
  static NoteReadModel random({
    String? id,
    String? folderId,
    String title = 'Shopping list',
    String body = 'Milk, eggs, coffee',
    bool pinned = false,
    bool locked = false,
    double position = 0,
    DateTime? updatedAt,
  }) {
    final now = DateTime.now();
    return NoteReadModel(
      id: id ?? generateUuidV4Util(),
      ownerId: generateUuidV4Util(),
      folderId: folderId ?? 'folder-1',
      title: title,
      body: body,
      pinned: pinned,
      locked: locked,
      position: position,
      createdAt: now,
      updatedAt: updatedAt ?? now,
    );
  }

  static List<NoteReadModel> list(int count, {String? folderId}) {
    return List.generate(
      count,
      (index) => random(title: 'Note $index', folderId: folderId),
    );
  }
}
