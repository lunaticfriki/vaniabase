import 'package:core/modules/identity/domain/value_objects/user_id.dart';
import 'package:core/modules/kakebo/domain/entities/bank_account.dart';
import 'package:core/modules/kakebo/domain/value_objects/account_id.dart';

abstract class BankAccountRepository {
  Future<BankAccount?> findById(AccountId id);

  Future<List<BankAccount>> listByOwner(UserId ownerId);

  Future<void> save(BankAccount account);

  Future<void> delete(AccountId id);
}
