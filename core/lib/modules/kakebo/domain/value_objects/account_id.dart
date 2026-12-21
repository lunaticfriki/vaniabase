import 'package:core/shared/errors/domain_error.dart';
import 'package:core/shared/generate_uuid_util.dart';

final _uuidV4Pattern = RegExp(
  r'^[0-9a-f]{8}-[0-9a-f]{4}-4[0-9a-f]{3}-[89ab][0-9a-f]{3}-[0-9a-f]{12}$',
);

class AccountId {
  const AccountId._(this.value);

  factory AccountId.generate() => AccountId._(generateUuidV4Util());

  factory AccountId.create(String value) {
    if (!_uuidV4Pattern.hasMatch(value)) {
      throw InvalidAccountIdError(value);
    }
    return AccountId._(value);
  }

  factory AccountId.empty() =>
      const AccountId._('00000000-0000-0000-0000-000000000000');

  final String value;

  @override
  bool operator ==(Object other) => other is AccountId && other.value == value;

  @override
  int get hashCode => value.hashCode;

  @override
  String toString() => value;
}

class InvalidAccountIdError extends DomainError {
  InvalidAccountIdError(String value)
      : super('"$value" is not a valid bank account id');
}
