import 'package:core/modules/tasks/domain/value_objects/task_importance.dart';
import 'package:frontend/modules/tasks/application/task/task_read_model.dart';
import 'package:frontend/modules/tasks/infrastructure/acl/firestore_date_util.dart';

class TaskMapper {
  static TaskReadModel toReadModel(String id, Map<String, dynamic> data) {
    return TaskReadModel(
      id: id,
      ownerId: data['owner_id'] as String? ?? '',
      name: data['name'] as String? ?? '',
      completed: data['completed'] as bool? ?? false,
      importance: _importanceOf(data['importance']),
      createdAt: firestoreDateUtil(data['created_at']),
      updatedAt: firestoreDateUtil(data['updated_at']),
    );
  }

  static TaskImportance _importanceOf(Object? value) {
    if (value is! String) return TaskImportance.low;
    try {
      return TaskImportance.parse(value);
    } on InvalidTaskImportanceError {
      return TaskImportance.low;
    }
  }
}
