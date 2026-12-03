import 'package:frontend/shared/rich_text_editor/rich_text_plain_text_util.dart';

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
    this.locked = false,
    this.position = 0,
  });

  final String id;
  final String ownerId;
  final String folderId;
  final String title;
  final String body;
  final bool pinned;

  /// Read-only until unlocked.
  final bool locked;

  /// Free order within the folder: lower comes first.
  final double position;
  final DateTime createdAt;
  final DateTime updatedAt;

  /// First non-empty line of the body, as plain text, for list previews.
  String get preview {
    for (final line in richTextPlainTextUtil(body).split('\n')) {
      final trimmed = line.trim();
      if (trimmed.isNotEmpty) return trimmed;
    }
    return '';
  }

  NoteReadModel copyWith({
    String? folderId,
    String? title,
    String? body,
    bool? pinned,
    bool? locked,
    double? position,
    DateTime? updatedAt,
  }) {
    return NoteReadModel(
      id: id,
      ownerId: ownerId,
      folderId: folderId ?? this.folderId,
      title: title ?? this.title,
      body: body ?? this.body,
      pinned: pinned ?? this.pinned,
      locked: locked ?? this.locked,
      position: position ?? this.position,
      createdAt: createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}
