import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:frontend/modules/notes/application/note/note_detail_state_service.dart';
import 'package:frontend/modules/notes/application/note/note_read_service.dart';
import 'package:mocktail/mocktail.dart';

import 'note_read_model_mother.dart';

class MockNoteReadService extends Mock implements NoteReadService {}

void main() {
  late MockNoteReadService readService;

  setUp(() => readService = MockNoteReadService());

  group('NoteDetailStateService', () {
    blocTest<NoteDetailStateService, NoteDetailState>(
      'loads the note by id',
      setUp: () => when(
        () => readService.getById(id: 'n1'),
      ).thenAnswer((_) async => NoteReadModelMother.random(id: 'n1')),
      build: () => NoteDetailStateService(readService, 'n1'),
      expect: () => [
        isA<NoteDetailLoaded>().having((s) => s.note.id, 'id', 'n1'),
      ],
    );

    blocTest<NoteDetailStateService, NoteDetailState>(
      'emits NoteDetailError when loading fails',
      setUp: () => when(
        () => readService.getById(id: 'missing'),
      ).thenAnswer((_) async => throw StateError('note "missing" not found')),
      build: () => NoteDetailStateService(readService, 'missing'),
      expect: () => [isA<NoteDetailError>()],
    );
  });
}
