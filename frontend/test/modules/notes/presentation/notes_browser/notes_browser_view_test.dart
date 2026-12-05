import 'package:flutter/material.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:frontend/modules/notes/application/folder/note_folder_read_model.dart';
import 'package:frontend/modules/notes/application/note/note_read_model.dart';
import 'package:frontend/modules/notes/presentation/note_card_view.dart';
import 'package:frontend/modules/notes/presentation/notes_browser/notes_browser_view.dart';

import '../../application/folder/note_folder_read_model_mother.dart';
import '../../application/note/note_read_model_mother.dart';

void main() {
  final folders = [
    NoteFolderReadModelMother.random(id: 'f1', name: 'test folder'),
    NoteFolderReadModelMother.random(id: 'f2', name: 'Recipes'),
  ];

  Future<void> pumpAt(
    WidgetTester tester,
    Size size, {
    List<NoteFolderReadModel>? withFolders,
    VoidCallback? onNewNote,
    VoidCallback? onNewFolder,
    void Function(NoteFolderReadModel folder)? onRenameFolder,
    void Function(NoteFolderReadModel folder)? onDeleteFolder,
    void Function(NoteReadModel note)? onTogglePin,
    void Function(int oldIndex, int newIndex)? onReorder,
    List<NoteReadModel>? notes,
  }) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: NotesBrowserView(
            folders: withFolders ?? folders,
            selectedFolderId: 'f1',
            notes:
                notes ??
                [
                  NoteReadModelMother.random(
                    id: 'n1',
                    folderId: 'f1',
                    title: 'test title',
                  ),
                ],
            notesLoading: false,
            onFolderSelected: (_) {},
            onNoteTap: (_) {},
            onTogglePin: onTogglePin ?? (_) {},
            onImportanceChanged: (_, _) {},
            onReorder: onReorder ?? (_, _) {},
            onNewNote: onNewNote ?? () {},
            onNewFolder: onNewFolder ?? () {},
            onRenameFolder: onRenameFolder ?? (_) {},
            onDeleteFolder: onDeleteFolder ?? (_) {},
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

      expect(find.byType(NoteCardView), findsOneWidget);
      expect(find.byType(ChoiceChip), findsNothing);
      expect(find.text('Folders'), findsNothing);
    });

    testWidgets('narrow: folder chips above the notes', (tester) async {
      await pumpAt(tester, const Size(375, 800));

      expect(find.byType(ChoiceChip), findsNWidgets(2));
      expect(find.byType(NoteCardView), findsOneWidget);
    });

    testWidgets('new note is a floating button', (tester) async {
      await pumpAt(tester, const Size(375, 800));

      expect(
        find.descendant(
          of: find.byType(FloatingActionButton),
          matching: find.byTooltip('New note'),
        ),
        findsOneWidget,
      );
    });

    testWidgets('new note is offered for the selected folder', (tester) async {
      var tapped = false;
      await pumpAt(
        tester,
        const Size(1200, 800),
        onNewNote: () => tapped = true,
      );

      await tester.tap(find.byKey(const ValueKey('new-note')));

      expect(tapped, isTrue);
    });

    testWidgets('rename renames the selected folder', (tester) async {
      NoteFolderReadModel? renamed;
      await pumpAt(
        tester,
        const Size(1200, 800),
        onRenameFolder: (folder) => renamed = folder,
      );

      await tester.tap(find.byKey(const ValueKey('rename-folder')));

      expect(renamed?.id, 'f1');
    });

    testWidgets('delete deletes the selected folder', (tester) async {
      NoteFolderReadModel? deleted;
      await pumpAt(
        tester,
        const Size(1200, 800),
        onDeleteFolder: (folder) => deleted = folder,
      );

      await tester.tap(find.byKey(const ValueKey('delete-folder')));

      expect(deleted?.id, 'f1');
    });

    testWidgets('narrow: the first chip creates a new folder', (tester) async {
      var tapped = false;
      await pumpAt(
        tester,
        const Size(375, 800),
        onNewFolder: () => tapped = true,
      );

      await tester.tap(find.byKey(const ValueKey('new-folder')));

      expect(tapped, isTrue);
    });

    testWidgets('narrow: "New folder" first, then folders by name', (
      tester,
    ) async {
      await pumpAt(
        tester,
        const Size(375, 800),
        withFolders: [
          NoteFolderReadModelMother.random(id: 'a', name: 'zebra'),
          NoteFolderReadModelMother.random(id: 'b', name: 'Apple'),
          NoteFolderReadModelMother.random(id: 'c', name: 'mango'),
        ],
      );

      double x(String key) => tester.getTopLeft(find.byKey(ValueKey(key))).dx;
      expect(x('new-folder'), lessThan(x('folder-b')));
      expect(x('folder-b'), lessThan(x('folder-c')));
      expect(x('folder-c'), lessThan(x('folder-a')));
    });

    testWidgets('without folders, offers to create the first one', (
      tester,
    ) async {
      var tapped = false;
      await pumpAt(
        tester,
        const Size(1200, 800),
        withFolders: const [],
        onNewFolder: () => tapped = true,
      );

      expect(find.text('No folders yet.'), findsOneWidget);
      expect(find.byKey(const ValueKey('new-note')), findsNothing);
      await tester.tap(find.text('New folder'));

      expect(tapped, isTrue);
    });

    testWidgets('each note has a pin button', (tester) async {
      NoteReadModel? toggled;
      await pumpAt(
        tester,
        const Size(1200, 800),
        onTogglePin: (note) => toggled = note,
      );

      expect(find.byTooltip('Pin'), findsOneWidget);
      await tester.tap(find.byKey(const ValueKey('pin-n1')));

      expect(toggled?.id, 'n1');
    });

    testWidgets('narrow: the selected folder chip has no checkmark', (
      tester,
    ) async {
      await pumpAt(tester, const Size(375, 800));

      final chips = tester.widgetList<ChoiceChip>(find.byType(ChoiceChip));
      expect(chips.every((chip) => chip.showCheckmark == false), isTrue);
      expect(chips.where((chip) => chip.selected), hasLength(1));
    });

    Future<List<(int, int)>> dragOnto(
      WidgetTester tester,
      Finder from,
      String toTitle, {
      bool longPress = false,
    }) async {
      final moves = <(int, int)>[];
      await pumpAt(
        tester,
        const Size(1200, 800),
        notes: [
          for (final id in ['a', 'b', 'c'])
            NoteReadModelMother.random(id: id, folderId: 'f1', title: id),
        ],
        onReorder: (from, to) => moves.add((from, to)),
      );

      final start = tester.getCenter(from);
      final target = tester.getCenter(
        find.ancestor(of: find.text(toTitle), matching: find.byType(Card)),
      );
      final gesture = await tester.startGesture(start);
      if (longPress) await tester.pump(kLongPressTimeout * 2);
      await tester.pump();
      const steps = 20;
      final step = (target - start) / steps.toDouble();
      for (var i = 0; i < steps; i++) {
        await gesture.moveBy(step);
        await tester.pump(const Duration(milliseconds: 16));
      }
      await gesture.up();
      await tester.pumpAndSettle();
      return moves;
    }

    testWidgets('notes are cards in a grid', (tester) async {
      await pumpAt(
        tester,
        const Size(1200, 800),
        notes: [
          for (final id in ['a', 'b'])
            NoteReadModelMother.random(id: id, folderId: 'f1', title: id),
        ],
      );

      final a = tester.getTopLeft(find.byType(NoteCardView).first);
      final b = tester.getTopLeft(find.byType(NoteCardView).last);
      expect(b.dy, a.dy);
      expect(b.dx, greaterThan(a.dx));
    });

    testWidgets('a card previews several lines of the body', (tester) async {
      await pumpAt(
        tester,
        const Size(1200, 800),
        notes: [
          NoteReadModelMother.random(
            id: 'n1',
            folderId: 'f1',
            title: 'with body',
            body: 'first line\nsecond line',
          ),
        ],
      );

      expect(find.text('first line\nsecond line'), findsOneWidget);
    });

    testWidgets('dragging a note by its handle onto another reorders it', (
      tester,
    ) async {
      final moves = await dragOnto(
        tester,
        find.byKey(const ValueKey('drag-a')),
        'b',
      );

      expect(moves, [(0, 1)]);
    });

    testWidgets('long-pressing a card and dropping it reorders it', (
      tester,
    ) async {
      final moves = await dragOnto(
        tester,
        find.text('c'),
        'a',
        longPress: true,
      );

      expect(moves, [(2, 0)]);
    });
  });
}
