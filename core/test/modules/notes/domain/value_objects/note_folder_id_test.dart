import 'package:core/modules/notes/domain/value_objects/note_folder_id.dart';
import 'package:test/test.dart';

void main() {
  group('NoteFolderId', () {
    test('generate produces a valid v4 UUID', () {
      final id = NoteFolderId.generate();

      expect(
        id.value,
        matches(
          RegExp(
            r'^[0-9a-f]{8}-[0-9a-f]{4}-4[0-9a-f]{3}-[89ab][0-9a-f]{3}-[0-9a-f]{12}$',
          ),
        ),
      );
    });

    test('generate produces a different id on each call', () {
      expect(NoteFolderId.generate(), isNot(equals(NoteFolderId.generate())));
    });

    test('create accepts a valid v4 UUID string', () {
      const value = '3fa85f64-5717-4562-b3fc-2c963f66afa6';

      expect(NoteFolderId.create(value).value, value);
    });

    test('create throws when the string is not a valid UUID', () {
      expect(
        () => NoteFolderId.create('not-a-uuid'),
        throwsA(isA<InvalidNoteFolderIdError>()),
      );
    });

    test('empty returns the nil UUID sentinel', () {
      expect(
          NoteFolderId.empty().value, '00000000-0000-0000-0000-000000000000');
    });

    test('equality is structural', () {
      const value = '3fa85f64-5717-4562-b3fc-2c963f66afa6';

      expect(NoteFolderId.create(value), equals(NoteFolderId.create(value)));
    });
  });
}
