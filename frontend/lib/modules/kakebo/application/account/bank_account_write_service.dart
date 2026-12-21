import 'package:core/modules/kakebo/domain/value_objects/account_color.dart';

abstract class BankAccountWriteService {
  Future<String> createAccount({
    required String name,
    required AccountColor color,
    required int openingBalanceCents,
  });

  Future<void> updateAccount({
    required String id,
    String? name,
    AccountColor? color,
    int? openingBalanceCents,
  });

  Future<void> deleteAccount({required String id});
}
