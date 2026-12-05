import 'package:bloc_test/bloc_test.dart';
import 'package:core/modules/tasks/domain/value_objects/task_importance.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:frontend/modules/tasks/application/task/edit_task_state_service.dart';
import 'package:frontend/modules/tasks/application/task/task_read_service.dart';
import 'package:frontend/modules/tasks/application/task/task_write_service.dart';
import 'package:mocktail/mocktail.dart';

import 'task_read_model_mother.dart';

class MockTaskReadService extends Mock implements TaskReadService {}

class MockTaskWriteService extends Mock implements TaskWriteService {}

void main() {
  late MockTaskReadService readService;
  late MockTaskWriteService writeService;
  final task = TaskReadModelMother.random(id: 't1');

  setUpAll(() => registerFallbackValue(TaskImportance.low));

  setUp(() {
    readService = MockTaskReadService();
    writeService = MockTaskWriteService();
    when(() => readService.getById(id: 't1')).thenAnswer((_) async => task);
    when(
      () => writeService.update(
        id: any(named: 'id'),
        name: any(named: 'name'),
        completed: any(named: 'completed'),
        importance: any(named: 'importance'),
      ),
    ).thenAnswer((_) async {});
    when(
      () => writeService.delete(id: any(named: 'id')),
    ).thenAnswer((_) async {});
  });

  EditTaskStateService build() =>
      EditTaskStateService(readService, writeService, 't1');

  group('EditTaskStateService', () {
    blocTest<EditTaskStateService, EditTaskState>(
      'loads the task',
      build: build,
      expect: () => [isA<EditTaskReady>().having((s) => s.task.id, 'id', 't1')],
    );

    blocTest<EditTaskStateService, EditTaskState>(
      'reports a task that cannot be loaded',
      setUp: () => when(
        () => readService.getById(id: 't1'),
      ).thenAnswer((_) async => throw StateError('task "t1" not found')),
      build: build,
      expect: () => [isA<EditTaskLoadFailure>()],
    );

    blocTest<EditTaskStateService, EditTaskState>(
      'save writes the trimmed name and announces it',
      build: build,
      act: (service) async {
        await Future<void>.delayed(Duration.zero);
        await service.save(name: '  Buy oat milk ');
      },
      skip: 1,
      expect: () => [
        isA<EditTaskReady>().having((s) => s.isSubmitting, 'submitting', true),
        isA<EditTaskReady>()
            .having((s) => s.task.name, 'name', 'Buy oat milk')
            .having((s) => s.justSaved, 'justSaved', true),
      ],
      verify: (_) => verify(
        () => writeService.update(id: 't1', name: 'Buy oat milk'),
      ).called(1),
    );

    blocTest<EditTaskStateService, EditTaskState>(
      'save rejects a blank name without writing',
      build: build,
      act: (service) async {
        await Future<void>.delayed(Duration.zero);
        await service.save(name: '  ');
      },
      skip: 1,
      expect: () => [
        isA<EditTaskReady>().having((s) => s.submitError, 'error', isNotNull),
      ],
      verify: (_) => verifyNever(
        () => writeService.update(
          id: any(named: 'id'),
          name: any(named: 'name'),
        ),
      ),
    );

    blocTest<EditTaskStateService, EditTaskState>(
      'toggleCompleted marks the task done',
      build: build,
      act: (service) async {
        await Future<void>.delayed(Duration.zero);
        await service.toggleCompleted();
      },
      skip: 2,
      expect: () => [
        isA<EditTaskReady>().having((s) => s.task.completed, 'completed', true),
      ],
      verify: (_) => verify(
        () => writeService.update(id: 't1', completed: true),
      ).called(1),
    );

    blocTest<EditTaskStateService, EditTaskState>(
      'changeImportance writes the new importance',
      build: build,
      act: (service) async {
        await Future<void>.delayed(Duration.zero);
        await service.changeImportance(TaskImportance.high);
      },
      skip: 2,
      expect: () => [
        isA<EditTaskReady>().having(
          (s) => s.task.importance,
          'importance',
          TaskImportance.high,
        ),
      ],
    );

    blocTest<EditTaskStateService, EditTaskState>(
      'delete removes the task',
      build: build,
      act: (service) async {
        await Future<void>.delayed(Duration.zero);
        await service.delete();
      },
      skip: 2,
      expect: () => [isA<EditTaskDeleted>()],
      verify: (_) => verify(() => writeService.delete(id: 't1')).called(1),
    );
  });
}
