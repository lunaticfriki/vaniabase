import 'package:core/shared/errors/domain_error.dart';

final _amountPattern = RegExp(r'^([+-])?(\d+)(?:[.,](\d{1,2}))?$');

class Money implements Comparable<Money> {
  const Money._(this.cents);

  static const maxCents = 99999999999;

  factory Money.cents(int cents) {
    if (cents.abs() > maxCents) throw MoneyOutOfRangeError(cents);
    return Money._(cents);
  }

  factory Money.zero() => const Money._(0);

  factory Money.parse(String value) {
    final match = _amountPattern.firstMatch(value.trim().replaceAll(' ', ''));
    if (match == null) throw InvalidMoneyError(value);
    final units = int.parse(match.group(2)!);
    final decimals = (match.group(3) ?? '').padRight(2, '0');
    final cents = units * 100 + int.parse(decimals);
    return Money.cents(match.group(1) == '-' ? -cents : cents);
  }

  final int cents;

  bool get isZero => cents == 0;
  bool get isPositive => cents > 0;
  bool get isNegative => cents < 0;

  Money operator +(Money other) => Money.cents(cents + other.cents);

  Money operator -(Money other) => Money.cents(cents - other.cents);

  Money operator -() => Money._(-cents);

  @override
  int compareTo(Money other) => cents.compareTo(other.cents);

  @override
  bool operator ==(Object other) => other is Money && other.cents == cents;

  @override
  int get hashCode => cents.hashCode;

  @override
  String toString() {
    final sign = cents < 0 ? '-' : '';
    final abs = cents.abs();
    return '$sign${abs ~/ 100}.${(abs % 100).toString().padLeft(2, '0')}';
  }
}

class InvalidMoneyError extends DomainError {
  InvalidMoneyError(String value)
      : super('"$value" is not a valid amount (use up to 2 decimals)');
}

class MoneyOutOfRangeError extends DomainError {
  MoneyOutOfRangeError(int cents)
      : super('$cents cents is out of the supported range');
}
