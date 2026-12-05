import 'package:core/modules/identity/domain/value_objects/user_id.dart';
import 'package:core/modules/tasks/domain/entities/task.dart';
import 'package:core/modules/tasks/domain/value_objects/task_id.dart';

abstract class TaskRepository {
  Future<Task?> findById(TaskId id);

  Future<List<Task>> listByOwner(UserId ownerId, {bool? completed});

  Future<void> save(Task task);

  Future<void> delete(TaskId id);
}
