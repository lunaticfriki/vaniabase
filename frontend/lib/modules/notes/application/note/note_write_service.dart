import 'package:core/modules/notes/domain/value_objects/note_color.dart';

abstract class NoteWriteService {
  Future<String> create({
    required String folderId,
    required String title,
    required String body,
    bool pinned = false,
    NoteColor color = NoteColor.none,
  });

  Future<void> update({
    required String id,
    String? folderId,
    String? title,
    String? body,
    bool? pinned,
    bool? locked,
    NoteColor? color,
  });

  Future<void> reorder({required Map<String, double> positions});

  Future<void> delete({required String id});
}
