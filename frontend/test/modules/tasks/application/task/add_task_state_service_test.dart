import 'package:bloc_test/bloc_test.dart';
import 'package:core/modules/tasks/domain/value_objects/task_importance.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:frontend/modules/tasks/application/task/add_task_state_service.dart';
import 'package:frontend/modules/tasks/application/task/task_write_service.dart';
import 'package:mocktail/mocktail.dart';

class MockTaskWriteService extends Mock implements TaskWriteService {}

void main() {
  late MockTaskWriteService writeService;

  setUpAll(() => registerFallbackValue(TaskImportance.low));

  setUp(() {
    writeService = MockTaskWriteService();
    when(
      () => writeService.create(
        name: any(named: 'name'),
        importance: any(named: 'importance'),
      ),
    ).thenAnswer((_) async => 't1');
  });

  group('AddTaskStateService', () {
    blocTest<AddTaskStateService, AddTaskState>(
      'creates the task with a trimmed name',
      build: () => AddTaskStateService(writeService),
      act: (service) =>
          service.submit(name: '  Buy milk  ', importance: TaskImportance.mid),
      expect: () => [
        isA<AddTaskInProgress>(),
        isA<AddTaskSuccess>().having((s) => s.taskId, 'taskId', 't1'),
      ],
      verify: (_) => verify(
        () => writeService.create(
          name: 'Buy milk',
          importance: TaskImportance.mid,
        ),
      ).called(1),
    );

    blocTest<AddTaskStateService, AddTaskState>(
      'fails without writing when the name is blank',
      build: () => AddTaskStateService(writeService),
      act: (service) => service.submit(name: '   '),
      expect: () => [isA<AddTaskInProgress>(), isA<AddTaskFailure>()],
      verify: (_) => verifyNever(
        () => writeService.create(
          name: any(named: 'name'),
          importance: any(named: 'importance'),
        ),
      ),
    );
  });
}
