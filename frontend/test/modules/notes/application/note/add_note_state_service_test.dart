import 'package:bloc_test/bloc_test.dart';
import 'package:core/modules/notes/domain/value_objects/note_color.dart';
import 'package:core/modules/notes/domain/value_objects/note_importance.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:frontend/modules/notes/application/note/add_note_state_service.dart';
import 'package:frontend/modules/notes/application/note/note_write_service.dart';
import 'package:mocktail/mocktail.dart';

class MockNoteWriteService extends Mock implements NoteWriteService {}

void main() {
  late MockNoteWriteService writeService;

  setUpAll(() {
    registerFallbackValue(NoteColor.none);
    registerFallbackValue(NoteImportance.low);
  });

  setUp(() {
    writeService = MockNoteWriteService();
    when(
      () => writeService.create(
        folderId: any(named: 'folderId'),
        title: any(named: 'title'),
        body: any(named: 'body'),
        pinned: any(named: 'pinned'),
        color: any(named: 'color'),
        importance: any(named: 'importance'),
      ),
    ).thenAnswer((_) async => 'note-1');
  });

  group('AddNoteStateService', () {
    blocTest<AddNoteStateService, AddNoteState>(
      'creates the note with trimmed values and emits its id',
      build: () => AddNoteStateService(writeService),
      act: (service) => service.submit(
        folderId: 'f1',
        title: '  Paella  ',
        body: '\nRice\n',
        pinned: true,
        color: NoteColor.orange,
        importance: NoteImportance.mid,
      ),
      expect: () => [
        isA<AddNoteInProgress>(),
        isA<AddNoteSuccess>().having((s) => s.noteId, 'noteId', 'note-1'),
      ],
      verify: (_) => verify(
        () => writeService.create(
          folderId: 'f1',
          title: 'Paella',
          body: 'Rice',
          pinned: true,
          color: NoteColor.orange,
          importance: NoteImportance.mid,
        ),
      ).called(1),
    );

    blocTest<AddNoteStateService, AddNoteState>(
      'accepts an empty body',
      build: () => AddNoteStateService(writeService),
      act: (service) =>
          service.submit(folderId: 'f1', title: 'Paella', body: '   '),
      expect: () => [isA<AddNoteInProgress>(), isA<AddNoteSuccess>()],
      verify: (_) => verify(
        () => writeService.create(
          folderId: 'f1',
          title: 'Paella',
          body: '',
          pinned: false,
        ),
      ).called(1),
    );

    blocTest<AddNoteStateService, AddNoteState>(
      'fails without writing when the title is blank',
      build: () => AddNoteStateService(writeService),
      act: (service) => service.submit(folderId: 'f1', title: '  ', body: ''),
      expect: () => [isA<AddNoteInProgress>(), isA<AddNoteFailure>()],
      verify: (_) => verifyNever(
        () => writeService.create(
          folderId: any(named: 'folderId'),
          title: any(named: 'title'),
          body: any(named: 'body'),
          pinned: any(named: 'pinned'),
        ),
      ),
    );

    blocTest<AddNoteStateService, AddNoteState>(
      'emits the error when the write fails',
      setUp: () {
        when(
          () => writeService.create(
            folderId: any(named: 'folderId'),
            title: any(named: 'title'),
            body: any(named: 'body'),
            pinned: any(named: 'pinned'),
          ),
        ).thenThrow(Exception('permission denied'));
      },
      build: () => AddNoteStateService(writeService),
      act: (service) =>
          service.submit(folderId: 'f1', title: 'Paella', body: ''),
      expect: () => [
        isA<AddNoteInProgress>(),
        isA<AddNoteFailure>().having(
          (s) => s.message,
          'message',
          contains('permission denied'),
        ),
      ],
    );
  });
}
