import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:frontend/modules/notes/application/folder/note_folder_read_model.dart';
import 'package:frontend/modules/notes/application/folder/note_folder_read_service.dart';
import 'package:frontend/modules/notes/application/note/note_read_model.dart';
import 'package:frontend/modules/notes/application/note/note_read_service.dart';
import 'package:frontend/modules/notes/application/note/note_write_service.dart';
import 'package:frontend/modules/notes/application/notes_browser/notes_browser_state_service.dart';
import 'package:mocktail/mocktail.dart';

import '../folder/note_folder_read_model_mother.dart';
import '../note/note_read_model_mother.dart';

class MockNoteFolderReadService extends Mock implements NoteFolderReadService {}

class MockNoteReadService extends Mock implements NoteReadService {}

class MockNoteWriteService extends Mock implements NoteWriteService {}

void main() {
  late MockNoteFolderReadService folderReadService;
  late MockNoteReadService noteReadService;
  late MockNoteWriteService noteWriteService;

  final notesFolder = NoteFolderReadModelMother.random(id: 'f1', name: 'Notes');
  final recipesFolder = NoteFolderReadModelMother.random(
    id: 'f2',
    name: 'Recipes',
  );

  setUp(() {
    folderReadService = MockNoteFolderReadService();
    noteReadService = MockNoteReadService();
    noteWriteService = MockNoteWriteService();
  });

  NotesBrowserLoaded lastLoaded(NotesBrowserStateService service) =>
      service.state as NotesBrowserLoaded;

  group('NotesBrowserStateService', () {
    test('starts in NotesBrowserLoading', () {
      final controller = StreamController<List<NoteFolderReadModel>>();
      addTearDown(controller.close);
      when(
        () => folderReadService.watchFolders(),
      ).thenAnswer((_) => controller.stream);

      final service = NotesBrowserStateService(
        folderReadService,
        noteReadService,
        noteWriteService,
      );

      expect(service.state, isA<NotesBrowserLoading>());
    });

    blocTest<NotesBrowserStateService, NotesBrowserState>(
      'selects the first folder and loads its notes',
      setUp: () {
        when(
          () => folderReadService.watchFolders(),
        ).thenAnswer((_) => Stream.value([notesFolder, recipesFolder]));
        when(() => noteReadService.watchAll(folderId: 'f1')).thenAnswer(
          (_) => Stream.value(NoteReadModelMother.list(3, folderId: 'f1')),
        );
      },
      build: () => NotesBrowserStateService(
        folderReadService,
        noteReadService,
        noteWriteService,
      ),
      expect: () => [
        isA<NotesBrowserLoaded>()
            .having((s) => s.selectedFolderId, 'selected', 'f1')
            .having((s) => s.notesLoading, 'notesLoading', isTrue),
        isA<NotesBrowserLoaded>()
            .having((s) => s.selectedFolder?.name, 'folder', 'Notes')
            .having((s) => s.notes, 'notes', hasLength(3))
            .having((s) => s.notesLoading, 'notesLoading', isFalse),
      ],
    );

    blocTest<NotesBrowserStateService, NotesBrowserState>(
      'honours initialFolderId when that folder exists',
      setUp: () {
        when(
          () => folderReadService.watchFolders(),
        ).thenAnswer((_) => Stream.value([notesFolder, recipesFolder]));
        when(
          () => noteReadService.watchAll(folderId: 'f2'),
        ).thenAnswer((_) => Stream.value(const <NoteReadModel>[]));
      },
      build: () => NotesBrowserStateService(
        folderReadService,
        noteReadService,
        noteWriteService,
        initialFolderId: 'f2',
      ),
      verify: (service) => expect(lastLoaded(service).selectedFolderId, 'f2'),
    );

    blocTest<NotesBrowserStateService, NotesBrowserState>(
      'falls back to the first folder when initialFolderId is unknown',
      setUp: () {
        when(
          () => folderReadService.watchFolders(),
        ).thenAnswer((_) => Stream.value([notesFolder]));
        when(
          () => noteReadService.watchAll(folderId: 'f1'),
        ).thenAnswer((_) => Stream.value(const <NoteReadModel>[]));
      },
      build: () => NotesBrowserStateService(
        folderReadService,
        noteReadService,
        noteWriteService,
        initialFolderId: 'deleted',
      ),
      verify: (service) => expect(lastLoaded(service).selectedFolderId, 'f1'),
    );

    blocTest<NotesBrowserStateService, NotesBrowserState>(
      'selectFolder switches to the other folder notes',
      setUp: () {
        when(
          () => folderReadService.watchFolders(),
        ).thenAnswer((_) => Stream.value([notesFolder, recipesFolder]));
        when(() => noteReadService.watchAll(folderId: 'f1')).thenAnswer(
          (_) => Stream.value(NoteReadModelMother.list(1, folderId: 'f1')),
        );
        when(() => noteReadService.watchAll(folderId: 'f2')).thenAnswer(
          (_) => Stream.value(NoteReadModelMother.list(4, folderId: 'f2')),
        );
      },
      build: () => NotesBrowserStateService(
        folderReadService,
        noteReadService,
        noteWriteService,
      ),
      act: (service) async {
        await Future<void>.delayed(Duration.zero);
        service.selectFolder('f2');
      },
      verify: (service) {
        final state = lastLoaded(service);
        expect(state.selectedFolderId, 'f2');
        expect(state.notes, hasLength(4));
        expect(state.notes.every((n) => n.folderId == 'f2'), isTrue);
      },
    );

    blocTest<NotesBrowserStateService, NotesBrowserState>(
      'lists pinned notes first, keeping recency order within each group',
      setUp: () {
        when(
          () => folderReadService.watchFolders(),
        ).thenAnswer((_) => Stream.value([notesFolder]));
        when(() => noteReadService.watchAll(folderId: 'f1')).thenAnswer(
          (_) => Stream.value([
            NoteReadModelMother.random(id: 'a'),
            NoteReadModelMother.random(id: 'b', pinned: true),
            NoteReadModelMother.random(id: 'c'),
            NoteReadModelMother.random(id: 'd', pinned: true),
          ]),
        );
      },
      build: () => NotesBrowserStateService(
        folderReadService,
        noteReadService,
        noteWriteService,
      ),
      verify: (service) => expect(lastLoaded(service).notes.map((n) => n.id), [
        'b',
        'd',
        'a',
        'c',
      ]),
    );

    blocTest<NotesBrowserStateService, NotesBrowserState>(
      'with no folders it is loaded, with nothing selected and no notes query',
      setUp: () => when(
        () => folderReadService.watchFolders(),
      ).thenAnswer((_) => Stream.value(const <NoteFolderReadModel>[])),
      build: () => NotesBrowserStateService(
        folderReadService,
        noteReadService,
        noteWriteService,
      ),
      expect: () => [
        isA<NotesBrowserLoaded>()
            .having((s) => s.selectedFolderId, 'selected', isNull)
            .having((s) => s.notesLoading, 'notesLoading', isFalse),
      ],
      verify: (_) => verifyNever(
        () => noteReadService.watchAll(folderId: any(named: 'folderId')),
      ),
    );

    blocTest<NotesBrowserStateService, NotesBrowserState>(
      'showNote selects the folder the note belongs to',
      setUp: () {
        when(
          () => folderReadService.watchFolders(),
        ).thenAnswer((_) => Stream.value([notesFolder, recipesFolder]));
        when(
          () => noteReadService.watchAll(folderId: any(named: 'folderId')),
        ).thenAnswer((_) => Stream.value(const <NoteReadModel>[]));
        when(() => noteReadService.getById(id: 'n2')).thenAnswer(
          (_) async => NoteReadModelMother.random(id: 'n2', folderId: 'f2'),
        );
      },
      build: () => NotesBrowserStateService(
        folderReadService,
        noteReadService,
        noteWriteService,
      ),
      act: (service) async {
        await Future<void>.delayed(Duration.zero);
        await service.showNote('n2');
      },
      verify: (service) => expect(lastLoaded(service).selectedFolderId, 'f2'),
    );

    blocTest<NotesBrowserStateService, NotesBrowserState>(
      'a folder picked after showNote wins over the late note lookup',
      setUp: () {
        when(
          () => folderReadService.watchFolders(),
        ).thenAnswer((_) => Stream.value([notesFolder, recipesFolder]));
        when(
          () => noteReadService.watchAll(folderId: any(named: 'folderId')),
        ).thenAnswer((_) => Stream.value(const <NoteReadModel>[]));
        when(() => noteReadService.getById(id: 'n2')).thenAnswer((_) async {
          await Future<void>.delayed(const Duration(milliseconds: 10));
          return NoteReadModelMother.random(id: 'n2', folderId: 'f2');
        });
      },
      build: () => NotesBrowserStateService(
        folderReadService,
        noteReadService,
        noteWriteService,
      ),
      act: (service) async {
        await Future<void>.delayed(Duration.zero);
        final pending = service.showNote('n2');
        service.selectFolder('f1');
        await pending;
      },
      verify: (service) => expect(lastLoaded(service).selectedFolderId, 'f1'),
    );

    blocTest<NotesBrowserStateService, NotesBrowserState>(
      'showNote ignores lookup failures (the note page reports them)',
      setUp: () {
        when(
          () => folderReadService.watchFolders(),
        ).thenAnswer((_) => Stream.value([notesFolder]));
        when(
          () => noteReadService.watchAll(folderId: 'f1'),
        ).thenAnswer((_) => Stream.value(const <NoteReadModel>[]));
        when(
          () => noteReadService.getById(id: 'gone'),
        ).thenAnswer((_) async => throw StateError('not found'));
      },
      build: () => NotesBrowserStateService(
        folderReadService,
        noteReadService,
        noteWriteService,
      ),
      act: (service) async {
        await Future<void>.delayed(Duration.zero);
        await service.showNote('gone');
      },
      verify: (service) => expect(lastLoaded(service).selectedFolderId, 'f1'),
    );

    blocTest<NotesBrowserStateService, NotesBrowserState>(
      'emits NotesBrowserError when the folders stream errors',
      setUp: () => when(
        () => folderReadService.watchFolders(),
      ).thenAnswer((_) => Stream.error(Exception('permission-denied'))),
      build: () => NotesBrowserStateService(
        folderReadService,
        noteReadService,
        noteWriteService,
      ),
      expect: () => [isA<NotesBrowserError>()],
    );

    test(
      'togglePinned pins an unpinned note and unpins a pinned one',
      () async {
        when(
          () => folderReadService.watchFolders(),
        ).thenAnswer((_) => const Stream.empty());
        when(
          () => noteWriteService.update(
            id: any(named: 'id'),
            pinned: any(named: 'pinned'),
          ),
        ).thenAnswer((_) async {});
        final service = NotesBrowserStateService(
          folderReadService,
          noteReadService,
          noteWriteService,
        );
        addTearDown(service.close);

        await service.togglePinned(
          NoteReadModelMother.random(id: 'a', pinned: false),
        );
        await service.togglePinned(
          NoteReadModelMother.random(id: 'b', pinned: true),
        );

        verify(() => noteWriteService.update(id: 'a', pinned: true)).called(1);
        verify(() => noteWriteService.update(id: 'b', pinned: false)).called(1);
      },
    );
  });
}
