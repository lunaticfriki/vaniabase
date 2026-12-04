import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:frontend/composition_root.dart';
import 'package:frontend/modules/notes/application/folder/note_folder_read_service.dart';
import 'package:frontend/modules/notes/application/note/note_read_service.dart';
import 'package:frontend/modules/notes/application/folder/note_folder_write_service.dart';
import 'package:frontend/modules/notes/application/folder/note_move_target.dart';
import 'package:frontend/modules/notes/application/note/note_write_service.dart';
import 'package:frontend/modules/notes/presentation/all_notes/all_notes_container.dart';
import 'package:frontend/modules/notes/presentation/delete_note_folder/delete_note_folder_container.dart';
import 'package:frontend/modules/notes/presentation/add_note/add_note_container.dart';
import 'package:frontend/modules/notes/presentation/edit_note/edit_note_container.dart';
import 'package:frontend/modules/notes/presentation/note_form/note_form_view.dart';
import 'package:frontend/modules/notes/presentation/notes_browser/notes_browser_container.dart';
import 'package:frontend/modules/notes/presentation/notes_shell/note_folder_sidebar_view.dart';
import 'package:frontend/modules/notes/presentation/notes_shell/notes_shell_container.dart';
import 'package:frontend/modules/notes/presentation/pinned_notes/pinned_notes_container.dart';
import 'package:frontend/shared/rich_text_editor/rich_text_editor.dart';
import 'package:go_router/go_router.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../shared/rich_text_editor/fake_rich_text_editor.dart';
import '../../application/folder/note_folder_read_model_mother.dart';
import '../../application/note/note_read_model_mother.dart';

class MockNoteFolderReadService extends Mock implements NoteFolderReadService {}

class MockNoteReadService extends Mock implements NoteReadService {}

class MockNoteWriteService extends Mock implements NoteWriteService {}

class MockNoteFolderWriteService extends Mock
    implements NoteFolderWriteService {}

GoRouter _router(String initialLocation) => GoRouter(
  initialLocation: initialLocation,
  routes: [
    ShellRoute(
      builder: (context, state, child) => NotesShellContainer(
        path: state.uri.path,
        folderId:
            state.uri.queryParameters['folder'] ??
            state.pathParameters['folderId'],
        noteId: state.pathParameters['id'],
        child: child,
      ),
      routes: [
        GoRoute(
          path: '/notes',
          builder: (context, state) => const NotesBrowserContainer(),
        ),
        GoRoute(
          path: '/notes/all',
          builder: (context, state) => const AllNotesContainer(),
        ),
        GoRoute(
          path: '/notes/pinned',
          builder: (context, state) => const PinnedNotesContainer(),
        ),
        GoRoute(
          path: '/notes/new',
          builder: (context, state) =>
              AddNoteContainer(folderId: state.uri.queryParameters['folder']),
        ),
        GoRoute(
          path: '/notes/:id',
          builder: (context, state) =>
              EditNoteContainer(noteId: state.pathParameters['id']!),
        ),
        GoRoute(
          path: '/notes/folders/:folderId/delete',
          builder: (context, state) => DeleteNoteFolderContainer(
            folderId: state.pathParameters['folderId']!,
          ),
        ),
      ],
    ),
  ],
);

