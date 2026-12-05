import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:frontend/modules/tasks/application/task/task_read_model.dart';
import 'package:frontend/modules/tasks/presentation/pending_tasks/pending_tasks_view.dart';

import '../../application/task/task_read_model_mother.dart';

void main() {
  Widget buildApp({
    List<TaskReadModel> tasks = const [],
    int? total,
    void Function(TaskReadModel task)? onComplete,
    VoidCallback? onSeeAll,
  }) {
    return MaterialApp(
      home: Scaffold(
        body: PendingTasksView(
          tasks: tasks,
          total: total ?? tasks.length,
          onTaskTap: (_) {},
          onComplete: onComplete ?? (_) {},
          onImportanceChanged: (_, _) {},
          onSeeAll: onSeeAll ?? () {},
        ),
      ),
    );
  }

  group('PendingTasksView', () {
    testWidgets('lists the tasks and says how many more there are', (
      tester,
    ) async {
      await tester.pumpWidget(
        buildApp(
          tasks: [TaskReadModelMother.random(id: 'a', name: 'Buy milk')],
          total: 4,
        ),
      );

      expect(find.text(pendingTasksTitle), findsOneWidget);
      expect(find.text('Buy milk'), findsOneWidget);
      expect(find.text('+3 more'), findsOneWidget);
    });

    testWidgets('ticking a task completes it', (tester) async {
      String? completed;
      await tester.pumpWidget(
        buildApp(
          tasks: [TaskReadModelMother.random(id: 'a')],
          onComplete: (task) => completed = task.id,
        ),
      );

      await tester.tap(find.byKey(const ValueKey('task-completed-a')));

      expect(completed, 'a');
    });

    testWidgets('says so when there is nothing to do', (tester) async {
      await tester.pumpWidget(buildApp());

      expect(find.text('Nothing to do.'), findsOneWidget);
      expect(find.textContaining('more'), findsNothing);
    });

    testWidgets('See all opens the task list', (tester) async {
      var opened = false;
      await tester.pumpWidget(buildApp(onSeeAll: () => opened = true));

      await tester.tap(find.text('See all'));

      expect(opened, isTrue);
    });
  });
}
