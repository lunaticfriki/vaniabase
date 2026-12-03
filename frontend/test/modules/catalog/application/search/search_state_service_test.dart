import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:frontend/modules/catalog/application/item/item_read_model.dart';
import 'package:frontend/modules/catalog/application/item/item_read_service.dart';
import 'package:frontend/modules/catalog/application/search/search_state_service.dart';
import 'package:frontend/modules/notes/application/note/note_read_model.dart';
import 'package:frontend/modules/notes/application/note/note_read_service.dart';
import 'package:mocktail/mocktail.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../notes/application/note/note_read_model_mother.dart';
import '../item/item_read_model_mother.dart';

class MockItemReadService extends Mock implements ItemReadService {}

class MockNoteReadService extends Mock implements NoteReadService {}

void main() {
  late MockItemReadService readService;
  late MockNoteReadService noteReadService;
  late List<ItemReadModel> items;
  late List<NoteReadModel> notes;

  setUp(() {
    readService = MockItemReadService();
    items = [
      ItemReadModelMother.random(id: 'item-1', title: 'Dune'),
      ItemReadModelMother.random(id: 'item-2', title: 'Foundation'),
    ];
    when(() => readService.watchAll()).thenAnswer((_) => Stream.value(items));
    noteReadService = MockNoteReadService();
    notes = [
      NoteReadModelMother.random(id: 'note-1', title: 'Paella', body: 'Rice'),
      NoteReadModelMother.random(
        id: 'note-2',
        title: 'Reading list',
        body: 'Dune, again',
      ),
    ];
    when(
      () => noteReadService.watchAll(),
    ).thenAnswer((_) => Stream.value(notes));
  });

  group('SearchStateService', () {
    blocTest<SearchStateService, SearchState>(
      'debounces and only searches once after typing stops',
      build: () => SearchStateService(readService, noteReadService),
      act: (service) {
        service.onQueryChanged('D');
        service.onQueryChanged('Du');
        service.onQueryChanged('Dune');
      },
      wait: searchDebounce + const Duration(milliseconds: 50),
      expect: () => [isA<SearchInProgress>(), isA<SearchLoaded>()],
      verify: (_) {
        verify(() => readService.watchAll()).called(1);
      },
    );

    blocTest<SearchStateService, SearchState>(
      'matches only items whose fields contain the query',
      build: () => SearchStateService(readService, noteReadService),
      act: (service) => service.onQueryChanged('dune'),
      wait: searchDebounce + const Duration(milliseconds: 50),
      expect: () => [isA<SearchInProgress>(), isA<SearchLoaded>()],
      verify: (service) {
        final state = service.state as SearchLoaded;
        expect(state.items.map((item) => item.id), ['item-1']);
      },
    );

    blocTest<SearchStateService, SearchState>(
      'matches notes by title or text, alongside items',
      build: () => SearchStateService(readService, noteReadService),
      act: (service) => service.onQueryChanged('dune'),
      wait: searchDebounce + const Duration(milliseconds: 50),
      verify: (service) {
        final state = service.state as SearchLoaded;
        expect(state.items.map((item) => item.id), ['item-1']);
        expect(state.notes.map((note) => note.id), ['note-2']);
      },
    );

    blocTest<SearchStateService, SearchState>(
      'matches a note by its text, ignoring its formatting',
      setUp: () => notes.add(
        NoteReadModelMother.random(
          id: 'note-3',
          title: 'Groceries',
          body: '- [ ] saf**fron**',
        ),
      ),
      build: () => SearchStateService(readService, noteReadService),
      act: (service) => service.onQueryChanged('saffron'),
      wait: searchDebounce + const Duration(milliseconds: 50),
      verify: (service) {
        final state = service.state as SearchLoaded;
        expect(state.notes.map((note) => note.id), ['note-3']);
      },
    );

    blocTest<SearchStateService, SearchState>(
      'a note matching only by title is found',
      build: () => SearchStateService(readService, noteReadService),
      act: (service) => service.onQueryChanged('paella'),
      wait: searchDebounce + const Duration(milliseconds: 50),
      verify: (service) {
        final state = service.state as SearchLoaded;
        expect(state.items, isEmpty);
        expect(state.notes.map((note) => note.id), ['note-1']);
      },
    );

    blocTest<SearchStateService, SearchState>(
      'clearing the query resets to idle without searching again',
      build: () => SearchStateService(readService, noteReadService),
      act: (service) async {
        service.onQueryChanged('dune');
        await Future<void>.delayed(
          searchDebounce + const Duration(milliseconds: 50),
        );
        service.onQueryChanged('');
      },
      skip: 2,
      expect: () => [isA<SearchIdle>()],
    );

    late StreamController<List<ItemReadModel>> controller;

    blocTest<SearchStateService, SearchState>(
      'a live update re-filters an already-displayed search without a new query',
      setUp: () {
        controller = StreamController<List<ItemReadModel>>();
        addTearDown(controller.close);
        when(() => readService.watchAll()).thenAnswer((_) => controller.stream);
      },
      build: () => SearchStateService(readService, noteReadService),
      act: (service) async {
        controller.add([
          ItemReadModelMother.random(id: 'item-1', title: 'Dune'),
        ]);
        service.onQueryChanged('dune');
        await Future<void>.delayed(
          searchDebounce + const Duration(milliseconds: 50),
        );
        controller.add([
          ItemReadModelMother.random(id: 'item-1', title: 'Dune'),
          ItemReadModelMother.random(id: 'item-2', title: 'Dune Messiah'),
        ]);
      },
      wait: const Duration(milliseconds: 50),
      expect: () => [
        isA<SearchInProgress>(),
        isA<SearchLoaded>().having((s) => s.items, 'items', hasLength(1)),
        isA<SearchInProgress>(),
        isA<SearchLoaded>().having((s) => s.items, 'items', hasLength(2)),
      ],
    );
  });
}
