import 'dart:convert';

import 'package:core/modules/tasks/domain/value_objects/task_importance.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:frontend/modules/tasks/application/backup/tasks_backup_read_service.dart';
import 'package:frontend/modules/tasks/application/backup/tasks_backup_util.dart';
import 'package:frontend/modules/tasks/application/task/task_read_model.dart';

TaskReadModel _task({String id = 't1', DateTime? createdAt}) => TaskReadModel(
  id: id,
  ownerId: 'owner',
  name: 'Water plants',
  completed: true,
  importance: TaskImportance.mid,
  createdAt: createdAt ?? DateTime.utc(2026, 1, 1),
  updatedAt: DateTime.utc(2026, 1, 2),
);

class _FakeReadService implements TasksBackupReadService {
  _FakeReadService(this.tasks);

  final List<TaskReadModel> tasks;

  @override
  Future<List<TaskReadModel>> fetchAllTasks() async => tasks;
}

Map<String, dynamic> _decode(List<int> bytes) =>
    jsonDecode(utf8.decode(bytes)) as Map<String, dynamic>;

void main() {
  final exportedAt = DateTime.utc(2026, 12, 21);

  test('serialises every task field', () {
    final file = buildTasksBackup([_task()], exportedAt: exportedAt);

    final json = _decode(file.bytes);
    expect(json['module'], 'tasks');
    expect(json['tasks'], [
      {
        'id': 't1',
        'name': 'Water plants',
        'completed': true,
        'importance': 'mid',
        'createdAt': '2026-01-01T00:00:00.000Z',
        'updatedAt': '2026-01-02T00:00:00.000Z',
      },
    ]);
    expect(file.fileName, 'vaniabase-tasks-2026-12-21.json');
  });

  test('loads every task from the read service, oldest first', () async {
    final file = await loadTasksBackup(
      _FakeReadService([
        _task(id: 'new', createdAt: DateTime.utc(2026, 5)),
        _task(id: 'old', createdAt: DateTime.utc(2025, 5)),
      ]),
      now: exportedAt,
    );

    final ids = (_decode(file.bytes)['tasks'] as List).map((t) => t['id']);
    expect(ids, ['old', 'new']);
    expect(file.recordCount, 2);
  });
}
