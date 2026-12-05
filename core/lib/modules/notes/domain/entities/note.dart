import 'package:core/modules/identity/domain/value_objects/user_id.dart';
import 'package:core/modules/notes/domain/errors/note_locked_error.dart';
import 'package:core/modules/notes/domain/value_objects/note_body.dart';
import 'package:core/modules/notes/domain/value_objects/note_color.dart';
import 'package:core/modules/notes/domain/value_objects/note_folder_id.dart';
import 'package:core/modules/notes/domain/value_objects/note_id.dart';
import 'package:core/modules/notes/domain/value_objects/note_importance.dart';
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
    this._locked,
    this._color,
    this._importance,
    this._position,
    this._updatedAt,
  );

  factory Note.create({
    required UserId ownerId,
    required NoteFolderId folderId,
    required NoteTitle title,
    NoteBody? body,
    NoteColor color = NoteColor.none,
    NoteImportance importance = NoteImportance.low,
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
      false,
      color,
      importance,
      topPositionFor(now),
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
    required bool locked,
    required double position,
    NoteColor color = NoteColor.none,
    NoteImportance importance = NoteImportance.low,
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
      locked,
      color,
      importance,
      position,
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
      false,
      NoteColor.none,
      NoteImportance.low,
      0,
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
  bool _locked;
  NoteColor _color;
  NoteImportance _importance;
  double _position;
  Timestamp _updatedAt;

  NoteFolderId get folderId => _folderId;
  NoteTitle get title => _title;
  NoteBody get body => _body;
  bool get pinned => _pinned;

  bool get locked => _locked;

  NoteColor get color => _color;

  NoteImportance get importance => _importance;

  double get position => _position;
  Timestamp get updatedAt => _updatedAt;

  static double topPositionFor(Timestamp at) =>
      -at.value.millisecondsSinceEpoch.toDouble();

  void update({NoteTitle? title, NoteBody? body}) {
    if (_locked) throw NoteLockedError(id);
    _title = title ?? _title;
    _body = body ?? _body;
    _updatedAt = Timestamp.now();
  }

  void moveTo(NoteFolderId folderId) {
    if (folderId == _folderId) return;
    final now = Timestamp.now();
    _folderId = folderId;
    _position = topPositionFor(now);
    _updatedAt = now;
  }

  void reposition(double position) => _position = position;

  void lock() => _setLocked(true);

  void unlock() => _setLocked(false);

  void _setLocked(bool value) {
    if (value == _locked) return;
    _locked = value;
    _updatedAt = Timestamp.now();
  }

  void pin() => _setPinned(true);

  void unpin() => _setPinned(false);

  void _setPinned(bool value) {
    if (value == _pinned) return;
    _pinned = value;
    _updatedAt = Timestamp.now();
  }

  void recolor(NoteColor color) {
    if (color == _color) return;
    _color = color;
    _updatedAt = Timestamp.now();
  }

  void changeImportance(NoteImportance importance) {
    if (importance == _importance) return;
    _importance = importance;
    _updatedAt = Timestamp.now();
  }

  bool isInFolder(NoteFolderId folderId) => _folderId == folderId;

  bool isOwnedBy(UserId userId) => ownerId == userId;

  @override
  bool operator ==(Object other) => other is Note && other.id == id;

  @override
  int get hashCode => id.hashCode;
}
