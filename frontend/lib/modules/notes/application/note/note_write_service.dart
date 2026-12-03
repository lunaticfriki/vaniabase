abstract class NoteWriteService {
  Future<String> create({
    required String folderId,
    required String title,
    required String body,
    bool pinned = false,
  });

  Future<void> update({
    required String id,
    String? folderId,
    String? title,
    String? body,
    bool? pinned,
    bool? locked,
  });

  Future<void> reorder({required Map<String, double> positions});

  Future<void> delete({required String id});
}
