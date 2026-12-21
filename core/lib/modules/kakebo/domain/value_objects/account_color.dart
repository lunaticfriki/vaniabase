import 'package:core/shared/errors/domain_error.dart';

enum AccountColor {
  purple,
  magenta,
  yellow,
  blue,
  green,
  orange,
  teal;

  static AccountColor parse(String value) {
    return AccountColor.values.firstWhere(
      (color) => color.name == value,
      orElse: () => throw InvalidAccountColorError(value),
    );
  }

  static const defaultOrder = [
    AccountColor.blue,
    AccountColor.magenta,
    AccountColor.orange,
    AccountColor.purple,
    AccountColor.teal,
    AccountColor.green,
    AccountColor.yellow,
  ];

  static AccountColor firstUnused(Iterable<AccountColor> used) {
    final taken = used.toSet();
    return defaultOrder.firstWhere(
      (color) => !taken.contains(color),
      orElse: () => defaultOrder[taken.length % defaultOrder.length],
    );
  }
}

class InvalidAccountColorError extends DomainError {
  InvalidAccountColorError(String value)
      : super('"$value" is not a valid account color');
}
