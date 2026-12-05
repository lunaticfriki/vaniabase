import 'package:core/modules/tasks/domain/value_objects/task_importance.dart';
import 'package:core/shared/generate_uuid_util.dart';
import 'package:frontend/modules/tasks/application/task/task_read_model.dart';

class TaskReadModelMother {
  static TaskReadModel random({
    String? id,
    String name = 'Buy milk',
    bool completed = false,
    TaskImportance importance = TaskImportance.low,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    final now = DateTime.now();
    return TaskReadModel(
      id: id ?? generateUuidV4Util(),
      ownerId: generateUuidV4Util(),
      name: name,
      completed: completed,
      importance: importance,
      createdAt: createdAt ?? now,
      updatedAt: updatedAt ?? now,
    );
  }
}
