import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:frontend/modules/notes/presentation/note_card_view.dart';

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
  });
}
