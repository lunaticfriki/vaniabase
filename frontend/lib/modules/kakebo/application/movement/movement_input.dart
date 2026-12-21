import 'package:core/modules/kakebo/domain/value_objects/calendar_day.dart';
import 'package:core/modules/kakebo/domain/value_objects/movement_kind.dart';

class MovementInput {
  const MovementInput({
    required this.kind,
    required this.day,
    required this.amountCents,
    required this.accountId,
    this.toAccountId,
    this.categoryId,
    this.concept = '',
  });

  final MovementKind kind;
  final CalendarDay day;
  final int amountCents;
  final String accountId;
  final String? toAccountId;
  final String? categoryId;
  final String concept;
}
