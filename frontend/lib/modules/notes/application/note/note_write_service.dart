abstract class NoteWriteService {
  /// Returns the new note's id. It goes on top of its folder.
  Future<String> create({
    required String folderId,
    required String title,
    required String body,
    bool pinned = false,
  });

  /// Only the given fields change; `updated_at` is always bumped. Giving a
  /// [folderId] moves the note to the top of that folder, so pass it only
  /// when the folder actually changes.
  Future<void> update({
    required String id,
    String? folderId,
    String? title,
    String? body,
    bool? pinned,
    bool? locked,
  });

  /// Sets each note's position (note id → position) in one batch, without
  /// bumping `updated_at`: reordering isn't editing.
  Future<void> reorder({required Map<String, double> positions});

  Future<void> delete({required String id});
}
