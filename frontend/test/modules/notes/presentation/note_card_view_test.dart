import 'package:core/modules/notes/domain/value_objects/note_importance.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:frontend/modules/notes/presentation/note_card_view.dart';
import 'package:pixelarticons/pixel.dart';

import '../application/note/note_read_model_mother.dart';

void main() {
  group('NoteCardView', () {
    testWidgets('previews the body as plain text, without its formatting', (
      tester,
    ) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: SizedBox(
              width: 280,
              height: 220,
              child: NoteCardView(
                note: NoteReadModelMother.random(
                  title: 'Paella',
                  body: '# Ingredients\n- **rice**\n- [x] saffron',
                ),
                onTap: () {},
              ),
            ),
          ),
        ),
      );

      expect(find.text('Ingredients\nrice\nsaffron'), findsOneWidget);
    });

    testWidgets('changes the importance from the card', (tester) async {
      final chosen = <NoteImportance>[];
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: SizedBox(
              width: 280,
              height: 220,
              child: NoteCardView(
                note: NoteReadModelMother.random(id: 'n1'),
                onTap: () {},
                onImportanceChanged: chosen.add,
              ),
            ),
          ),
        ),
      );

      expect(find.byTooltip('Importance: Low'), findsOneWidget);
      await tester.tap(find.byKey(const ValueKey('importance-n1')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('note-importance-high')));
      await tester.pumpAndSettle();

      expect(chosen, [NoteImportance.high]);
    });

    testWidgets('without a callback, shows a raised importance as an icon', (
      tester,
    ) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: SizedBox(
              width: 280,
              height: 220,
              child: NoteCardView(
                note: NoteReadModelMother.random(
                  id: 'n1',
                ).copyWith(importance: NoteImportance.high),
                onTap: () {},
              ),
            ),
          ),
        ),
      );

      expect(find.byKey(const ValueKey('importance-n1')), findsNothing);
      expect(find.byIcon(Pixel.cellularsignal3), findsOneWidget);
    });
  });
}
