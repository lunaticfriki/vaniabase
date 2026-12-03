import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:frontend/modules/notes/application/latest_notes/latest_notes_state_service.dart';
import 'package:frontend/modules/notes/application/note/note_read_model.dart';
import 'package:frontend/modules/notes/application/note/note_read_service.dart';
import 'package:mocktail/mocktail.dart';

import '../note/note_read_model_mother.dart';

class MockNoteReadService extends Mock implements NoteReadService {}

void main() {
  late MockNoteReadService readService;

  setUp(() => readService = MockNoteReadService());

  group('LatestNotesStateService', () {
    test('asks the read service for only the latest notes', () {
      when(
        () => readService.watchAll(limit: latestNotesCount),
      ).thenAnswer((_) => const Stream.empty());

      LatestNotesStateService(readService).close();

      verify(() => readService.watchAll(limit: latestNotesCount)).called(1);
    });

    test('starts in LatestNotesLoading', () {
      final controller = StreamController<List<NoteReadModel>>();
      addTearDown(controller.close);
      when(
        () => readService.watchAll(limit: latestNotesCount),
      ).thenAnswer((_) => controller.stream);

      expect(
        LatestNotesStateService(readService).state,
        isA<LatestNotesLoading>(),
      );
    });

    blocTest<LatestNotesStateService, LatestNotesState>(
      'never shows more than latestNotesCount notes',
      setUp: () => when(
        () => readService.watchAll(limit: latestNotesCount),
      ).thenAnswer((_) => Stream.value(NoteReadModelMother.list(8))),
      build: () => LatestNotesStateService(readService),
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
      build: () => LatestNotesStateService(readService),
      expect: () => [isA<LatestNotesError>()],
    );
  });
}
