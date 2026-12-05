import 'package:bloc_test/bloc_test.dart';
import 'package:core/modules/tasks/domain/value_objects/task_importance.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:frontend/modules/tasks/application/task/task_read_service.dart';
import 'package:frontend/modules/tasks/application/task/task_write_service.dart';
import 'package:frontend/modules/tasks/application/task_list/task_list_state_service.dart';
import 'package:mocktail/mocktail.dart';

import '../task/task_read_model_mother.dart';

class MockTaskReadService extends Mock implements TaskReadService {}

class MockTaskWriteService extends Mock implements TaskWriteService {}

void main() {
  late MockTaskReadService readService;
  late MockTaskWriteService writeService;
  final tasks = [
    TaskReadModelMother.random(id: 'a'),
    TaskReadModelMother.random(id: 'b', completed: true),
  ];

  setUpAll(() => registerFallbackValue(TaskImportance.low));

  setUp(() {
    readService = MockTaskReadService();
    writeService = MockTaskWriteService();
    when(() => readService.watchAll()).thenAnswer((_) => Stream.value(tasks));
    when(
      () => writeService.update(
        id: any(named: 'id'),
        completed: any(named: 'completed'),
        importance: any(named: 'importance'),
      ),
    ).thenAnswer((_) async {});
  });

  group('TaskListStateService', () {
    blocTest<TaskListStateService, TaskListState>(
      'splits the watched tasks into pending and completed',
      build: () => TaskListStateService(readService, writeService),
      expect: () => [
        isA<TaskListLoaded>()
            .having((s) => s.pending.map((t) => t.id), 'pending', ['a'])
            .having((s) => s.completed.map((t) => t.id), 'completed', ['b']),
      ],
    );

    blocTest<TaskListStateService, TaskListState>(
      'emits the error when the query fails',
      setUp: () {
        when(
          () => readService.watchAll(),
        ).thenAnswer((_) => Stream.error(Exception('permission-denied')));
      },
      build: () => TaskListStateService(readService, writeService),
      expect: () => [isA<TaskListError>()],
    );

    test('toggleCompleted flips the task\'s completed flag', () async {
      final service = TaskListStateService(readService, writeService);
      addTearDown(service.close);

      await service.toggleCompleted(tasks[1]);

      verify(() => writeService.update(id: 'b', completed: false)).called(1);
    });

    test('changeImportance writes the new importance', () async {
      final service = TaskListStateService(readService, writeService);
      addTearDown(service.close);

      await service.changeImportance(tasks[0], TaskImportance.high);

      verify(
        () => writeService.update(id: 'a', importance: TaskImportance.high),
      ).called(1);
    });

    test('delete removes the task for good', () async {
      when(
        () => writeService.delete(id: any(named: 'id')),
      ).thenAnswer((_) async {});
      final service = TaskListStateService(readService, writeService);
      addTearDown(service.close);

      await service.delete(tasks[1]);

      verify(() => writeService.delete(id: 'b')).called(1);
    });
  });
}
