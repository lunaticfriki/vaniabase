import 'package:core/modules/identity/domain/value_objects/user_id.dart';
import 'package:core/modules/tasks/domain/entities/task.dart';
import 'package:core/modules/tasks/domain/value_objects/task_id.dart';
import 'package:core/modules/tasks/domain/value_objects/task_importance.dart';
import 'package:core/modules/tasks/domain/value_objects/task_name.dart';
import 'package:core/shared/value_objects/timestamp.dart';
import 'package:test/test.dart';

import '../../../identity/domain/entities/user_mother.dart';
import 'task_mother.dart';

Task _persistedTask({
  bool completed = false,
  TaskImportance importance = TaskImportance.low,
}) {
  final at = Timestamp.at(DateTime(2026, 1, 1));
  return Task.fromPersistence(
    id: TaskId.generate(),
    ownerId: UserMother.random().id,
    name: TaskName.create('Buy milk'),
    completed: completed,
    importance: importance,
    createdAt: at,
    updatedAt: at,
  );
}

void main() {
  group('Task', () {
    test('create builds a pending task with low importance by default', () {
      final ownerId = UserMother.random().id;

      final task = Task.create(
        ownerId: ownerId,
        name: TaskName.create('Buy milk'),
      );

      expect(task.ownerId, ownerId);
      expect(task.name, TaskName.create('Buy milk'));
      expect(task.completed, isFalse);
      expect(task.importance, TaskImportance.low);
      expect(task.createdAt, task.updatedAt);
    });

    test('create keeps the given importance', () {
      final task = TaskMother.buyMilk(importance: TaskImportance.high);

      expect(task.importance, TaskImportance.high);
    });

    test('empty returns the neutral instance', () {
      final task = TaskMother.empty();

      expect(task.id, TaskId.empty());
      expect(task.ownerId, UserId.empty());
      expect(task.name, TaskName.empty());
      expect(task.completed, isFalse);
    });

    test('rename changes the name and bumps updatedAt', () {
      final task = _persistedTask();

      task.rename(TaskName.create('Buy oat milk'));

      expect(task.name, TaskName.create('Buy oat milk'));
      expect(task.updatedAt.isAfter(task.createdAt), isTrue);
    });

    test('renaming to the same name does not bump updatedAt', () {
      final task = _persistedTask();

      task.rename(TaskName.create('Buy milk'));

      expect(task.updatedAt, task.createdAt);
    });

    test('complete and reopen toggle the flag and bump updatedAt', () {
      final task = _persistedTask();

      task.complete();
      expect(task.completed, isTrue);
      expect(task.updatedAt.isAfter(task.createdAt), isTrue);

      task.reopen();
      expect(task.completed, isFalse);
    });

    test('completing an already completed task does not bump updatedAt', () {
      final task = _persistedTask(completed: true);

      task.complete();

      expect(task.updatedAt, task.createdAt);
    });

    test('changeImportance changes the importance and bumps updatedAt', () {
      final task = _persistedTask();

      task.changeImportance(TaskImportance.mid);

      expect(task.importance, TaskImportance.mid);
      expect(task.updatedAt.isAfter(task.createdAt), isTrue);
    });

    test('changing to the same importance does not bump updatedAt', () {
      final task = _persistedTask(importance: TaskImportance.high);

      task.changeImportance(TaskImportance.high);

      expect(task.updatedAt, task.createdAt);
    });

    test('a completed task can still be renamed and reprioritised', () {
      final task = _persistedTask(completed: true);

      task.rename(TaskName.create('Buy oat milk'));
      task.changeImportance(TaskImportance.high);

      expect(task.name, TaskName.create('Buy oat milk'));
      expect(task.importance, TaskImportance.high);
    });

    test('isOwnedBy is true only for its owner', () {
      final task = TaskMother.random();

      expect(task.isOwnedBy(task.ownerId), isTrue);
      expect(task.isOwnedBy(UserMother.random().id), isFalse);
    });

    test('equality is by id', () {
      final task = _persistedTask();

      expect(task, equals(task));
      expect(task, isNot(equals(_persistedTask())));
    });
  });
}
