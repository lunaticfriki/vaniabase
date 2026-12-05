import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:frontend/modules/tasks/application/task/task_read_model.dart';
import 'package:frontend/modules/tasks/presentation/task_list/task_list_view.dart';

import '../../application/task/task_read_model_mother.dart';

void main() {
  Widget buildApp({
    List<TaskReadModel> pending = const [],
    List<TaskReadModel> completed = const [],
    void Function(TaskReadModel task)? onToggleCompleted,
    void Function(TaskReadModel task)? onTaskTap,
    VoidCallback? onNewTask,
    VoidCallback? onShowCompleted,
  }) {
    return MaterialApp(
      home: Scaffold(
        body: TaskListView(
          pending: pending,
          completed: completed,
          onTaskTap: onTaskTap ?? (_) {},
          onToggleCompleted: onToggleCompleted ?? (_) {},
          onImportanceChanged: (_, _) {},
          onNewTask: onNewTask ?? () {},
          onShowCompleted: onShowCompleted ?? () {},
        ),
      ),
    );
  }

  group('TaskListView', () {
    testWidgets('lists only tasks to do, linking to the completed ones', (
      tester,
    ) async {
      var shown = false;
      await tester.pumpWidget(
        buildApp(
          pending: [TaskReadModelMother.random(id: 'a', name: 'Buy milk')],
          completed: [
            TaskReadModelMother.random(
              id: 'b',
              name: 'Call mum',
              completed: true,
            ),
          ],
          onShowCompleted: () => shown = true,
        ),
      );

      expect(find.text('1 to do · 1 done'), findsOneWidget);
      expect(find.text('Buy milk'), findsOneWidget);
      expect(find.text('Call mum'), findsNothing);
      await tester.tap(find.byKey(const ValueKey('tasks-show-completed')));
      expect(shown, isTrue);
    });

    testWidgets('ticking a checkbox toggles that task', (tester) async {
      String? toggled;
      await tester.pumpWidget(
        buildApp(
          pending: [TaskReadModelMother.random(id: 'a')],
          onToggleCompleted: (task) => toggled = task.id,
        ),
      );

      await tester.tap(find.byKey(const ValueKey('task-completed-a')));

      expect(toggled, 'a');
    });

    testWidgets('tapping a task opens it', (tester) async {
      String? opened;
      await tester.pumpWidget(
        buildApp(
          pending: [TaskReadModelMother.random(id: 'a', name: 'Buy milk')],
          onTaskTap: (task) => opened = task.id,
        ),
      );

      await tester.tap(find.text('Buy milk'));

      expect(opened, 'a');
    });

    testWidgets('says so when there are no tasks', (tester) async {
      await tester.pumpWidget(buildApp());

      expect(find.text('No tasks yet.'), findsOneWidget);
      expect(
        find.byKey(const ValueKey('tasks-completed-header')),
        findsNothing,
      );
    });

    testWidgets('the floating button starts a new task', (tester) async {
      var started = false;
      await tester.pumpWidget(buildApp(onNewTask: () => started = true));

      await tester.tap(find.byKey(const ValueKey('new-task')));

      expect(started, isTrue);
    });
  });
}
