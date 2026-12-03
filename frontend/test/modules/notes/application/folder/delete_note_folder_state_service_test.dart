import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:frontend/modules/notes/application/folder/delete_note_folder_state_service.dart';
import 'package:frontend/modules/notes/application/folder/note_folder_write_service.dart';
import 'package:frontend/modules/notes/application/folder/note_move_target.dart';
import 'package:frontend/modules/notes/application/note/note_read_model.dart';
import 'package:frontend/modules/notes/application/note/note_read_service.dart';
import 'package:mocktail/mocktail.dart';

import '../note/note_read_model_mother.dart';

class MockNoteReadService extends Mock implements NoteReadService {}

class MockNoteFolderWriteService extends Mock
    implements NoteFolderWriteService {}

Future<void> _settle() => Future<void>.delayed(Duration.zero);

void main() {
  late MockNoteReadService readService;
  late MockNoteFolderWriteService writeService;
  late StreamController<List<NoteReadModel>> notesStream;
  final a = NoteReadModelMother.random(id: 'a', folderId: 'f1');
  final b = NoteReadModelMother.random(id: 'b', folderId: 'f1');
  final c = NoteReadModelMother.random(id: 'c', folderId: 'f1');

  setUp(() {
    readService = MockNoteReadService();
    writeService = MockNoteFolderWriteService();
    notesStream = StreamController<List<NoteReadModel>>();
    when(
      () => readService.watchAll(folderId: 'f1'),
    ).thenAnswer((_) => notesStream.stream);
    when(
      () => writeService.deleteFolder(
        id: any(named: 'id'),
        moves: any(named: 'moves'),
      ),
    ).thenAnswer((_) async {});
  });

  tearDown(() => notesStream.close());

  Future<DeleteNoteFolderStateService> loaded() async {
    final service = DeleteNoteFolderStateService(
      readService,
      writeService,
      'f1',
    );
    addTearDown(service.close);
    notesStream.add([a, b, c]);
    await _settle();
    return service;
  }

  DeleteNoteFolderReady ready(DeleteNoteFolderStateService service) =>
      service.state as DeleteNoteFolderReady;

  group('DeleteNoteFolderStateService', () {
    test('starts with every note set to be deleted', () async {
      final service = await loaded();

      expect(ready(service).notes, [a, b, c]);
      expect(ready(service).moves, isEmpty);
      expect(ready(service).deletedCount, 3);
    });

    test('moves the selected notes and clears the selection', () async {
      final service = await loaded();

      service
        ..toggleSelected('a')
        ..toggleSelected('b')
        ..moveSelectedToFolder('f2');

      expect(ready(service).moves, {
        'a': const ExistingFolderTarget('f2'),
        'b': const ExistingFolderTarget('f2'),
      });
      expect(ready(service).selectedIds, isEmpty);
      expect(ready(service).movedCount, 2);
      expect(ready(service).deletedCount, 1);
    });

    test('different notes can go to different folders', () async {
      final service = await loaded();

      service
        ..toggleSelected('a')
        ..moveSelectedToFolder('f2')
        ..toggleSelected('b');
      final error = service.moveSelectedToNewFolder('  Archive ');

      expect(error, isNull);
      expect(ready(service).moves, {
        'a': const ExistingFolderTarget('f2'),
        'b': const NewFolderTarget('Archive'),
      });
    });

    test('an invalid new folder name changes nothing', () async {
      final service = await loaded();
      service.toggleSelected('a');

      final error = service.moveSelectedToNewFolder('   ');

      expect(error, isNotNull);
      expect(ready(service).moves, isEmpty);
      expect(ready(service).selectedIds, {'a'});
    });

    test("don't move puts the selected notes back to be deleted", () async {
      final service = await loaded();
      service
        ..toggleSelectAll()
        ..moveSelectedToFolder('f2')
        ..toggleSelected('b')
        ..dontMoveSelected();

      expect(ready(service).moves.keys, unorderedEquals(['a', 'c']));
    });

    test('select all toggles between all and none', () async {
      final service = await loaded();

      service.toggleSelectAll();
      expect(ready(service).selectedIds, {'a', 'b', 'c'});

      service.toggleSelectAll();
      expect(ready(service).selectedIds, isEmpty);
    });

    test('forgets choices for notes that left the folder', () async {
      final service = await loaded();
      service
        ..toggleSelectAll()
        ..moveSelectedToFolder('f2');

      notesStream.add([a, c]);
      await _settle();

      expect(ready(service).moves.keys, unorderedEquals(['a', 'c']));
    });

    test('deletes the folder with the planned moves', () async {
      final service = await loaded();
      service
        ..toggleSelected('a')
        ..moveSelectedToFolder('f2');

      await service.delete();

      expect(service.state, isA<DeleteNoteFolderDeleted>());
      verify(
        () => writeService.deleteFolder(
          id: 'f1',
          moves: {'a': const ExistingFolderTarget('f2')},
        ),
      ).called(1);
    });

    test('keeps the plan and shows the error when deleting fails', () async {
      when(
        () => writeService.deleteFolder(
          id: any(named: 'id'),
          moves: any(named: 'moves'),
        ),
      ).thenThrow(Exception('offline'));
      final service = await loaded();
      service
        ..toggleSelected('a')
        ..moveSelectedToFolder('f2');

      await service.delete();

      expect(ready(service).isDeleting, isFalse);
      expect(ready(service).error, contains('offline'));
      expect(ready(service).moves, {'a': const ExistingFolderTarget('f2')});
    });

    test('a folder can never be moved into itself', () async {
      final service = await loaded();
      service
        ..toggleSelected('a')
        ..moveSelectedToFolder('f1');

      expect(ready(service).moves, isEmpty);
    });
  });
}
