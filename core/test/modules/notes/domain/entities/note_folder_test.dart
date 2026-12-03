import 'package:core/modules/identity/domain/value_objects/user_id.dart';
import 'package:core/modules/notes/domain/entities/note_folder.dart';
import 'package:core/modules/notes/domain/value_objects/folder_name.dart';
import 'package:core/modules/notes/domain/value_objects/note_folder_id.dart';
import 'package:core/shared/value_objects/timestamp.dart';
import 'package:test/test.dart';

import '../../../identity/domain/entities/user_mother.dart';
import 'note_folder_mother.dart';

void main() {
  group('NoteFolder', () {
    test('create builds a folder with a fresh id and matching timestamps', () {
      final ownerId = UserMother.random().id;

      final folder = NoteFolder.create(
        ownerId: ownerId,
        name: FolderName.create('Recipes'),
      );

      expect(folder.ownerId, ownerId);
      expect(folder.name, FolderName.create('Recipes'));
      expect(folder.id, isNot(equals(NoteFolderId.empty())));
      expect(folder.createdAt, folder.updatedAt);
    });

    test('fromPersistence restores every field as given', () {
      final id = NoteFolderId.generate();
      final ownerId = UserMother.random().id;
      final createdAt = Timestamp.at(DateTime(2026, 1, 1));
      final updatedAt = Timestamp.at(DateTime(2026, 2, 1));

      final folder = NoteFolder.fromPersistence(
        id: id,
        ownerId: ownerId,
        name: FolderName.create('Notes'),
        createdAt: createdAt,
        updatedAt: updatedAt,
      );

      expect(folder.id, id);
      expect(folder.ownerId, ownerId);
      expect(folder.name, FolderName.create('Notes'));
      expect(folder.createdAt, createdAt);
      expect(folder.updatedAt, updatedAt);
    });

    test('empty returns the neutral instance', () {
      final folder = NoteFolder.empty();

      expect(folder.id, NoteFolderId.empty());
      expect(folder.ownerId, UserId.empty());
      expect(folder.name, FolderName.empty());
    });

    test('rename changes the name and bumps updatedAt', () {
      final folder = NoteFolder.fromPersistence(
        id: NoteFolderId.generate(),
        ownerId: UserMother.random().id,
        name: FolderName.create('Notes'),
        createdAt: Timestamp.at(DateTime(2026, 1, 1)),
        updatedAt: Timestamp.at(DateTime(2026, 1, 1)),
      );

      folder.rename(FolderName.create('Ideas'));

      expect(folder.name, FolderName.create('Ideas'));
      expect(folder.updatedAt.isAfter(folder.createdAt), isTrue);
    });

    test('isOwnedBy is true only for its owner', () {
      final folder = NoteFolderMother.notes();

      expect(folder.isOwnedBy(folder.ownerId), isTrue);
      expect(folder.isOwnedBy(UserMother.random().id), isFalse);
    });

    test('equality is by id', () {
      final first = NoteFolderMother.notes();
      final second = NoteFolderMother.notes();

      expect(first, isNot(equals(second)));
      expect(first, equals(first));
    });
  });
}
