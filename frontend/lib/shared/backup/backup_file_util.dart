import 'dart:convert';
import 'dart:typed_data';

import 'package:frontend/shared/backup/backup_file.dart';

const backupFormatVersion = 1;

const _backupJson = JsonEncoder.withIndent('  ');

String backupTimestamp(DateTime value) => value.toUtc().toIso8601String();

String buildBackupFileName(String slug, DateTime now) {
  final stamp =
      '${now.year.toString().padLeft(4, '0')}-'
      '${now.month.toString().padLeft(2, '0')}-'
      '${now.day.toString().padLeft(2, '0')}';
  return 'vaniabase-$slug-$stamp.json';
}

BackupFile buildBackupFile({
  required String module,
  required String fileSlug,
  required Map<String, List<Map<String, Object?>>> collections,
  required DateTime exportedAt,
}) {
  final envelope = <String, Object?>{
    'app': 'vaniabase',
    'module': module,
    'version': backupFormatVersion,
    'exportedAt': backupTimestamp(exportedAt),
    'counts': {
      for (final entry in collections.entries) entry.key: entry.value.length,
    },
    ...collections,
  };
  return BackupFile(
    fileName: buildBackupFileName(fileSlug, exportedAt),
    bytes: Uint8List.fromList(utf8.encode(_backupJson.convert(envelope))),
    recordCount: collections.values.fold(0, (sum, list) => sum + list.length),
  );
}
