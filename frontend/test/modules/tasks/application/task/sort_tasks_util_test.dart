import 'package:core/modules/tasks/domain/value_objects/task_importance.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:frontend/modules/tasks/application/task/sort_tasks_util.dart';

import 'task_read_model_mother.dart';

void main() {
  group('sortTasksUtil', () {
    test('splits pending from completed tasks', () {
      final sorted = sortTasksUtil([
        TaskReadModelMother.random(id: 'a'),
        TaskReadModelMother.random(id: 'b', completed: true),
      ]);

      expect(sorted.pending.map((t) => t.id), ['a']);
      expect(sorted.completed.map((t) => t.id), ['b']);
    });

    test('orders pending tasks by importance, then newest first', () {
      final sorted = sortTasksUtil([
        TaskReadModelMother.random(id: 'old-low', createdAt: DateTime(2026, 1)),
        TaskReadModelMother.random(id: 'new-low', createdAt: DateTime(2026, 2)),
        TaskReadModelMother.random(
          id: 'high',
          importance: TaskImportance.high,
          createdAt: DateTime(2025),
        ),
        TaskReadModelMother.random(id: 'mid', importance: TaskImportance.mid),
      ]);

      expect(sorted.pending.map((t) => t.id), [
        'high',
        'mid',
        'new-low',
        'old-low',
      ]);
    });

    test('orders completed tasks by most recently updated first', () {
      final sorted = sortTasksUtil([
        TaskReadModelMother.random(
          id: 'earlier',
          completed: true,
          updatedAt: DateTime(2026, 1),
        ),
        TaskReadModelMother.random(
          id: 'later',
          completed: true,
          importance: TaskImportance.low,
          updatedAt: DateTime(2026, 2),
        ),
      ]);

      expect(sorted.completed.map((t) => t.id), ['later', 'earlier']);
    });
  });
}
