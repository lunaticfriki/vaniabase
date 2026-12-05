import 'package:core/modules/identity/domain/value_objects/user_id.dart';
import 'package:core/modules/notes/domain/entities/note.dart';
import 'package:core/modules/notes/domain/errors/note_locked_error.dart';
import 'package:core/modules/notes/domain/value_objects/note_body.dart';
import 'package:core/modules/notes/domain/value_objects/note_color.dart';
import 'package:core/modules/notes/domain/value_objects/note_folder_id.dart';
import 'package:core/modules/notes/domain/value_objects/note_id.dart';
import 'package:core/modules/notes/domain/value_objects/note_importance.dart';
import 'package:core/modules/notes/domain/value_objects/note_title.dart';
import 'package:core/shared/value_objects/timestamp.dart';
import 'package:test/test.dart';

import '../../../identity/domain/entities/user_mother.dart';
import 'note_mother.dart';

Note _persistedNote({
  NoteFolderId? folderId,
  bool pinned = false,
  bool locked = false,
  NoteColor color = NoteColor.none,
  NoteImportance importance = NoteImportance.low,
}) {
  final at = Timestamp.at(DateTime(2026, 1, 1));
  return Note.fromPersistence(
    id: NoteId.generate(),
    ownerId: UserMother.random().id,
    folderId: folderId ?? NoteFolderId.generate(),
    title: NoteTitle.create('Shopping list'),
    body: NoteBody.create('Milk'),
    pinned: pinned,
    locked: locked,
    color: color,
    importance: importance,
    position: 5,
    createdAt: at,
    updatedAt: at,
  );
}

