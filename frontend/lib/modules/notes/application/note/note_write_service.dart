abstract class NoteWriteService {
  /// Returns the new note's id.
  Future<String> create({
    required String folderId,
    required String title,
    required String body,
    bool pinned = false,
  });

  /// Only the given fields change; `updated_at` is always bumped.
  Future<void> update({
    required String id,
    String? folderId,
    String? title,
    String? body,
    bool? pinned,
  });

  Future<void> delete({required String id});
}
