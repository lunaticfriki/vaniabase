import 'package:flutter/material.dart';
import 'package:frontend/composition_root.dart';
import 'package:frontend/modules/catalog/application/backup/catalog_backup_read_service.dart';
import 'package:frontend/modules/catalog/application/backup/catalog_backup_util.dart';
import 'package:frontend/shared/backup/download_backup_util.dart';

Future<void> downloadCatalogBackup(BuildContext context) =>
    downloadBackupWithFeedback(
      context,
      label: 'database',
      load: () => loadCatalogBackup(getIt<CatalogBackupReadService>()),
    );
