import 'package:core/modules/notes/domain/value_objects/folder_name.dart';
import 'package:test/test.dart';

void main() {
  group('FolderName', () {
    test('create accepts a valid value', () {
      expect(FolderName.create('Recipes').value, 'Recipes');
    });

    test('create trims surrounding whitespace', () {
      expect(FolderName.create('  Recipes  ').value, 'Recipes');
    });

    test('create throws when empty after trim', () {
      expect(() => FolderName.create('   '),
          throwsA(isA<InvalidFolderNameError>()));
    });

    test('create throws when longer than 100 characters', () {
      expect(
        () => FolderName.create('a' * (100 + 1)),
        throwsA(isA<InvalidFolderNameError>()),
      );
    });

    test('create accepts exactly 100 characters', () {
      expect(FolderName.create('a' * 100).value, hasLength(100));
    });

    test('empty returns the neutral instance', () {
      expect(FolderName.empty().value, '');
    });

    test('equality is structural', () {
      expect(
          FolderName.create('Recipes'), equals(FolderName.create('Recipes')));
    });
  });
}
