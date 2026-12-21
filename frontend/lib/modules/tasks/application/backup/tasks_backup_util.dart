import 'package:frontend/modules/tasks/application/backup/tasks_backup_read_service.dart';
import 'package:frontend/modules/tasks/application/task/task_read_model.dart';
import 'package:frontend/shared/backup/backup_file.dart';
import 'package:frontend/shared/backup/backup_file_util.dart';

Map<String, Object?> taskBackupEntry(TaskReadModel task) => {
  'id': task.id,
  'name': task.name,
  'completed': task.completed,
  'importance': task.importance.name,
  'createdAt': backupTimestamp(task.createdAt),
  'updatedAt': backupTimestamp(task.updatedAt),
};

BackupFile buildTasksBackup(
  List<TaskReadModel> tasks, {
  required DateTime exportedAt,
}) {
  final sorted = [...tasks]..sort((a, b) => a.createdAt.compareTo(b.createdAt));
  return buildBackupFile(
    module: 'tasks',
    fileSlug: 'tasks',
    collections: {'tasks': sorted.map(taskBackupEntry).toList()},
    exportedAt: exportedAt,
  );
}

Future<BackupFile> loadTasksBackup(
  TasksBackupReadService readService, {
  DateTime? now,
}) async {
  final tasks = await readService.fetchAllTasks();
  return buildTasksBackup(tasks, exportedAt: now ?? DateTime.now());
}
