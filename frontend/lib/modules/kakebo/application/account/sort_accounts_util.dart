import 'package:frontend/modules/kakebo/application/account/bank_account_read_model.dart';

List<BankAccountReadModel> sortAccountsUtil(
  Iterable<BankAccountReadModel> accounts,
) => accounts.toList()
  ..sort((a, b) {
    final byCreation = a.createdAt.compareTo(b.createdAt);
    if (byCreation != 0) return byCreation;
    return a.name.toLowerCase().compareTo(b.name.toLowerCase());
  });
