import 'package:core/modules/kakebo/domain/value_objects/account_color.dart';

class BankAccountReadModel {
  const BankAccountReadModel({
    required this.id,
    required this.name,
    required this.color,
    required this.openingBalanceCents,
    required this.createdAt,
  });

  final String id;
  final String name;
  final AccountColor color;
  final int openingBalanceCents;
  final DateTime createdAt;
}
