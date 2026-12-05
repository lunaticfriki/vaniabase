import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:frontend/modules/notes/presentation/latest_notes/latest_notes_view.dart';
import 'package:frontend/modules/notes/presentation/note_card_view.dart';

import '../../application/note/note_read_model_mother.dart';

void main() {
  Future<void> pump(WidgetTester tester, Widget view) =>
      tester.pumpWidget(MaterialApp(home: Scaffold(body: view)));

  group('LatestNotesView', () {
    testWidgets('shows the title and a spinner while loading', (tester) async {
      await pump(
        tester,
        LatestNotesView.loading(onNoteTap: (_) {}, onSeeAll: () {}),
      );

      expect(find.text(latestNotesTitle), findsOneWidget);
      expect(find.byType(CircularProgressIndicator), findsOneWidget);
    });

    testWidgets('shows the title and the message on error', (tester) async {
      await pump(
        tester,
        LatestNotesView.error(
          'The query requires an index',
          onNoteTap: (_) {},
          onSeeAll: () {},
        ),
      );

      expect(find.text(latestNotesTitle), findsOneWidget);
      expect(find.text('The query requires an index'), findsOneWidget);
    });

    testWidgets('shows the title and an empty message with no notes', (
      tester,
    ) async {
      await pump(
        tester,
        LatestNotesView(notes: const [], onNoteTap: (_) {}, onSeeAll: () {}),
      );

      expect(find.text(latestNotesTitle), findsOneWidget);
      expect(find.text('No notes yet.'), findsOneWidget);
    });

    testWidgets('lists the notes and wires taps and See all', (tester) async {
      final notes = NoteReadModelMother.list(3);
      String? tapped;
      var seeAll = false;
      await pump(
        tester,
        LatestNotesView(
          notes: notes,
          onNoteTap: (note) => tapped = note.id,
          onSeeAll: () => seeAll = true,
        ),
      );

      expect(find.byType(NoteCardView), findsNWidgets(3));
      await tester.tap(find.text('Note 1'));
      expect(tapped, notes[1].id);
      await tester.tap(find.text('See all'));
      expect(seeAll, isTrue);
    });

    testWidgets('each note can be pinned or unpinned from home', (
      tester,
    ) async {
      final pinned = NoteReadModelMother.random(id: 'p', pinned: true);
      final unpinned = NoteReadModelMother.random(id: 'u');
      String? toggled;
      await pump(
        tester,
        LatestNotesView(
          notes: [pinned, unpinned],
          onNoteTap: (_) {},
          onSeeAll: () {},
          onTogglePin: (note) => toggled = note.id,
        ),
      );

      expect(find.byTooltip('Unpin'), findsOneWidget);
      expect(find.byTooltip('Pin'), findsOneWidget);
      await tester.tap(find.byKey(const ValueKey('pin-u')));

      expect(toggled, 'u');
    });

    testWidgets('without a pin handler, pinned notes only show the pin', (
      tester,
    ) async {
      await pump(
        tester,
        LatestNotesView(
          notes: [
            NoteReadModelMother.random(id: 'p', pinned: true),
            NoteReadModelMother.random(id: 'u'),
          ],
          onNoteTap: (_) {},
          onSeeAll: () {},
        ),
      );

      expect(find.byType(IconButton), findsNothing);
      expect(find.byKey(const ValueKey('pin-p')), findsNothing);
    });

    for (final (width, shown) in [(1200.0, latestNotesWideCount), (400.0, 6)]) {
      testWidgets('at ${width.toInt()}px wide it shows $shown of 6 notes', (
        tester,
      ) async {
        tester.view.physicalSize = Size(width, 3000);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.reset);
        await pump(
          tester,
          LatestNotesView(
            notes: NoteReadModelMother.list(6),
            onNoteTap: (_) {},
            onSeeAll: () {},
          ),
        );

        expect(find.byType(NoteCardView), findsNWidgets(shown));
      });
    }
  });
}
