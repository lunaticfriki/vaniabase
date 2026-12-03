import 'package:core/modules/notes/domain/value_objects/note_body.dart';
import 'package:core/modules/notes/domain/value_objects/note_title.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:frontend/modules/notes/application/note/validate_note_input_util.dart';

void main() {
  group('validateNoteInputUtil', () {
    test('trims the title and the body', () {
      final input = validateNoteInputUtil(title: ' Paella ', body: '\nRice\n');

      expect(input.title, 'Paella');
      expect(input.body, 'Rice');
    });

    test('allows an empty body', () {
      expect(validateNoteInputUtil(title: 'Paella', body: '  ').body, '');
    });

    test('rejects a blank title', () {
      expect(
        () => validateNoteInputUtil(title: '   ', body: 'Rice'),
        throwsA(isA<InvalidNoteTitleError>()),
      );
    });

    test('rejects a title over 200 characters', () {
      expect(
        () => validateNoteInputUtil(title: 'a' * 201, body: ''),
        throwsA(isA<InvalidNoteTitleError>()),
      );
    });

    test('rejects a body over 100000 characters', () {
      expect(
        () => validateNoteInputUtil(title: 'Paella', body: 'a' * 100001),
        throwsA(isA<InvalidNoteBodyError>()),
      );
    });
  });
}
