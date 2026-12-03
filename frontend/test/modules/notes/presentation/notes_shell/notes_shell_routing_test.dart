import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:frontend/composition_root.dart';
import 'package:frontend/modules/notes/application/folder/note_folder_read_service.dart';
import 'package:frontend/modules/notes/application/note/note_read_service.dart';
import 'package:frontend/modules/notes/presentation/note_detail/note_detail_view.dart';
import 'package:frontend/modules/notes/presentation/notes_browser/notes_browser_container.dart';
import 'package:frontend/modules/notes/presentation/note_detail/note_detail_container.dart';
import 'package:frontend/modules/notes/presentation/notes_shell/note_folder_sidebar_view.dart';
import 'package:frontend/modules/notes/presentation/notes_shell/notes_shell_container.dart';
import 'package:go_router/go_router.dart';
import 'package:mocktail/mocktail.dart';

import '../../application/folder/note_folder_read_model_mother.dart';
import '../../application/note/note_read_model_mother.dart';

class MockNoteFolderReadService extends Mock implements NoteFolderReadService {}

class MockNoteReadService extends Mock implements NoteReadService {}

/// Same nesting as app_router.dart: a ShellRoute wrapping both notes routes.
GoRouter _router(String initialLocation) => GoRouter(
  initialLocation: initialLocation,
  routes: [
    ShellRoute(
      builder: (context, state, child) => NotesShellContainer(
        folderId: state.uri.queryParameters['folder'],
        noteId: state.pathParameters['id'],
        child: child,
      ),
      routes: [
        GoRoute(
          path: '/notes',
          builder: (context, state) => const NotesBrowserContainer(),
        ),
        GoRoute(
          path: '/notes/:id',
          builder: (context, state) =>
              NoteDetailContainer(noteId: state.pathParameters['id']!),
        ),
      ],
    ),
  ],
);

void main() {
  late MockNoteFolderReadService folders;
  late MockNoteReadService notes;
  final note = NoteReadModelMother.random(
    id: 'n2',
    folderId: 'f2',
    title: 'Paella',
  );

  setUp(() {
    folders = MockNoteFolderReadService();
    notes = MockNoteReadService();
    when(() => folders.watchFolders()).thenAnswer(
      (_) => Stream.value([
        NoteFolderReadModelMother.random(id: 'f1', name: 'test folder'),
        NoteFolderReadModelMother.random(id: 'f2', name: 'Recipes'),
      ]),
    );
    when(
      () => notes.watchAll(folderId: any(named: 'folderId')),
    ).thenAnswer((_) => Stream.value([note]));
    when(() => notes.getById(id: 'n2')).thenAnswer((_) async => note);
    getIt
      ..registerFactory<NoteFolderReadService>(() => folders)
      ..registerFactory<NoteReadService>(() => notes);
  });

  tearDown(() => getIt.reset());

  Future<void> pumpAt(WidgetTester tester, Size size, String location) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp.router(routerConfig: _router(location)),
    );
    await tester.pumpAndSettle();
  }

  testWidgets(
    'desktop: the folder sidebar stays next to an open note, with its folder selected',
    (tester) async {
      await pumpAt(tester, const Size(1200, 800), '/notes/n2');

      expect(find.byType(NoteDetailView), findsOneWidget);
      expect(find.byType(NoteFolderSidebarView), findsOneWidget);
      final sidebar = tester.widget<NoteFolderSidebarView>(
        find.byType(NoteFolderSidebarView),
      );
      expect(sidebar.selectedFolderId, 'f2');
    },
  );

  testWidgets('desktop: opening a note keeps the same sidebar mounted', (
    tester,
  ) async {
    await pumpAt(tester, const Size(1200, 800), '/notes');
    final sidebarState = tester.element(find.byType(NoteFolderSidebarView));

    await tester.tap(find.text('Paella'));
    await tester.pumpAndSettle();

    expect(find.byType(NoteDetailView), findsOneWidget);
    expect(
      tester.element(find.byType(NoteFolderSidebarView)),
      same(sidebarState),
    );
  });

  testWidgets(
    'desktop: the note starts right after the sidebar, aligned with the notes list',
    (tester) async {
      await pumpAt(tester, const Size(1200, 800), '/notes?folder=f2');
      final listTitleX = tester.getTopLeft(find.text('Recipes').last).dx;

      await tester.tap(find.text('Paella'));
      await tester.pumpAndSettle();
      final noteTitleX = tester.getTopLeft(find.text('Paella').last).dx;

      expect(listTitleX, noteFolderSidebarWidth + 1 + 16);
      expect(noteTitleX, listTitleX);
    },
  );

  testWidgets('mobile: an open note is full screen, without the sidebar', (
    tester,
  ) async {
    await pumpAt(tester, const Size(375, 800), '/notes/n2');

    expect(find.byType(NoteDetailView), findsOneWidget);
    expect(find.byType(NoteFolderSidebarView), findsNothing);
  });
}
