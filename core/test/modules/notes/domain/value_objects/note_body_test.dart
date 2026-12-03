import 'package:core/modules/notes/domain/value_objects/note_body.dart';
import 'package:test/test.dart';

void main() {
  group('NoteBody', () {
    test('create accepts a valid value', () {
      expect(NoteBody.create('Milk, eggs, coffee').value, 'Milk, eggs, coffee');
    });

    test('create trims surrounding whitespace', () {
      expect(NoteBody.create('  Milk, eggs, coffee  ').value,
          'Milk, eggs, coffee');
    });

    test('create throws when empty after trim', () {
      expect(
          () => NoteBody.create('   '), throwsA(isA<InvalidNoteBodyError>()));
    });

    test('create throws when longer than 100000 characters', () {
      expect(
        () => NoteBody.create('a' * (100000 + 1)),
        throwsA(isA<InvalidNoteBodyError>()),
      );
    });

    test('create accepts exactly 100000 characters', () {
      expect(NoteBody.create('a' * 100000).value, hasLength(100000));
    });

    test('empty returns the neutral instance', () {
      expect(NoteBody.empty().value, '');
    });

    test('equality is structural', () {
      expect(NoteBody.create('Milk, eggs, coffee'),
          equals(NoteBody.create('Milk, eggs, coffee')));
    });
  });
}
