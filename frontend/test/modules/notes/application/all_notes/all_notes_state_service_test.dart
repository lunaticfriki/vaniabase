import 'package:bloc_test/bloc_test.dart';
import 'package:core/modules/notes/domain/value_objects/note_importance.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:frontend/modules/notes/application/all_notes/all_notes_state_service.dart';
import 'package:frontend/modules/notes/application/note/note_read_service.dart';
import 'package:frontend/modules/notes/application/note/note_write_service.dart';
import 'package:mocktail/mocktail.dart';

import '../note/note_read_model_mother.dart';

class MockNoteReadService extends Mock implements NoteReadService {}

class MockNoteWriteService extends Mock implements NoteWriteService {}

void main() {
  late MockNoteReadService readService;
  late MockNoteWriteService writeService;
  final notes = [
    NoteReadModelMother.random(id: 'a', folderId: 'f1'),
    NoteReadModelMother.random(id: 'b', folderId: 'f2', pinned: true),
  ];

  setUp(() {
    readService = MockNoteReadService();
    writeService = MockNoteWriteService();
    when(() => readService.watchAll()).thenAnswer((_) => Stream.value(notes));
    when(
      () => writeService.update(
        id: any(named: 'id'),
        pinned: any(named: 'pinned'),
      ),
    ).thenAnswer((_) async {});
  });

  group('AllNotesStateService', () {
    blocTest<AllNotesStateService, AllNotesState>(
      'watches every note, across every folder',
      build: () => AllNotesStateService(readService, writeService),
      expect: () => [
        isA<AllNotesLoaded>().having((s) => s.notes, 'notes', notes),
      ],
      verify: (_) => verify(() => readService.watchAll()).called(1),
    );

    blocTest<AllNotesStateService, AllNotesState>(
      'emits the error when the query fails',
      setUp: () {
        when(
          () => readService.watchAll(),
        ).thenAnswer((_) => Stream.error(Exception('permission-denied')));
      },
      build: () => AllNotesStateService(readService, writeService),
      expect: () => [isA<AllNotesError>()],
    );

    test('togglePinned flips the note\'s pin', () async {
      final service = AllNotesStateService(readService, writeService);
      addTearDown(service.close);

      await service.togglePinned(notes[1]);

      verify(() => writeService.update(id: 'b', pinned: false)).called(1);
    });

    test('changeImportance writes the new importance', () async {
      registerFallbackValue(NoteImportance.low);
      when(
        () => writeService.update(
          id: any(named: 'id'),
          importance: any(named: 'importance'),
        ),
      ).thenAnswer((_) async {});
      final service = AllNotesStateService(readService, writeService);
      addTearDown(service.close);

      await service.changeImportance(notes[1], NoteImportance.high);

      verify(
        () => writeService.update(id: 'b', importance: NoteImportance.high),
      ).called(1);
    });
  });
}
