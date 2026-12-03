import 'package:core/modules/identity/domain/value_objects/user_id.dart';
import 'package:core/modules/notes/domain/entities/note.dart';
import 'package:core/modules/notes/domain/value_objects/note_body.dart';
import 'package:core/modules/notes/domain/value_objects/note_folder_id.dart';
import 'package:core/modules/notes/domain/value_objects/note_id.dart';
import 'package:core/modules/notes/domain/value_objects/note_title.dart';
import 'package:core/shared/value_objects/timestamp.dart';
import 'package:test/test.dart';

import '../../../identity/domain/entities/user_mother.dart';
import 'note_mother.dart';

Note _persistedNote({NoteFolderId? folderId, bool pinned = false}) {
  final at = Timestamp.at(DateTime(2026, 1, 1));
  return Note.fromPersistence(
    id: NoteId.generate(),
    ownerId: UserMother.random().id,
    folderId: folderId ?? NoteFolderId.generate(),
    title: NoteTitle.create('Shopping list'),
    body: NoteBody.create('Milk'),
    pinned: pinned,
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
