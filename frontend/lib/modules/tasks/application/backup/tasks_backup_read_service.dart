import 'package:frontend/modules/tasks/application/task/task_read_model.dart';

abstract class TasksBackupReadService {
  Future<List<TaskReadModel>> fetchAllTasks();
}
