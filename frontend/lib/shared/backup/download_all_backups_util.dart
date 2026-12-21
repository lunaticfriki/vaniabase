import 'package:flutter/material.dart';
import 'package:frontend/shared/backup/backup_file.dart';
import 'package:frontend/shared/backup/save_backup_file_util.dart';

Future<void> downloadAllBackupsWithFeedback(
  BuildContext context, {
  required List<Future<BackupFile> Function()> loads,
  Future<bool> Function(BackupFile file) save = saveBackupFile,
}) async {
  final messenger = ScaffoldMessenger.of(context);
  messenger.showSnackBar(
    const SnackBar(content: Text('Preparing download of all data…')),
  );
  final List<BackupFile> files;
  try {
    files = await Future.wait([for (final load in loads) load()]);
  } catch (_) {
    messenger.hideCurrentSnackBar();
    messenger.showSnackBar(
      const SnackBar(content: Text('Could not download all data.')),
    );
    return;
  }
  var savedFiles = 0;
  var savedRecords = 0;
  var failed = false;
  for (final file in files) {
    try {
      if (await save(file)) {
        savedFiles++;
        savedRecords += file.recordCount;
      }
    } catch (_) {
      failed = true;
    }
  }
  messenger.hideCurrentSnackBar();
  if (failed) {
    messenger.showSnackBar(
      SnackBar(
        content: Text(
          'Downloaded $savedFiles of ${files.length} files; '
          'some could not be saved.',
        ),
      ),
    );
    return;
  }
  if (savedFiles == 0) return;
  messenger.showSnackBar(
    SnackBar(
      content: Text(
        'Downloaded all data: $savedFiles file${savedFiles == 1 ? '' : 's'}, '
        '$savedRecords record${savedRecords == 1 ? '' : 's'}.',
      ),
    ),
  );
}
