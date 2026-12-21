import 'dart:typed_data';

class BackupFile {
  const BackupFile({
    required this.fileName,
    required this.bytes,
    required this.recordCount,
  });

  final String fileName;
  final Uint8List bytes;
  final int recordCount;
}
