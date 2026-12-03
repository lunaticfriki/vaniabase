import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:frontend/modules/notes/presentation/note_card_view.dart';
import 'package:frontend/modules/notes/presentation/pinned_notes/pinned_notes_view.dart';

import '../../application/note/note_read_model_mother.dart';

void main() {
  group('PinnedNotesView', () {
    testWidgets('shows the pinned notes as cards, each with an unpin button', (
      tester,
    ) async {
      String? unpinned;
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: PinnedNotesView(
              notes: [
                NoteReadModelMother.random(id: 'a', pinned: true),
                NoteReadModelMother.random(id: 'b', pinned: true),
              ],
              onNoteTap: (_) {},
              onTogglePin: (note) => unpinned = note.id,
            ),
          ),
        ),
      );

      expect(find.text(pinnedNotesTitle), findsOneWidget);
      expect(find.text('2 notes'), findsOneWidget);
      expect(find.byType(NoteCardView), findsNWidgets(2));
      expect(find.byTooltip('Unpin'), findsNWidgets(2));
      await tester.tap(find.byKey(const ValueKey('pin-b')));

      expect(unpinned, 'b');
    });

    testWidgets('says so when nothing is pinned', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: PinnedNotesView(
              notes: const [],
              onNoteTap: (_) {},
              onTogglePin: (_) {},
            ),
          ),
        ),
      );

      expect(find.text('No pinned notes.'), findsOneWidget);
    });
  });
}
