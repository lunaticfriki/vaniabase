import 'package:bloc_test/bloc_test.dart';
import 'package:core/modules/notes/domain/value_objects/note_importance.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:frontend/modules/notes/application/note/note_read_service.dart';
import 'package:frontend/modules/notes/application/note/note_write_service.dart';
import 'package:frontend/modules/notes/application/pinned_notes/pinned_notes_state_service.dart';
import 'package:mocktail/mocktail.dart';

import '../note/note_read_model_mother.dart';

class MockNoteReadService extends Mock implements NoteReadService {}

class MockNoteWriteService extends Mock implements NoteWriteService {}

void main() {
  late MockNoteReadService readService;
  late MockNoteWriteService writeService;
  final pinned = NoteReadModelMother.random(id: 'p', pinned: true);

  setUp(() {
    readService = MockNoteReadService();
    writeService = MockNoteWriteService();
    when(
      () => readService.watchAll(pinned: true),
    ).thenAnswer((_) => Stream.value([pinned]));
    when(
      () => writeService.update(
        id: any(named: 'id'),
        pinned: any(named: 'pinned'),
      ),
    ).thenAnswer((_) async {});
  });

  group('PinnedNotesStateService', () {
    blocTest<PinnedNotesStateService, PinnedNotesState>(
      'watches only pinned notes, across every folder',
      build: () => PinnedNotesStateService(readService, writeService),
      expect: () => [
        isA<PinnedNotesLoaded>().having((s) => s.notes, 'notes', [pinned]),
      ],
      verify: (_) => verify(() => readService.watchAll(pinned: true)).called(1),
    );

    blocTest<PinnedNotesStateService, PinnedNotesState>(
      'emits the error when the query fails',
      setUp: () {
        when(
          () => readService.watchAll(pinned: true),
        ).thenAnswer((_) => Stream.error(Exception('index building')));
      },
      build: () => PinnedNotesStateService(readService, writeService),
      expect: () => [isA<PinnedNotesError>()],
    );

    test('togglePinned unpins a pinned note', () async {
      final service = PinnedNotesStateService(readService, writeService);
      addTearDown(service.close);

      await service.togglePinned(pinned);

      verify(() => writeService.update(id: 'p', pinned: false)).called(1);
    });

    test('changeImportance writes the new importance', () async {
      registerFallbackValue(NoteImportance.low);
      when(
        () => writeService.update(
          id: any(named: 'id'),
          importance: any(named: 'importance'),
        ),
      ).thenAnswer((_) async {});
      final service = PinnedNotesStateService(readService, writeService);
      addTearDown(service.close);

      await service.changeImportance(pinned, NoteImportance.mid);

      verify(
        () => writeService.update(id: 'p', importance: NoteImportance.mid),
      ).called(1);
    });
  });
}
