import 'package:core/modules/kakebo/domain/errors/kakebo_errors.dart';
import 'package:core/modules/kakebo/domain/services/movement_category_policy.dart';
import 'package:core/modules/kakebo/domain/value_objects/calendar_day.dart';
import 'package:core/modules/kakebo/domain/value_objects/movement_amount.dart';
import 'package:core/modules/kakebo/domain/value_objects/movement_concept.dart';
import 'package:core/modules/kakebo/domain/value_objects/movement_kind.dart';
import 'package:frontend/modules/kakebo/application/category/movement_category_read_model.dart';
import 'package:frontend/modules/kakebo/application/movement/movement_input.dart';

class MissingAccountError implements Exception {
  const MissingAccountError();

  @override
  String toString() => 'Pick an account';
}

MovementInput validateMovementInputUtil({
  required MovementKind kind,
  required CalendarDay day,
  required String amount,
  required String? accountId,
  String? toAccountId,
  MovementCategoryReadModel? category,
  String concept = '',
}) {
  final parsedAmount = MovementAmount.parse(amount);
  if (accountId == null) throw const MissingAccountError();
  final isTransfer = kind == MovementKind.transfer;
  if (isTransfer) {
    if (toAccountId == null) throw const MissingAccountError();
    if (toAccountId == accountId) throw TransferToSameAccountError();
  }
  if (category != null) MovementCategoryPolicy.ensureFits(kind, category.kind);
  return MovementInput(
    kind: kind,
    day: day,
    amountCents: parsedAmount.cents,
    accountId: accountId,
    toAccountId: isTransfer ? toAccountId : null,
    categoryId: isTransfer ? null : category?.id,
    concept: MovementConcept.create(concept).value,
  );
}
