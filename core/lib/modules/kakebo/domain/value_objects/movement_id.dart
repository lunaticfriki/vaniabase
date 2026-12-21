import 'package:core/shared/errors/domain_error.dart';
import 'package:core/shared/generate_uuid_util.dart';

final _uuidV4Pattern = RegExp(
  r'^[0-9a-f]{8}-[0-9a-f]{4}-4[0-9a-f]{3}-[89ab][0-9a-f]{3}-[0-9a-f]{12}$',
);

class MovementId {
  const MovementId._(this.value);

  factory MovementId.generate() => MovementId._(generateUuidV4Util());

  factory MovementId.create(String value) {
    if (!_uuidV4Pattern.hasMatch(value)) {
      throw InvalidMovementIdError(value);
    }
    return MovementId._(value);
  }

  factory MovementId.empty() =>
      const MovementId._('00000000-0000-0000-0000-000000000000');

  final String value;

  @override
  bool operator ==(Object other) => other is MovementId && other.value == value;

  @override
  int get hashCode => value.hashCode;

  @override
  String toString() => value;
}

class InvalidMovementIdError extends DomainError {
  InvalidMovementIdError(String value)
      : super('"$value" is not a valid movement id');
}
