import 'package:frontend/modules/catalog/application/backup/catalog_backup_read_service.dart';
import 'package:frontend/modules/catalog/application/item/item_read_model.dart';
import 'package:frontend/shared/backup/backup_file.dart';
import 'package:frontend/shared/backup/backup_file_util.dart';

Map<String, Object?> catalogItemBackupEntry(ItemReadModel item) => {
  'id': item.id,
  'title': item.title,
  'creator': item.creator,
  'publisher': item.publisher,
  'category': item.category,
  'format': item.format,
  'tags': item.tags,
  'topic': item.topic,
  'year': item.year > 0 ? item.year : null,
  'description': item.description,
  'language': item.language,
  'imageUrl': item.imageUrl,
  'completed': item.completed,
  'reference': item.reference,
  'createdAt': backupTimestamp(item.createdAt),
  'updatedAt': backupTimestamp(item.updatedAt),
};

BackupFile buildCatalogBackup(
  List<ItemReadModel> items, {
  required DateTime exportedAt,
}) {
  final sorted = [...items]..sort((a, b) => a.createdAt.compareTo(b.createdAt));
  return buildBackupFile(
    module: 'catalog',
    fileSlug: 'database',
    collections: {'items': sorted.map(catalogItemBackupEntry).toList()},
    exportedAt: exportedAt,
  );
}

Future<BackupFile> loadCatalogBackup(
  CatalogBackupReadService readService, {
  DateTime? now,
}) async {
  final items = await readService.fetchAllItems();
  return buildCatalogBackup(items, exportedAt: now ?? DateTime.now());
}
