import 'package:flutter/material.dart';
import 'package:frontend/composition_root.dart';
import 'package:frontend/modules/kakebo/application/backup/kakebo_backup_read_service.dart';
import 'package:frontend/modules/kakebo/application/backup/kakebo_backup_util.dart';
import 'package:frontend/shared/backup/download_backup_util.dart';

Future<void> downloadKakeboBackup(BuildContext context) =>
    downloadBackupWithFeedback(
      context,
      label: 'kakebo',
      load: () => loadKakeboBackup(getIt<KakeboBackupReadService>()),
    );