void main() {
  late MockNoteFolderReadService folders;
  late MockNoteReadService notes;
  late MockNoteFolderWriteService folderWrites;
  final note = NoteReadModelMother.random(
    id: 'n2',
    folderId: 'f2',
    title: 'Paella',
  );

  setUp(() {
    folders = MockNoteFolderReadService();
    notes = MockNoteReadService();
    folderWrites = MockNoteFolderWriteService();
    when(
      () => folderWrites.deleteFolder(
        id: any(named: 'id'),
        moves: any(named: 'moves'),
      ),
    ).thenAnswer((_) async {});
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
    when(
      () => notes.watchAll(pinned: true),
    ).thenAnswer((_) => Stream.value([note]));
    when(() => notes.watchAll()).thenAnswer((_) => Stream.value([note]));
    getIt
      ..registerFactory<NoteFolderReadService>(() => folders)
      ..registerFactory<NoteReadService>(() => notes)
      ..registerFactory<NoteWriteService>(MockNoteWriteService.new)
      ..registerFactory<NoteFolderWriteService>(() => folderWrites)
      ..registerFactory<RichTextEditor>(FakeRichTextEditor.new);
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

      expect(find.byType(NoteFormView), findsOneWidget);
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

    expect(find.byType(NoteFormView), findsOneWidget);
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
      final noteBackX = tester
          .getTopLeft(find.byKey(const ValueKey('note-form-back')))
          .dx;

      expect(listTitleX, noteFolderSidebarWidth + 1 + 16);
      expect(noteBackX, listTitleX);
    },
  );

  testWidgets('mobile: an open note is full screen, without the sidebar', (
    tester,
  ) async {
    await pumpAt(tester, const Size(375, 800), '/notes/n2');

    expect(find.byType(NoteFormView), findsOneWidget);
    expect(find.byType(NoteFolderSidebarView), findsNothing);
  });

  testWidgets('desktop: a new note is written next to the sidebar, in the '
      'folder it was started from', (tester) async {
    await pumpAt(tester, const Size(1200, 800), '/notes/new?folder=f2');

    expect(find.byType(NoteFolderSidebarView), findsOneWidget);
    final form = tester.widget<NoteFormView>(find.byType(NoteFormView));
    expect(form.initial.folderId, 'f2');
    verifyNever(() => notes.getById(id: 'new'));
  });

  testWidgets('desktop: an open note is editable right away', (tester) async {
    await pumpAt(tester, const Size(1200, 800), '/notes/n2');

    final form = tester.widget<NoteFormView>(find.byType(NoteFormView));
    expect(form.initial.title, 'Paella');
    expect(form.initial.folderId, 'f2');
    expect(find.byType(NoteFolderSidebarView), findsOneWidget);
  });

  group('deleting a folder', () {
    testWidgets('asks first, and cancelling deletes nothing', (tester) async {
      await pumpAt(tester, const Size(1200, 800), '/notes/folders/f2/delete');

      final sidebar = tester.widget<NoteFolderSidebarView>(
        find.byType(NoteFolderSidebarView),
      );
      expect(sidebar.selectedFolderId, 'f2');
      expect(find.text('Delete "Recipes"'), findsOneWidget);

      await tester.tap(find.byKey(const ValueKey('delete-folder')));
      await tester.pumpAndSettle();
      expect(find.text('Delete folder "Recipes"?'), findsOneWidget);
      expect(
        find.textContaining('1 note will be permanently deleted'),
        findsOneWidget,
      );
      await tester.tap(find.text('Cancel').last);
      await tester.pumpAndSettle();

      verifyNever(
        () => folderWrites.deleteFolder(
          id: any(named: 'id'),
          moves: any(named: 'moves'),
        ),
      );
    });

    testWidgets('moves the chosen notes to a new folder, then deletes', (
      tester,
    ) async {
      await pumpAt(tester, const Size(1200, 800), '/notes/folders/f2/delete');

      await tester.tap(find.text('Paella'));
      await tester.pump();
      await tester.tap(find.byKey(const ValueKey('move-selected')));
      await tester.pumpAndSettle();
      await tester.tap(find.text('New folder…'));
      await tester.pumpAndSettle();
      await tester.enterText(
        find.byKey(const ValueKey('note-folder-name')),
        'Archive',
      );
      await tester.tap(find.text('Move'));
      await tester.pumpAndSettle();
      expect(find.text('Move to new folder "Archive"'), findsOneWidget);

      await tester.tap(find.byKey(const ValueKey('delete-folder')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('confirm-delete-folder')));
      await tester.pumpAndSettle();

      verify(
        () => folderWrites.deleteFolder(
          id: 'f2',
          moves: {'n2': const NewFolderTarget('Archive')},
        ),
      ).called(1);
    });
  });

  testWidgets('desktop: pinned notes sit next to the sidebar, with no '
      'folder highlighted', (tester) async {
    await pumpAt(tester, const Size(1200, 800), '/notes/pinned');

    expect(find.text(pinnedNotesTitle), findsOneWidget);
    final sidebar = tester.widget<NoteFolderSidebarView>(
      find.byType(NoteFolderSidebarView),
    );
    expect(sidebar.selectedFolderId, isNull);
    verifyNever(() => notes.getById(id: 'pinned'));
  });

  testWidgets('desktop: all notes sit next to the sidebar, with no folder '
      'highlighted', (tester) async {
    await pumpAt(tester, const Size(1200, 800), '/notes/all');

    expect(find.text(allNotesTitle), findsOneWidget);
    expect(find.text('Paella'), findsOneWidget);
    final sidebar = tester.widget<NoteFolderSidebarView>(
      find.byType(NoteFolderSidebarView),
    );
    expect(sidebar.selectedFolderId, isNull);
    verifyNever(() => notes.getById(id: 'all'));
  });
}
