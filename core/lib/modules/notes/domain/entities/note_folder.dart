import 'package:core/modules/identity/domain/value_objects/user_id.dart';
import 'package:core/modules/notes/domain/value_objects/folder_name.dart';
import 'package:core/modules/notes/domain/value_objects/note_folder_id.dart';
import 'package:core/shared/value_objects/timestamp.dart';

class NoteFolder {
  NoteFolder._(
    this.id,
    this.ownerId,
    this.createdAt,
    this._name,
    this._updatedAt,
  );

  factory NoteFolder.create({
    required UserId ownerId,
    required FolderName name,
  }) {
    final now = Timestamp.now();
    return NoteFolder._(NoteFolderId.generate(), ownerId, now, name, now);
  }

  factory NoteFolder.fromPersistence({
    required NoteFolderId id,
    required UserId ownerId,
    required FolderName name,
    required Timestamp createdAt,
    required Timestamp updatedAt,
  }) {
    return NoteFolder._(id, ownerId, createdAt, name, updatedAt);
  }

  factory NoteFolder.empty() {
    final now = Timestamp.empty();
    return NoteFolder._(
      NoteFolderId.empty(),
      UserId.empty(),
      now,
      FolderName.empty(),
      now,
    );
  }

  final NoteFolderId id;
  final UserId ownerId;
  final Timestamp createdAt;

  FolderName _name;
  Timestamp _updatedAt;

  FolderName get name => _name;
  Timestamp get updatedAt => _updatedAt;

  void rename(FolderName name) {
    _name = name;
    _updatedAt = Timestamp.now();
  }

  bool isOwnedBy(UserId userId) => ownerId == userId;

  @override
  bool operator ==(Object other) => other is NoteFolder && other.id == id;

  @override
  int get hashCode => id.hashCode;
}
