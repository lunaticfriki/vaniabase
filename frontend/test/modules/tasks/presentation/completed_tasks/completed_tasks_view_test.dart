import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:frontend/modules/tasks/application/task/task_read_model.dart';
import 'package:frontend/modules/tasks/presentation/completed_tasks/completed_tasks_view.dart';

import '../../application/task/task_read_model_mother.dart';

void main() {
  Widget buildApp({
    List<TaskReadModel> tasks = const [],
    void Function(TaskReadModel task)? onReopen,
    void Function(TaskReadModel task)? onDelete,
  }) {
    return MaterialApp(
      home: Scaffold(
        body: CompletedTasksView(
          tasks: tasks,
          onTaskTap: (_) {},
          onReopen: onReopen ?? (_) {},
          onDelete: onDelete ?? (_) {},
        ),
      ),
    );
  }

  group('CompletedTasksView', () {
    testWidgets('lists the completed tasks with a count', (tester) async {
      await tester.pumpWidget(
        buildApp(
          tasks: [
            TaskReadModelMother.random(name: 'Call mum', completed: true),
            TaskReadModelMother.random(name: 'Pay rent', completed: true),
          ],
        ),
      );

      expect(find.text(completedTasksTitle), findsOneWidget);
      expect(find.text('2 tasks done'), findsOneWidget);
      expect(find.text('Call mum'), findsOneWidget);
      expect(find.text('Pay rent'), findsOneWidget);
    });

    testWidgets('a task can be marked as not done', (tester) async {
      String? reopened;
      await tester.pumpWidget(
        buildApp(
          tasks: [TaskReadModelMother.random(id: 'a', completed: true)],
          onReopen: (task) => reopened = task.id,
        ),
      );

      await tester.tap(find.byKey(const ValueKey('task-reopen-a')));

      expect(reopened, 'a');
    });

    testWidgets('a task can be deleted forever', (tester) async {
      String? deleted;
      await tester.pumpWidget(
        buildApp(
          tasks: [TaskReadModelMother.random(id: 'a', completed: true)],
          onDelete: (task) => deleted = task.id,
        ),
      );

      await tester.tap(find.byKey(const ValueKey('task-delete-a')));

      expect(deleted, 'a');
    });

    testWidgets('says so when nothing is completed', (tester) async {
      await tester.pumpWidget(buildApp());

      expect(find.text('No completed tasks.'), findsOneWidget);
    });
  });
}
