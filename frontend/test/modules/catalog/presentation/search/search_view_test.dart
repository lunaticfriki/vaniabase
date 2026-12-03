import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:frontend/modules/catalog/application/search/search_state_service.dart';
import 'package:frontend/modules/catalog/presentation/search/search_view.dart';
import 'package:frontend/modules/notes/application/note/note_read_model.dart';
import 'package:frontend/modules/notes/presentation/note_card_grid_view.dart';
import 'package:frontend/modules/notes/presentation/note_card_view.dart';
import 'package:frontend/shared/layout/item_view_mode.dart';

import '../../../notes/application/note/note_read_model_mother.dart';
import '../../application/item/item_read_model_mother.dart';

void main() {
  Future<List<NoteReadModel>> pump(
    WidgetTester tester,
    SearchState state,
  ) async {
    final tapped = <NoteReadModel>[];
    tester.view.physicalSize = const Size(1200, 1600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SearchView(
            state: state,
            controller: TextEditingController(),
            onQueryChanged: (_) {},
            onItemTap: (_) {},
            onNoteTap: tapped.add,
            noteResultsBuilder: (notes, onNoteTap) =>
                NoteCardGridView(notes: notes, onNoteTap: onNoteTap),
            viewMode: ItemViewMode.grid,
            onViewModeChanged: (_) {},
          ),
        ),
      ),
    );
    return tapped;
  }

  group('SearchView', () {
    testWidgets('shows matching notes as cards, which open when tapped', (
      tester,
    ) async {
      final note = NoteReadModelMother.random(
        id: 'n1',
        title: 'Reading list',
        body: '**Dune**, again',
      );
      final tapped = await pump(
        tester,
        SearchLoaded(
          'dune',
          [ItemReadModelMother.random(id: 'i1', title: 'Dune')],
          notes: [note],
        ),
      );

      expect(find.text('Notes (1)'), findsOneWidget);
      expect(find.text('Items (1)'), findsOneWidget);
      expect(find.text('Reading list'), findsOneWidget);
      expect(find.byType(NoteCardView), findsOneWidget);
      expect(find.text('Dune, again'), findsOneWidget);

      await tester.tap(find.text('Reading list'));
      expect(tapped, [note]);
    });

    testWidgets('says so when neither items nor notes match', (tester) async {
      await pump(tester, const SearchLoaded('zzz', []));

      expect(find.text('No results for "zzz".'), findsOneWidget);
      expect(find.textContaining('Notes ('), findsNothing);
    });
  });
}
