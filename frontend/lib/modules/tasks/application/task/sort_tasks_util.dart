import 'package:frontend/modules/tasks/application/task/task_read_model.dart';

({List<TaskReadModel> pending, List<TaskReadModel> completed}) sortTasksUtil(
  List<TaskReadModel> tasks,
) {
  final pending = tasks.where((task) => !task.completed).toList()
    ..sort((a, b) {
      final byImportance = b.importance.index.compareTo(a.importance.index);
      if (byImportance != 0) return byImportance;
      return b.createdAt.compareTo(a.createdAt);
    });
  final completed = tasks.where((task) => task.completed).toList()
    ..sort((a, b) => b.updatedAt.compareTo(a.updatedAt));
  return (pending: pending, completed: completed);
}
