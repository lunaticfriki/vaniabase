import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:core/modules/notes/domain/value_objects/note_importance.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:frontend/modules/notes/application/latest_notes/latest_notes_state_service.dart';
import 'package:frontend/modules/notes/application/note/note_read_model.dart';
import 'package:frontend/modules/notes/application/note/note_read_service.dart';
import 'package:frontend/modules/notes/application/note/note_write_service.dart';
import 'package:mocktail/mocktail.dart';

import '../note/note_read_model_mother.dart';

class MockNoteReadService extends Mock implements NoteReadService {}

class MockNoteWriteService extends Mock implements NoteWriteService {}

void main() {
  late MockNoteReadService readService;
  late MockNoteWriteService writeService;

  setUp(() {
    readService = MockNoteReadService();
    writeService = MockNoteWriteService();
  });

  group('LatestNotesStateService', () {
    test('asks the read service for only the latest notes', () {
      when(
        () => readService.watchAll(limit: latestNotesCount),
      ).thenAnswer((_) => const Stream.empty());

      LatestNotesStateService(readService, writeService).close();

      verify(() => readService.watchAll(limit: latestNotesCount)).called(1);
    });

    test('starts in LatestNotesLoading', () {
      final controller = StreamController<List<NoteReadModel>>();
      addTearDown(controller.close);
      when(
        () => readService.watchAll(limit: latestNotesCount),
      ).thenAnswer((_) => controller.stream);

      expect(
        LatestNotesStateService(readService, writeService).state,
        isA<LatestNotesLoading>(),
      );
    });

    blocTest<LatestNotesStateService, LatestNotesState>(
      'never shows more than latestNotesCount notes',
      setUp: () => when(
        () => readService.watchAll(limit: latestNotesCount),
      ).thenAnswer((_) => Stream.value(NoteReadModelMother.list(12))),
      build: () => LatestNotesStateService(readService, writeService),
      expect: () => [
        isA<LatestNotesLoaded>().having(
          (s) => s.notes,
          'notes',
          hasLength(latestNotesCount),
        ),
      ],
    );

    blocTest<LatestNotesStateService, LatestNotesState>(
      'emits LatestNotesError when the stream errors',
      setUp: () => when(
        () => readService.watchAll(limit: latestNotesCount),
      ).thenAnswer((_) => Stream.error(Exception('permission-denied'))),
      build: () => LatestNotesStateService(readService, writeService),
      expect: () => [isA<LatestNotesError>()],
    );

    test('togglePinned flips the note\'s pin', () async {
      when(
        () => readService.watchAll(limit: latestNotesCount),
      ).thenAnswer((_) => const Stream.empty());
      when(
        () => writeService.update(
          id: any(named: 'id'),
          pinned: any(named: 'pinned'),
        ),
      ).thenAnswer((_) async {});
      final service = LatestNotesStateService(readService, writeService);
      addTearDown(service.close);

      await service.togglePinned(
        NoteReadModelMother.random(id: 'a', pinned: true),
      );

      verify(() => writeService.update(id: 'a', pinned: false)).called(1);
    });

    test('changeImportance writes the new importance', () async {
      when(
        () => readService.watchAll(limit: latestNotesCount),
      ).thenAnswer((_) => const Stream.empty());
      registerFallbackValue(NoteImportance.low);
      when(
        () => writeService.update(
          id: any(named: 'id'),
          importance: any(named: 'importance'),
        ),
      ).thenAnswer((_) async {});
      final service = LatestNotesStateService(readService, writeService);
      addTearDown(service.close);

      await service.changeImportance(
        NoteReadModelMother.random(id: 'a'),
        NoteImportance.high,
      );

      verify(
        () => writeService.update(id: 'a', importance: NoteImportance.high),
      ).called(1);
    });
  });
}
