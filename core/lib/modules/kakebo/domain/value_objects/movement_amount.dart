import 'package:core/modules/kakebo/domain/value_objects/money.dart';
import 'package:core/shared/errors/domain_error.dart';

class MovementAmount {
  const MovementAmount._(this.money);

  factory MovementAmount.create(Money money) {
    if (!money.isPositive) throw NonPositiveMovementAmountError(money);
    return MovementAmount._(money);
  }

  factory MovementAmount.parse(String value) =>
      MovementAmount.create(Money.parse(value));

  final Money money;

  int get cents => money.cents;

  @override
  bool operator ==(Object other) =>
      other is MovementAmount && other.money == money;

  @override
  int get hashCode => money.hashCode;

  @override
  String toString() => money.toString();
}

class NonPositiveMovementAmountError extends DomainError {
  NonPositiveMovementAmountError(Money money)
      : super('a movement amount must be greater than zero (got $money)');
}
