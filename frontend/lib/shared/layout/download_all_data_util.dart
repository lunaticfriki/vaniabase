import 'package:flutter/material.dart';
import 'package:frontend/composition_root.dart';
import 'package:frontend/modules/catalog/application/backup/catalog_backup_read_service.dart';
import 'package:frontend/modules/catalog/application/backup/catalog_backup_util.dart';
import 'package:frontend/modules/kakebo/application/backup/kakebo_backup_read_service.dart';
import 'package:frontend/modules/kakebo/application/backup/kakebo_backup_util.dart';
import 'package:frontend/modules/notes/application/backup/notes_backup_read_service.dart';
import 'package:frontend/modules/notes/application/backup/notes_backup_util.dart';
import 'package:frontend/modules/tasks/application/backup/tasks_backup_read_service.dart';
import 'package:frontend/modules/tasks/application/backup/tasks_backup_util.dart';
import 'package:frontend/shared/backup/download_all_backups_util.dart';

Future<void> downloadAllData(BuildContext context) =>
    downloadAllBackupsWithFeedback(
      context,
      loads: [
        () => loadCatalogBackup(getIt<CatalogBackupReadService>()),
        () => loadNotesBackup(getIt<NotesBackupReadService>()),
        () => loadTasksBackup(getIt<TasksBackupReadService>()),
        () => loadKakeboBackup(getIt<KakeboBackupReadService>()),
      ],
    );
