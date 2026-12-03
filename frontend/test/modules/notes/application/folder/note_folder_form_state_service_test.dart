import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:frontend/modules/notes/application/folder/note_folder_form_state_service.dart';
import 'package:frontend/modules/notes/application/folder/note_folder_write_service.dart';
import 'package:mocktail/mocktail.dart';

class MockNoteFolderWriteService extends Mock
    implements NoteFolderWriteService {}

void main() {
  late MockNoteFolderWriteService writeService;

  setUp(() {
    writeService = MockNoteFolderWriteService();
    when(
      () => writeService.createFolder(name: any(named: 'name')),
    ).thenAnswer((_) async => 'f-new');
    when(
      () => writeService.renameFolder(
        id: any(named: 'id'),
        name: any(named: 'name'),
      ),
    ).thenAnswer((_) async {});
  });

  group('NoteFolderFormStateService', () {
    blocTest<NoteFolderFormStateService, NoteFolderFormState>(
      'creates a folder with the trimmed name',
      build: () => NoteFolderFormStateService(writeService),
      act: (service) => service.submit('  Recipes '),
      expect: () => [
        isA<NoteFolderFormInProgress>(),
        isA<NoteFolderFormSuccess>().having(
          (s) => s.folderId,
          'folderId',
          'f-new',
        ),
      ],
      verify: (_) =>
          verify(() => writeService.createFolder(name: 'Recipes')).called(1),
    );

    blocTest<NoteFolderFormStateService, NoteFolderFormState>(
      'renames the given folder',
      build: () => NoteFolderFormStateService(writeService, folderId: 'f1'),
      act: (service) => service.submit('Cooking'),
      expect: () => [
        isA<NoteFolderFormInProgress>(),
        isA<NoteFolderFormSuccess>().having(
          (s) => s.folderId,
          'folderId',
          'f1',
        ),
      ],
      verify: (_) {
        verify(
          () => writeService.renameFolder(id: 'f1', name: 'Cooking'),
        ).called(1);
        verifyNever(() => writeService.createFolder(name: any(named: 'name')));
      },
    );

    blocTest<NoteFolderFormStateService, NoteFolderFormState>(
      'fails without writing when the name is blank',
      build: () => NoteFolderFormStateService(writeService),
      act: (service) => service.submit('   '),
      expect: () => [
        isA<NoteFolderFormInProgress>(),
        isA<NoteFolderFormFailure>(),
      ],
      verify: (_) => verifyNever(
        () => writeService.createFolder(name: any(named: 'name')),
      ),
    );

    blocTest<NoteFolderFormStateService, NoteFolderFormState>(
      'emits the error when the write fails',
      setUp: () {
        when(
          () => writeService.createFolder(name: any(named: 'name')),
        ).thenThrow(Exception('offline'));
      },
      build: () => NoteFolderFormStateService(writeService),
      act: (service) => service.submit('Recipes'),
      expect: () => [
        isA<NoteFolderFormInProgress>(),
        isA<NoteFolderFormFailure>().having(
          (s) => s.message,
          'message',
          contains('offline'),
        ),
      ],
    );
  });
}