void main() {
  group('Note', () {
    test('create builds an unpinned note in the given folder', () {
      final ownerId = UserMother.random().id;
      final folderId = NoteFolderId.generate();

      final note = Note.create(
        ownerId: ownerId,
        folderId: folderId,
        title: NoteTitle.create('Ideas'),
        body: NoteBody.create('Build a notes module'),
      );

      expect(note.ownerId, ownerId);
      expect(note.folderId, folderId);
      expect(note.title, NoteTitle.create('Ideas'));
      expect(note.body, NoteBody.create('Build a notes module'));
      expect(note.pinned, isFalse);
      expect(note.locked, isFalse);
      expect(note.color, NoteColor.none);
      expect(note.importance, NoteImportance.low);
      expect(note.position, Note.topPositionFor(note.createdAt));
      expect(note.id, isNot(equals(NoteId.empty())));
      expect(note.createdAt, note.updatedAt);
    });

    test('create without a body uses the empty body', () {
      expect(NoteMother.withoutBody().body, NoteBody.empty());
    });

    test('empty returns the neutral instance', () {
      final note = Note.empty();

      expect(note.id, NoteId.empty());
      expect(note.ownerId, UserId.empty());
      expect(note.folderId, NoteFolderId.empty());
      expect(note.title, NoteTitle.empty());
      expect(note.body, NoteBody.empty());
    });

    test('update changes only the provided fields and bumps updatedAt', () {
      final note = _persistedNote();

      note.update(title: NoteTitle.create('Groceries'));

      expect(note.title, NoteTitle.create('Groceries'));
      expect(note.body, NoteBody.create('Milk'));
      expect(note.updatedAt.isAfter(note.createdAt), isTrue);
    });

    test('moveTo changes the folder and bumps updatedAt', () {
      final note = _persistedNote();
      final target = NoteFolderId.generate();

      note.moveTo(target);

      expect(note.folderId, target);
      expect(note.isInFolder(target), isTrue);
      expect(note.updatedAt.isAfter(note.createdAt), isTrue);
    });

    test('moveTo puts the note on top of its new folder', () {
      final note = _persistedNote();

      note.moveTo(NoteFolderId.generate());

      expect(note.position, Note.topPositionFor(note.updatedAt));
      expect(note.position, lessThan(5));
    });

    test('a newer note is placed above an older one', () {
      final older = Note.topPositionFor(Timestamp.at(DateTime(2026, 1, 1)));
      final newer = Note.topPositionFor(Timestamp.at(DateTime(2026, 1, 2)));

      expect(newer, lessThan(older));
    });

    test('reposition changes the order without bumping updatedAt', () {
      final note = _persistedNote();
      final before = note.updatedAt;

      note.reposition(1.5);

      expect(note.position, 1.5);
      expect(note.updatedAt, before);
    });

    test('lock and unlock toggle the flag and bump updatedAt', () {
      final note = _persistedNote();

      note.lock();
      expect(note.locked, isTrue);
      expect(note.updatedAt.isAfter(note.createdAt), isTrue);

      note.unlock();
      expect(note.locked, isFalse);
    });

    test('a locked note cannot be edited', () {
      final note = _persistedNote(locked: true);

      expect(
        () => note.update(title: NoteTitle.create('Groceries')),
        throwsA(isA<NoteLockedError>()),
      );
      expect(note.title, NoteTitle.create('Shopping list'));
    });

    test('a locked note can still be pinned and moved', () {
      final note = _persistedNote(locked: true);
      final target = NoteFolderId.generate();

      note
        ..pin()
        ..moveTo(target);

      expect(note.pinned, isTrue);
      expect(note.folderId, target);
    });

    test('moveTo the current folder is a no-op', () {
      final folderId = NoteFolderId.generate();
      final note = _persistedNote(folderId: folderId);
      final before = note.updatedAt;

      note.moveTo(folderId);

      expect(note.updatedAt, before);
    });

    test('pin and unpin toggle the flag', () {
      final note = _persistedNote();

      note.pin();
      expect(note.pinned, isTrue);

      note.unpin();
      expect(note.pinned, isFalse);
    });

    test('pinning an already pinned note does not bump updatedAt', () {
      final note = _persistedNote(pinned: true);
      final before = note.updatedAt;

      note.pin();

      expect(note.updatedAt, before);
    });

    test('create keeps the given color', () {
      final note = Note.create(
        ownerId: UserMother.random().id,
        folderId: NoteFolderId.generate(),
        title: NoteTitle.create('Ideas'),
        color: NoteColor.yellow,
      );

      expect(note.color, NoteColor.yellow);
    });

    test('recolor changes the color and bumps updatedAt', () {
      final note = _persistedNote();
      final before = note.updatedAt;

      note.recolor(NoteColor.teal);

      expect(note.color, NoteColor.teal);
      expect(note.updatedAt, isNot(before));
    });

    test('recoloring with the same color does not bump updatedAt', () {
      final note = _persistedNote(color: NoteColor.blue);
      final before = note.updatedAt;

      note.recolor(NoteColor.blue);

      expect(note.updatedAt, before);
    });

    test('a locked note can still be recolored', () {
      final note = _persistedNote(locked: true);

      note.recolor(NoteColor.green);

      expect(note.color, NoteColor.green);
    });

    test('create keeps the given importance', () {
      final note = Note.create(
        ownerId: UserMother.random().id,
        folderId: NoteFolderId.generate(),
        title: NoteTitle.create('Ideas'),
        importance: NoteImportance.high,
      );

      expect(note.importance, NoteImportance.high);
    });

    test('changeImportance changes the importance and bumps updatedAt', () {
      final note = _persistedNote();
      final before = note.updatedAt;

      note.changeImportance(NoteImportance.mid);

      expect(note.importance, NoteImportance.mid);
      expect(note.updatedAt, isNot(before));
    });

    test('changing to the same importance does not bump updatedAt', () {
      final note = _persistedNote(importance: NoteImportance.high);
      final before = note.updatedAt;

      note.changeImportance(NoteImportance.high);

      expect(note.updatedAt, before);
    });

    test('a locked note can still change its importance', () {
      final note = _persistedNote(locked: true);

      note.changeImportance(NoteImportance.high);

      expect(note.importance, NoteImportance.high);
    });

    test('isOwnedBy is true only for its owner', () {
      final note = NoteMother.shoppingList();

      expect(note.isOwnedBy(note.ownerId), isTrue);
      expect(note.isOwnedBy(UserMother.random().id), isFalse);
    });

    test('equality is by id', () {
      expect(NoteMother.random(), isNot(equals(NoteMother.random())));
    });
  });
}
