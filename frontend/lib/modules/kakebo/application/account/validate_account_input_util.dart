import 'package:core/modules/kakebo/domain/value_objects/account_name.dart';
import 'package:core/modules/kakebo/domain/value_objects/money.dart';

({String name, int openingBalanceCents}) validateAccountInputUtil({
  required String name,
  required String openingBalance,
}) {
  final balance = openingBalance.trim();
  return (
    name: AccountName.create(name).value,
    openingBalanceCents: balance.isEmpty ? 0 : Money.parse(balance).cents,
  );
}
