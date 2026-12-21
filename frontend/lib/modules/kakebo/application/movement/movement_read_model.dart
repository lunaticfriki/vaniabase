import 'package:core/modules/kakebo/domain/value_objects/calendar_day.dart';
import 'package:core/modules/kakebo/domain/value_objects/movement_kind.dart';

class MovementReadModel {
  const MovementReadModel({
    required this.id,
    required this.kind,
    required this.day,
    required this.amountCents,
    required this.accountId,
    required this.createdAt,
    this.toAccountId,
    this.categoryId,
    this.concept = '',
  });

  final String id;
  final MovementKind kind;
  final CalendarDay day;
  final int amountCents;
  final String accountId;
  final String? toAccountId;
  final String? categoryId;
  final String concept;
  final DateTime createdAt;

  bool involves(String account) =>
      account == accountId || account == toAccountId;
}
