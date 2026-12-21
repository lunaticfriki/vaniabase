import 'package:core/modules/kakebo/domain/value_objects/category_kind.dart';
import 'package:core/shared/errors/domain_error.dart';

enum MovementKind {
  income,
  expense,
  transfer;

  CategoryKind? get categoryKind => switch (this) {
        MovementKind.income => CategoryKind.income,
        MovementKind.expense => CategoryKind.expense,
        MovementKind.transfer => null,
      };

  int effectSign({required bool isSource, required bool isDestination}) =>
      switch (this) {
        MovementKind.income when isSource => 1,
        MovementKind.expense when isSource => -1,
        MovementKind.transfer when isSource => -1,
        MovementKind.transfer when isDestination => 1,
        _ => 0,
      };

  static MovementKind parse(String value) {
    return MovementKind.values.firstWhere(
      (kind) => kind.name == value,
      orElse: () => throw InvalidMovementKindError(value),
    );
  }
}

class InvalidMovementKindError extends DomainError {
  InvalidMovementKindError(String value)
      : super('"$value" is not a valid movement kind');
}
