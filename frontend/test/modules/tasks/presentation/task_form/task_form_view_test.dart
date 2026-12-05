import 'package:core/modules/tasks/domain/value_objects/task_importance.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:frontend/modules/tasks/presentation/task_form/task_form_view.dart';

void main() {
  Widget buildApp({
    TaskFormInitialValues initial = const TaskFormInitialValues(),
    TaskFormSubmit? onSubmit,
    VoidCallback? onToggleCompleted,
    VoidCallback? onDelete,
  }) {
    return MaterialApp(
      home: Scaffold(
        body: TaskFormView(
          formTitle: 'New task',
          submitLabel: 'Create task',
          initial: initial,
          isSubmitting: false,
          errorMessage: null,
          onSubmit: onSubmit ?? ({required name, required importance}) {},
          onBack: () {},
          onToggleCompleted: onToggleCompleted,
          onDelete: onDelete,
        ),
      ),
    );
  }

  group('TaskFormView', () {
    testWidgets('submits the name and the chosen importance', (tester) async {
      ({String name, TaskImportance importance})? submitted;
      await tester.pumpWidget(
        buildApp(
          onSubmit: ({required name, required importance}) =>
              submitted = (name: name, importance: importance),
        ),
      );

      await tester.enterText(
        find.byKey(const ValueKey('task-form-name')),
        'Buy milk',
      );
      await tester.tap(find.byKey(const ValueKey('task-form-importance')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('task-importance-high')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('task-form-submit')));

      expect(submitted?.name, 'Buy milk');
      expect(submitted?.importance, TaskImportance.high);
    });

    testWidgets('refuses a blank name', (tester) async {
      var submitted = false;
      await tester.pumpWidget(
        buildApp(
          onSubmit: ({required name, required importance}) => submitted = true,
        ),
      );

      await tester.tap(find.byKey(const ValueKey('task-form-submit')));
      await tester.pump();

      expect(submitted, isFalse);
      expect(find.text('A task needs a name'), findsOneWidget);
    });

    testWidgets('a new task has no completed checkbox or delete button', (
      tester,
    ) async {
      await tester.pumpWidget(buildApp());

      expect(find.byKey(const ValueKey('task-form-completed')), findsNothing);
      expect(find.byKey(const ValueKey('task-form-delete')), findsNothing);
    });

    testWidgets('an existing task can be ticked off and deleted', (
      tester,
    ) async {
      var toggled = false;
      var deleted = false;
      await tester.pumpWidget(
        buildApp(
          initial: const TaskFormInitialValues(name: 'Buy milk'),
          onToggleCompleted: () => toggled = true,
          onDelete: () => deleted = true,
        ),
      );

      await tester.tap(find.byKey(const ValueKey('task-form-completed')));
      await tester.tap(find.byKey(const ValueKey('task-form-delete')));

      expect(toggled, isTrue);
      expect(deleted, isTrue);
    });
  });
}
