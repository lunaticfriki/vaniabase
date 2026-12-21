import 'package:frontend/modules/kakebo/application/account/bank_account_read_model.dart';
import 'package:frontend/modules/kakebo/application/category/movement_category_read_model.dart';
import 'package:frontend/modules/kakebo/application/movement/movement_read_model.dart';

abstract class KakeboBackupReadService {
  Future<List<BankAccountReadModel>> fetchAllAccounts();

  Future<List<MovementCategoryReadModel>> fetchAllCategories();

  Future<List<MovementReadModel>> fetchAllMovements();
}
