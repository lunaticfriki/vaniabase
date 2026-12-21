import 'package:flutter/material.dart';
import 'package:frontend/shared/backup/backup_file.dart';
import 'package:frontend/shared/backup/save_backup_file_util.dart';

Future<void> downloadBackupWithFeedback(
  BuildContext context, {
  required String label,
  required Future<BackupFile> Function() load,
  Future<bool> Function(BackupFile file) save = saveBackupFile,
}) async {
  final messenger = ScaffoldMessenger.of(context);
  messenger.showSnackBar(SnackBar(content: Text('Preparing $label download…')));
  try {
    final file = await load();
    final saved = await save(file);
    messenger.hideCurrentSnackBar();
    if (!saved) return;
    final count = file.recordCount;
    messenger.showSnackBar(
      SnackBar(
        content: Text(
          'Downloaded $label: $count record${count == 1 ? '' : 's'}.',
        ),
      ),
    );
  } catch (_) {
    messenger.hideCurrentSnackBar();
    messenger.showSnackBar(
      SnackBar(content: Text('Could not download $label data.')),
    );
  }
}
