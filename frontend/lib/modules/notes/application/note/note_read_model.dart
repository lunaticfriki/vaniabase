import 'package:core/modules/notes/domain/value_objects/note_color.dart';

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
    this.color = NoteColor.none,
    this.position = 0,
  });

  final String id;
  final String ownerId;
  final String folderId;
  final String title;
  final String body;
  final bool pinned;

  final bool locked;

  final NoteColor color;

  final double position;
  final DateTime createdAt;
  final DateTime updatedAt;

  NoteReadModel copyWith({
    String? folderId,
    String? title,
    String? body,
    bool? pinned,
    bool? locked,
    NoteColor? color,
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
      color: color ?? this.color,
      position: position ?? this.position,
      createdAt: createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}
