import 'package:bloc_test/bloc_test.dart';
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
      'saves every field, moving the note to another folder',
      build: build,
      act: (service) async {
        await _settleLoad();
        await service.submit(
          folderId: 'f2',
          title: ' Paella valenciana ',
          body: 'Rice',
          pinned: true,
        );
      },
      skip: 1,
      expect: () => [
        isA<EditNoteReady>().having((s) => s.isSubmitting, 'submitting', true),
        isA<EditNoteSuccess>().having((s) => s.noteId, 'noteId', 'n1'),
      ],
      verify: (_) => verify(
        () => writeService.update(
          id: 'n1',
          folderId: 'f2',
          title: 'Paella valenciana',
          body: 'Rice',
          pinned: true,
        ),
      ).called(1),
    );

    blocTest<EditNoteStateService, EditNoteState>(
      'keeps the form with an error when the title is blank',
      build: build,
      act: (service) async {
        await _settleLoad();
        await service.submit(
          folderId: 'f1',
          title: '',
          body: '',
          pinned: false,
        );
      },
      skip: 1,
      expect: () => [
        isA<EditNoteReady>().having((s) => s.isSubmitting, 'submitting', true),
        isA<EditNoteReady>().having(
          (s) => s.submitError,
          'submitError',
          isNotNull,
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
