import 'package:core/modules/tasks/domain/value_objects/task_id.dart';
import 'package:core/shared/errors/domain_error.dart';

class TaskNotFoundError extends DomainError {
  TaskNotFoundError(TaskId id) : super('task "${id.value}" not found');
}
