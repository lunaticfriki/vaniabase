import 'package:core/modules/identity/domain/value_objects/user_id.dart';
import 'package:core/modules/notes/domain/value_objects/note_body.dart';
import 'package:core/modules/notes/domain/value_objects/note_folder_id.dart';
import 'package:core/modules/notes/domain/value_objects/note_id.dart';
import 'package:core/modules/notes/domain/value_objects/note_title.dart';
import 'package:core/shared/value_objects/timestamp.dart';

class Note {
  Note._(
    this.id,
    this.ownerId,
    this.createdAt,
    this._folderId,
    this._title,
    this._body,
    this._pinned,
    this._updatedAt,
  );

  factory Note.create({
    required UserId ownerId,
    required NoteFolderId folderId,
    required NoteTitle title,
    NoteBody? body,
  }) {
    final now = Timestamp.now();
    return Note._(
      NoteId.generate(),
      ownerId,
      now,
      folderId,
      title,
      body ?? NoteBody.empty(),
      false,
      now,
    );
  }

  factory Note.fromPersistence({
    required NoteId id,
    required UserId ownerId,
    required NoteFolderId folderId,
    required NoteTitle title,
    required NoteBody body,
    required bool pinned,
    required Timestamp createdAt,
    required Timestamp updatedAt,
  }) {
    return Note._(
      id,
      ownerId,
      createdAt,
      folderId,
      title,
      body,
      pinned,
      updatedAt,
    );
  }

  factory Note.empty() {
    final now = Timestamp.empty();
    return Note._(
      NoteId.empty(),
      UserId.empty(),
      now,
      NoteFolderId.empty(),
      NoteTitle.empty(),
      NoteBody.empty(),
      false,
      now,
    );
  }

  final NoteId id;
  final UserId ownerId;
  final Timestamp createdAt;

  NoteFolderId _folderId;
  NoteTitle _title;
  NoteBody _body;
  bool _pinned;
  Timestamp _updatedAt;

  NoteFolderId get folderId => _folderId;
  NoteTitle get title => _title;
  NoteBody get body => _body;
  bool get pinned => _pinned;
  Timestamp get updatedAt => _updatedAt;

  void update({NoteTitle? title, NoteBody? body}) {
    _title = title ?? _title;
    _body = body ?? _body;
    _updatedAt = Timestamp.now();
  }

  void moveTo(NoteFolderId folderId) {
    if (folderId == _folderId) return;
    _folderId = folderId;
    _updatedAt = Timestamp.now();
  }

  void pin() => _setPinned(true);

  void unpin() => _setPinned(false);

  void _setPinned(bool value) {
    if (value == _pinned) return;
    _pinned = value;
    _updatedAt = Timestamp.now();
  }

  bool isInFolder(NoteFolderId folderId) => _folderId == folderId;

  bool isOwnedBy(UserId userId) => ownerId == userId;

  @override
  bool operator ==(Object other) => other is Note && other.id == id;

  @override
  int get hashCode => id.hashCode;
}
