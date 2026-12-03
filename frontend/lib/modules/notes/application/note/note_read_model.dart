class NoteReadModel {
  const NoteReadModel({
    required this.id,
    required this.ownerId,
    required this.folderId,
    required this.title,
    required this.body,
    required this.pinned,
    required this.createdAt,
    required this.updatedAt,
  });

  final String id;
  final String ownerId;
  final String folderId;
  final String title;
  final String body;
  final bool pinned;
  final DateTime createdAt;
  final DateTime updatedAt;

  /// First non-empty line of the body, for list previews.
  String get preview {
    for (final line in body.split('\n')) {
      final trimmed = line.trim();
      if (trimmed.isNotEmpty) return trimmed;
    }
    return '';
  }
}
