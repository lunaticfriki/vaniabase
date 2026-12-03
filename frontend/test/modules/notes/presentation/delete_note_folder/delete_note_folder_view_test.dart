import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:frontend/modules/notes/application/folder/note_move_target.dart';
import 'package:frontend/modules/notes/application/note/note_read_model.dart';
import 'package:frontend/modules/notes/presentation/delete_note_folder/delete_note_folder_view.dart';

import '../../application/folder/note_folder_read_model_mother.dart';
import '../../application/note/note_read_model_mother.dart';

void main() {
  final notes = [
    NoteReadModelMother.random(id: 'a', title: 'Paella'),
    NoteReadModelMother.random(id: 'b', title: 'Gazpacho'),
    NoteReadModelMother.random(id: 'c', title: 'Tortilla'),
  ];
  final otherFolders = [
    NoteFolderReadModelMother.random(id: 'f2', name: 'Recipes'),
  ];

  Future<List<Object>> pump(
    WidgetTester tester, {
    List<NoteReadModel>? withNotes,
    Set<String> selectedIds = const {},
    Map<String, NoteMoveTarget> moves = const {},
  }) async {
    final events = <Object>[];
    tester.view.physicalSize = const Size(1000, 1400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: DeleteNoteFolderView(
            folderName: 'Cooking',
            otherFolders: otherFolders,
            notes: withNotes ?? notes,
            selectedIds: selectedIds,
            moves: moves,
            isDeleting: false,
            errorMessage: null,
            onToggleSelected: events.add,
            onToggleSelectAll: () => events.add('all'),
            onMoveChoice: events.add,
            onDelete: () => events.add('delete'),
            onCancel: () => events.add('cancel'),
          ),
        ),
      ),
    );
    return events;
  }

  group('DeleteNoteFolderView', () {
    testWidgets('says where each note goes, and sums it up', (tester) async {
      await pump(
        tester,
        moves: const {
          'a': ExistingFolderTarget('f2'),
          'b': NewFolderTarget('Archive'),
        },
      );

      expect(find.text('Move to Recipes'), findsOneWidget);
      expect(find.text('Move to new folder "Archive"'), findsOneWidget);
      expect(find.text('Will be deleted'), findsOneWidget);
      expect(
        find.text('2 notes will be moved, 1 note will be deleted.'),
        findsOneWidget,
      );
    });

    testWidgets('tapping a note toggles it', (tester) async {
      final events = await pump(tester);

      await tester.tap(find.text('Gazpacho'));

      expect(events, ['b']);
    });

    testWidgets('the move menu offers other folders and a new one', (
      tester,
    ) async {
      final events = await pump(tester, selectedIds: {'a'});

      await tester.tap(find.byKey(const ValueKey('move-selected')));
      await tester.pumpAndSettle();
      expect(find.text('New folder…'), findsOneWidget);
      expect(find.text("Don't move (delete)"), findsOneWidget);
      await tester.tap(find.text('Recipes'));
      await tester.pumpAndSettle();

      expect(
        events.single,
        isA<MoveToFolderChoice>().having((c) => c.folderId, 'folderId', 'f2'),
      );
    });

    testWidgets('the move menu is disabled with nothing selected', (
      tester,
    ) async {
      await pump(tester);

      await tester.tap(find.byKey(const ValueKey('move-selected')));
      await tester.pumpAndSettle();

      expect(find.text('New folder…'), findsNothing);
    });

    testWidgets('an empty folder can still be deleted', (tester) async {
      final events = await pump(tester, withNotes: const []);

      expect(find.text('This folder is empty.'), findsOneWidget);
      expect(find.text('Only the folder will be deleted.'), findsOneWidget);
      await tester.tap(find.byKey(const ValueKey('delete-folder')));

      expect(events, ['delete']);
    });
  });
}
