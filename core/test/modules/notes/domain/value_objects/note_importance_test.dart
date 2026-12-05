import 'package:core/modules/notes/domain/value_objects/note_importance.dart';
import 'package:test/test.dart';

void main() {
  group('NoteImportance', () {
    test('parse returns the importance with that name', () {
      expect(NoteImportance.parse('low'), NoteImportance.low);
      expect(NoteImportance.parse('mid'), NoteImportance.mid);
      expect(NoteImportance.parse('high'), NoteImportance.high);
    });

    test('parse throws on an unknown name', () {
      expect(
        () => NoteImportance.parse('urgent'),
        throwsA(isA<InvalidNoteImportanceError>()),
      );
    });
  });
}
