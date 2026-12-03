import 'package:core/modules/notes/domain/value_objects/note_title.dart';
import 'package:test/test.dart';

void main() {
  group('NoteTitle', () {
    test('create accepts a valid value', () {
      expect(NoteTitle.create('Shopping list').value, 'Shopping list');
    });

    test('create trims surrounding whitespace', () {
      expect(NoteTitle.create('  Shopping list  ').value, 'Shopping list');
    });

    test('create throws when empty after trim', () {
      expect(
          () => NoteTitle.create('   '), throwsA(isA<InvalidNoteTitleError>()));
    });

    test('create throws when longer than 200 characters', () {
      expect(
        () => NoteTitle.create('a' * (200 + 1)),
        throwsA(isA<InvalidNoteTitleError>()),
      );
    });

    test('create accepts exactly 200 characters', () {
      expect(NoteTitle.create('a' * 200).value, hasLength(200));
    });

    test('empty returns the neutral instance', () {
      expect(NoteTitle.empty().value, '');
    });

    test('equality is structural', () {
      expect(NoteTitle.create('Shopping list'),
          equals(NoteTitle.create('Shopping list')));
    });
  });
}
