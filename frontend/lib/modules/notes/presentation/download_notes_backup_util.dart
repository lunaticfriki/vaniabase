import 'package:flutter/material.dart';
import 'package:frontend/composition_root.dart';
import 'package:frontend/modules/notes/application/backup/notes_backup_read_service.dart';
import 'package:frontend/modules/notes/application/backup/notes_backup_util.dart';
import 'package:frontend/shared/backup/download_backup_util.dart';

Future<void> downloadNotesBackup(BuildContext context) =>
    downloadBackupWithFeedback(
      context,
      label: 'notes',
      load: () => loadNotesBackup(getIt<NotesBackupReadService>()),
    );
