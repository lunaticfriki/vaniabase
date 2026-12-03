import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:frontend/modules/notes/presentation/note_tile_view.dart';
import 'package:frontend/modules/notes/presentation/notes_browser/notes_browser_view.dart';

import '../../application/folder/note_folder_read_model_mother.dart';
import '../../application/note/note_read_model_mother.dart';

void main() {
  final folders = [
    NoteFolderReadModelMother.random(id: 'f1', name: 'test folder'),
    NoteFolderReadModelMother.random(id: 'f2', name: 'Recipes'),
  ];

  Future<void> pumpAt(WidgetTester tester, Size size) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: NotesBrowserView(
            folders: folders,
            selectedFolderId: 'f1',
            notes: [
              NoteReadModelMother.random(folderId: 'f1', title: 'test title'),
            ],
            notesLoading: false,
            onFolderSelected: (_) {},
            onNoteTap: (_) {},
          ),
        ),
      ),
    );
  }

  group('NotesBrowserView', () {
    testWidgets('wide: only the notes pane (the shell draws the sidebar)', (
      tester,
    ) async {
      await pumpAt(tester, const Size(1200, 800));

      expect(find.byType(NoteTileView), findsOneWidget);
      expect(find.byType(ChoiceChip), findsNothing);
      expect(find.text('Folders'), findsNothing);
    });

    testWidgets('narrow: folder chips above the notes', (tester) async {
      await pumpAt(tester, const Size(375, 800));

      expect(find.byType(ChoiceChip), findsNWidgets(2));
      expect(find.byType(NoteTileView), findsOneWidget);
    });
  });
}
