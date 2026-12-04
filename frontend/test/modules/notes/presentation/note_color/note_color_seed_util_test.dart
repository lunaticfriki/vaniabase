import 'package:core/modules/notes/domain/value_objects/note_color.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:frontend/modules/notes/presentation/note_color/note_color_seed_util.dart';
import 'package:frontend/shared/theme/app_theme.dart';

void main() {
  group('noteColorSeedUtil', () {
    test('none has no seed', () {
      expect(noteColorSeedUtil(NoteColor.none), isNull);
    });

    test('offers exactly the layout accent colors', () {
      final colored = NoteColor.values.where((c) => c != NoteColor.none);

      expect(
        colored.map(noteColorSeedUtil).toList(),
        AppAccentColor.values.map((accent) => accent.seed).toList(),
      );
    });
  });
}
