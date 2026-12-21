import 'package:core/shared/errors/domain_error.dart';

class AccountName {
  const AccountName._(this.value);

  static const maxLength = 50;

  factory AccountName.create(String value) {
    final trimmed = value.trim();
    if (trimmed.isEmpty || trimmed.length > maxLength) {
      throw InvalidAccountNameError(value);
    }
    return AccountName._(trimmed);
  }

  factory AccountName.empty() => const AccountName._('');

  final String value;

  @override
  bool operator ==(Object other) =>
      other is AccountName && other.value == value;

  @override
  int get hashCode => value.hashCode;

  @override
  String toString() => value;
}

class InvalidAccountNameError extends DomainError {
  InvalidAccountNameError(String value)
      : super('"$value" is not a valid account name (1-50 characters)');
}
