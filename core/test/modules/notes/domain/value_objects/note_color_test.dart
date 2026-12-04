import 'package:core/modules/notes/domain/value_objects/note_color.dart';
import 'package:test/test.dart';

void main() {
  group('NoteColor', () {
    test('parse returns the color with that name', () {
      expect(NoteColor.parse('magenta'), NoteColor.magenta);
      expect(NoteColor.parse('none'), NoteColor.none);
    });

    test('parse throws on an unknown name', () {
      expect(
        () => NoteColor.parse('beige'),
        throwsA(isA<InvalidNoteColorError>()),
      );
    });
  });
}
