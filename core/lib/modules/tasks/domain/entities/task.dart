import 'package:core/modules/identity/domain/value_objects/user_id.dart';
import 'package:core/modules/tasks/domain/value_objects/task_id.dart';
import 'package:core/modules/tasks/domain/value_objects/task_importance.dart';
import 'package:core/modules/tasks/domain/value_objects/task_name.dart';
import 'package:core/shared/value_objects/timestamp.dart';

class Task {
  Task._(
    this.id,
    this.ownerId,
    this.createdAt,
    this._name,
    this._importance,
    this._completed,
    this._updatedAt,
  );

  factory Task.create({
    required UserId ownerId,
    required TaskName name,
    TaskImportance importance = TaskImportance.low,
  }) {
    final now = Timestamp.now();
    return Task._(
        TaskId.generate(), ownerId, now, name, importance, false, now);
  }

  factory Task.fromPersistence({
    required TaskId id,
    required UserId ownerId,
    required TaskName name,
    required bool completed,
    TaskImportance importance = TaskImportance.low,
    required Timestamp createdAt,
    required Timestamp updatedAt,
  }) {
    return Task._(
      id,
      ownerId,
      createdAt,
      name,
      importance,
      completed,
      updatedAt,
    );
  }

  factory Task.empty() {
    final now = Timestamp.empty();
    return Task._(
      TaskId.empty(),
      UserId.empty(),
      now,
      TaskName.empty(),
      TaskImportance.low,
      false,
      now,
    );
  }

  final TaskId id;
  final UserId ownerId;
  final Timestamp createdAt;

  TaskName _name;
  TaskImportance _importance;
  bool _completed;
  Timestamp _updatedAt;

  TaskName get name => _name;
  TaskImportance get importance => _importance;
  bool get completed => _completed;
  Timestamp get updatedAt => _updatedAt;

  void rename(TaskName name) {
    if (name == _name) return;
    _name = name;
    _updatedAt = Timestamp.now();
  }

  void changeImportance(TaskImportance importance) {
    if (importance == _importance) return;
    _importance = importance;
    _updatedAt = Timestamp.now();
  }

  void complete() => _setCompleted(true);

  void reopen() => _setCompleted(false);

  void _setCompleted(bool value) {
    if (value == _completed) return;
    _completed = value;
    _updatedAt = Timestamp.now();
  }

  bool isOwnedBy(UserId userId) => ownerId == userId;

  @override
  bool operator ==(Object other) => other is Task && other.id == id;

  @override
  int get hashCode => id.hashCode;
}
