import 'package:frontend/modules/kakebo/application/account/bank_account_read_model.dart';
import 'package:frontend/modules/kakebo/application/backup/kakebo_backup_read_service.dart';
import 'package:frontend/modules/kakebo/application/category/movement_category_read_model.dart';
import 'package:frontend/modules/kakebo/application/movement/movement_read_model.dart';
import 'package:frontend/shared/backup/backup_file.dart';
import 'package:frontend/shared/backup/backup_file_util.dart';

Map<String, Object?> bankAccountBackupEntry(BankAccountReadModel account) => {
  'id': account.id,
  'name': account.name,
  'color': account.color.name,
  'openingBalanceCents': account.openingBalanceCents,
  'createdAt': backupTimestamp(account.createdAt),
};

Map<String, Object?> movementCategoryBackupEntry(
  MovementCategoryReadModel category,
) => {
  'id': category.id,
  'name': category.name,
  'kind': category.kind.name,
  'createdAt': backupTimestamp(category.createdAt),
};

Map<String, Object?> movementBackupEntry(MovementReadModel movement) => {
  'id': movement.id,
  'kind': movement.kind.name,
  'day': movement.day.iso,
  'amountCents': movement.amountCents,
  'accountId': movement.accountId,
  'toAccountId': movement.toAccountId,
  'categoryId': movement.categoryId,
  'concept': movement.concept,
  'createdAt': backupTimestamp(movement.createdAt),
};

BackupFile buildKakeboBackup({
  required List<BankAccountReadModel> accounts,
  required List<MovementCategoryReadModel> categories,
  required List<MovementReadModel> movements,
  required DateTime exportedAt,
}) {
  final sortedAccounts = [...accounts]
    ..sort((a, b) => a.createdAt.compareTo(b.createdAt));
  final sortedCategories = [...categories]
    ..sort((a, b) => a.createdAt.compareTo(b.createdAt));
  final sortedMovements = [...movements]
    ..sort((a, b) {
      final byDay = a.day.compareTo(b.day);
      return byDay != 0 ? byDay : a.createdAt.compareTo(b.createdAt);
    });
  return buildBackupFile(
    module: 'kakebo',
    fileSlug: 'kakebo',
    collections: {
      'accounts': sortedAccounts.map(bankAccountBackupEntry).toList(),
      'categories': sortedCategories.map(movementCategoryBackupEntry).toList(),
      'movements': sortedMovements.map(movementBackupEntry).toList(),
    },
    exportedAt: exportedAt,
  );
}

Future<BackupFile> loadKakeboBackup(
  KakeboBackupReadService readService, {
  DateTime? now,
}) async {
  final (accounts, categories, movements) = await (
    readService.fetchAllAccounts(),
    readService.fetchAllCategories(),
    readService.fetchAllMovements(),
  ).wait;
  return buildKakeboBackup(
    accounts: accounts,
    categories: categories,
    movements: movements,
    exportedAt: now ?? DateTime.now(),
  );
}
