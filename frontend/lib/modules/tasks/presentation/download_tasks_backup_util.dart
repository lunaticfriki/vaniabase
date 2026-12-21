import 'package:flutter/material.dart';
import 'package:frontend/composition_root.dart';
import 'package:frontend/modules/tasks/application/backup/tasks_backup_read_service.dart';
import 'package:frontend/modules/tasks/application/backup/tasks_backup_util.dart';
import 'package:frontend/shared/backup/download_backup_util.dart';

Future<void> downloadTasksBackup(BuildContext context) =>
    downloadBackupWithFeedback(
      context,
      label: 'tasks',
      load: () => loadTasksBackup(getIt<TasksBackupReadService>()),
    );
