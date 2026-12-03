import 'package:flutter_test/flutter_test.dart';

import 'note_read_model_mother.dart';

void main() {
  group('NoteReadModel.preview', () {
    test('is the first non-empty line of the body, trimmed', () {
      final note = NoteReadModelMother.random(
        body: '\n  \n  First line \nSecond',
      );

      expect(note.preview, 'First line');
    });

    test('drops the formatting', () {
      expect(
        NoteReadModelMother.random(body: '\n# **Paella** for *four*').preview,
        'Paella for four',
      );
    });

    test('is empty when the body has no text', () {
      expect(NoteReadModelMother.random(body: ' \n ').preview, '');
    });
  });
}
