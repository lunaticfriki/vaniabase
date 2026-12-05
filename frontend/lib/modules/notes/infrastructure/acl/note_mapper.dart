import 'package:core/modules/notes/domain/entities/note.dart';
import 'package:core/modules/notes/domain/value_objects/note_color.dart';
import 'package:core/modules/notes/domain/value_objects/note_importance.dart';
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
      color: _colorOf(data['color']),
      importance: _importanceOf(data['importance']),
      position:
          (data['position'] as num?)?.toDouble() ??
          Note.topPositionFor(Timestamp.at(createdAt)),
      createdAt: createdAt,
      updatedAt: firestoreDateUtil(data['updated_at']),
    );
  }

  static NoteImportance _importanceOf(Object? value) {
    if (value is! String) return NoteImportance.low;
    try {
      return NoteImportance.parse(value);
    } on InvalidNoteImportanceError {
      return NoteImportance.low;
    }
  }

  static NoteColor _colorOf(Object? value) {
    if (value is! String) return NoteColor.none;
    try {
      return NoteColor.parse(value);
    } on InvalidNoteColorError {
      return NoteColor.none;
    }
  }
}
