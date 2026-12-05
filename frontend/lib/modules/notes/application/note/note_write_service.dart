import 'package:core/modules/notes/domain/value_objects/note_color.dart';
import 'package:core/modules/notes/domain/value_objects/note_importance.dart';

abstract class NoteWriteService {
  Future<String> create({
    required String folderId,
    required String title,
    required String body,
    bool pinned = false,
    NoteColor color = NoteColor.none,
    NoteImportance importance = NoteImportance.low,
  });

  Future<void> update({
    required String id,
    String? folderId,
    String? title,
    String? body,
    bool? pinned,
    bool? locked,
    NoteColor? color,
    NoteImportance? importance,
  });

  Future<void> reorder({required Map<String, double> positions});

  Future<void> delete({required String id});
}
