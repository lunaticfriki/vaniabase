import 'package:bloc_test/bloc_test.dart';
import 'package:core/modules/notes/domain/value_objects/note_color.dart';
import 'package:core/modules/notes/domain/value_objects/note_importance.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:frontend/modules/notes/application/note/edit_note_state_service.dart';
import 'package:frontend/modules/notes/application/note/note_read_service.dart';
import 'package:frontend/modules/notes/application/note/note_write_service.dart';
import 'package:mocktail/mocktail.dart';

import 'note_read_model_mother.dart';

class MockNoteReadService extends Mock implements NoteReadService {}

class MockNoteWriteService extends Mock implements NoteWriteService {}

Future<void> _settleLoad() => Future<void>.delayed(Duration.zero);

void main() {
  late MockNoteReadService readService;
  late MockNoteWriteService writeService;
  final note = NoteReadModelMother.random(
    id: 'n1',
    folderId: 'f1',
    title: 'Paella',
  );

  setUpAll(() {
    registerFallbackValue(NoteColor.none);
    registerFallbackValue(NoteImportance.low);
  });

  setUp(() {
    readService = MockNoteReadService();
    writeService = MockNoteWriteService();
    when(() => readService.getById(id: 'n1')).thenAnswer((_) async => note);
    when(
      () => writeService.update(
        id: any(named: 'id'),
        folderId: any(named: 'folderId'),
        title: any(named: 'title'),
        body: any(named: 'body'),
        pinned: any(named: 'pinned'),
        locked: any(named: 'locked'),
        color: any(named: 'color'),
        importance: any(named: 'importance'),
      ),
    ).thenAnswer((_) async {});
    when(() => writeService.delete(id: 'n1')).thenAnswer((_) async {});
  });

  EditNoteStateService build() =>
      EditNoteStateService(readService, writeService, 'n1');

  group('EditNoteStateService', () {
    blocTest<EditNoteStateService, EditNoteState>(
      'loads the note on construction',
      build: build,
      expect: () => [
        isA<EditNoteReady>().having((s) => s.note.id, 'note.id', 'n1'),
      ],
    );

    blocTest<EditNoteStateService, EditNoteState>(
      'emits EditNoteLoadFailure when loading fails',
      setUp: () {
        when(
          () => readService.getById(id: 'n1'),
        ).thenAnswer((_) async => throw StateError('note "n1" not found'));
      },
      build: build,
      expect: () => [isA<EditNoteLoadFailure>()],
    );

    blocTest<EditNoteStateService, EditNoteState>(
      'saves in place, moving the note to another folder',
      build: build,
      act: (service) async {
        await _settleLoad();
        await service.save(
          folderId: 'f2',
          title: ' Paella valenciana ',
          body: 'Rice',
        );
      },
      skip: 1,
      expect: () => [
        isA<EditNoteReady>().having((s) => s.isSubmitting, 'submitting', true),
        isA<EditNoteReady>()
            .having((s) => s.justSaved, 'justSaved', true)
            .having((s) => s.note.title, 'title', 'Paella valenciana')
            .having((s) => s.note.folderId, 'folderId', 'f2'),
      ],
      verify: (_) => verify(
        () => writeService.update(
          id: 'n1',
          folderId: 'f2',
          title: 'Paella valenciana',
          body: 'Rice',
        ),
      ).called(1),
    );

    blocTest<EditNoteStateService, EditNoteState>(
      'saving in the same folder does not send the folder (it stays in place)',
      build: build,
      act: (service) async {
        await _settleLoad();
        await service.save(folderId: 'f1', title: 'Paella', body: 'Rice');
      },
      verify: (_) => verify(
        () => writeService.update(id: 'n1', title: 'Paella', body: 'Rice'),
      ).called(1),
    );

    blocTest<EditNoteStateService, EditNoteState>(
      'keeps the form with an error when the title is blank',
      build: build,
      act: (service) async {
        await _settleLoad();
        await service.save(folderId: 'f1', title: '', body: '');
      },
      skip: 1,
      expect: () => [
        isA<EditNoteReady>().having(
          (s) => s.submitError,
          'submitError',
          isNotNull,
        ),
      ],
    );

    blocTest<EditNoteStateService, EditNoteState>(
      'locking saves what was typed along with the lock',
      build: build,
      act: (service) async {
        await _settleLoad();
        await service.lock(folderId: 'f1', title: 'Paella', body: 'Saffron');
      },
      skip: 2,
      expect: () => [
        isA<EditNoteReady>()
            .having((s) => s.note.locked, 'locked', true)
            .having((s) => s.note.body, 'body', 'Saffron'),
      ],
      verify: (_) => verify(
        () => writeService.update(
          id: 'n1',
          title: 'Paella',
          body: 'Saffron',
          locked: true,
        ),
      ).called(1),
    );

    group('a locked note', () {
      setUp(() {
        when(() => readService.getById(id: 'n1')).thenAnswer(
          (_) async => NoteReadModelMother.random(
            id: 'n1',
            folderId: 'f1',
            locked: true,
          ),
        );
      });

      blocTest<EditNoteStateService, EditNoteState>(
        'cannot be saved',
        build: build,
        act: (service) async {
          await _settleLoad();
          await service.save(folderId: 'f1', title: 'Hacked', body: '');
        },
        skip: 1,
        expect: () => [
          isA<EditNoteReady>().having(
            (s) => s.submitError,
            'submitError',
            isNotNull,
          ),
        ],
        verify: (_) => verifyNever(
          () => writeService.update(
            id: any(named: 'id'),
            title: any(named: 'title'),
            body: any(named: 'body'),
          ),
        ),
      );

      blocTest<EditNoteStateService, EditNoteState>(
        'cannot be deleted',
        build: build,
        act: (service) async {
          await _settleLoad();
          await service.delete();
        },
        verify: (_) => verifyNever(() => writeService.delete(id: 'n1')),
      );

      blocTest<EditNoteStateService, EditNoteState>(
        'unlocks with a write of the lock alone',
        build: build,
        act: (service) async {
          await _settleLoad();
          await service.unlock();
        },
        skip: 2,
        expect: () => [
          isA<EditNoteReady>()
              .having((s) => s.note.locked, 'locked', false)
              .having((s) => s.justSaved, 'justSaved', false),
        ],
        verify: (_) => verify(
          () => writeService.update(id: 'n1', locked: false),
        ).called(1),
      );
    });

    blocTest<EditNoteStateService, EditNoteState>(
      'pins right away, without touching the text',
      build: build,
      act: (service) async {
        await _settleLoad();
        await service.togglePinned();
      },
      skip: 2,
      expect: () => [
        isA<EditNoteReady>().having((s) => s.note.pinned, 'pinned', true),
      ],
      verify: (_) =>
          verify(() => writeService.update(id: 'n1', pinned: true)).called(1),
    );

    blocTest<EditNoteStateService, EditNoteState>(
      'recolors right away, without touching the text',
      build: build,
      act: (service) async {
        await _settleLoad();
        await service.recolor(NoteColor.yellow);
      },
      skip: 2,
      expect: () => [
        isA<EditNoteReady>().having(
          (s) => s.note.color,
          'color',
          NoteColor.yellow,
        ),
      ],
      verify: (_) => verify(
        () => writeService.update(id: 'n1', color: NoteColor.yellow),
      ).called(1),
    );

    blocTest<EditNoteStateService, EditNoteState>(
      'changes the importance right away, without touching the text',
      build: build,
      act: (service) async {
        await _settleLoad();
        await service.changeImportance(NoteImportance.high);
      },
      skip: 2,
      expect: () => [
        isA<EditNoteReady>().having(
          (s) => s.note.importance,
          'importance',
          NoteImportance.high,
        ),
      ],
      verify: (_) => verify(
        () => writeService.update(id: 'n1', importance: NoteImportance.high),
      ).called(1),
    );

    blocTest<EditNoteStateService, EditNoteState>(
      'recolors a locked note too',
      setUp: () => when(
        () => readService.getById(id: 'n1'),
      ).thenAnswer((_) async => note.copyWith(locked: true)),
      build: build,
      act: (service) async {
        await _settleLoad();
        await service.recolor(NoteColor.teal);
      },
      skip: 2,
      expect: () => [
        isA<EditNoteReady>().having(
          (s) => s.note.color,
          'color',
          NoteColor.teal,
        ),
      ],
    );

    blocTest<EditNoteStateService, EditNoteState>(
      'deletes the note and reports the folder it was in',
      build: build,
      act: (service) async {
        await _settleLoad();
        await service.delete();
      },
      skip: 1,
      expect: () => [
        isA<EditNoteReady>().having((s) => s.isSubmitting, 'submitting', true),
        isA<EditNoteDeleted>().having((s) => s.folderId, 'folderId', 'f1'),
      ],
      verify: (_) => verify(() => writeService.delete(id: 'n1')).called(1),
    );
  });
}
