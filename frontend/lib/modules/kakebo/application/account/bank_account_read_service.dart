import 'package:frontend/modules/kakebo/application/account/bank_account_read_model.dart';

abstract class BankAccountReadService {
  Stream<List<BankAccountReadModel>> watchAccounts();
}
