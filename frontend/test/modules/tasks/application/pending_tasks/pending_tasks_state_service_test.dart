import 'package:bloc_test/bloc_test.dart';
import 'package:core/modules/tasks/domain/value_objects/task_importance.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:frontend/modules/tasks/application/pending_tasks/pending_tasks_state_service.dart';
import 'package:frontend/modules/tasks/application/task/task_read_service.dart';
import 'package:frontend/modules/tasks/application/task/task_write_service.dart';
import 'package:mocktail/mocktail.dart';

import '../task/task_read_model_mother.dart';

class MockTaskReadService extends Mock implements TaskReadService {}

class MockTaskWriteService extends Mock implements TaskWriteService {}

void main() {
  late MockTaskReadService readService;
  late MockTaskWriteService writeService;

  setUp(() {
    readService = MockTaskReadService();
    writeService = MockTaskWriteService();
    when(
      () => writeService.update(
        id: any(named: 'id'),
        completed: any(named: 'completed'),
      ),
    ).thenAnswer((_) async {});
  });

  group('PendingTasksStateService', () {
    blocTest<PendingTasksStateService, PendingTasksState>(
      'keeps only tasks to do, most important first',
      setUp: () => when(() => readService.watchAll()).thenAnswer(
        (_) => Stream.value([
          TaskReadModelMother.random(id: 'low'),
          TaskReadModelMother.random(id: 'done', completed: true),
          TaskReadModelMother.random(
            id: 'high',
            importance: TaskImportance.high,
          ),
        ]),
      ),
      build: () => PendingTasksStateService(readService, writeService),
      expect: () => [
        isA<PendingTasksLoaded>()
            .having((s) => s.tasks.map((t) => t.id), 'tasks', ['high', 'low'])
            .having((s) => s.total, 'total', 2),
      ],
    );

    blocTest<PendingTasksStateService, PendingTasksState>(
      'shows at most $pendingTasksCount tasks but counts them all',
      setUp: () => when(() => readService.watchAll()).thenAnswer(
        (_) => Stream.value([
          for (var i = 0; i < pendingTasksCount + 3; i++)
            TaskReadModelMother.random(),
        ]),
      ),
      build: () => PendingTasksStateService(readService, writeService),
      expect: () => [
        isA<PendingTasksLoaded>()
            .having((s) => s.tasks.length, 'shown', pendingTasksCount)
            .having((s) => s.total, 'total', pendingTasksCount + 3),
      ],
    );

    test('complete marks the task completed', () async {
      when(
        () => readService.watchAll(),
      ).thenAnswer((_) => const Stream.empty());
      final service = PendingTasksStateService(readService, writeService);
      addTearDown(service.close);

      await service.complete(TaskReadModelMother.random(id: 'a'));

      verify(() => writeService.update(id: 'a', completed: true)).called(1);
    });
  });
}
