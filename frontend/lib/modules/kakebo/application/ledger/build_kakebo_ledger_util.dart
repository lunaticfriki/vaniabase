import 'package:core/modules/kakebo/domain/services/kakebo_ledger.dart';
import 'package:frontend/modules/kakebo/application/account/bank_account_read_model.dart';
import 'package:frontend/modules/kakebo/application/movement/movement_read_model.dart';

KakeboLedger buildKakeboLedgerUtil({
  required List<BankAccountReadModel> accounts,
  required List<MovementReadModel> movements,
}) => KakeboLedger.build(
  accounts: [
    for (final account in accounts)
      LedgerAccount(key: account.id, openingCents: account.openingBalanceCents),
  ],
  entries: [
    for (final movement in movements)
      LedgerEntry(
        kind: movement.kind,
        day: movement.day,
        amountCents: movement.amountCents,
        accountKey: movement.accountId,
        toAccountKey: movement.toAccountId,
      ),
  ],
);
