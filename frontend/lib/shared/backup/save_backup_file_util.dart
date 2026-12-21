import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart';
import 'package:frontend/shared/backup/backup_file.dart';

Future<bool> saveBackupFile(BackupFile file) async {
  final savedPath = await FilePicker.platform.saveFile(
    dialogTitle: 'Download data',
    fileName: file.fileName,
    type: FileType.custom,
    allowedExtensions: const ['json'],
    bytes: file.bytes,
  );
  return savedPath != null || kIsWeb;
}
