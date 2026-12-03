import 'package:core/shared/errors/domain_error.dart';
import 'package:core/shared/generate_uuid_util.dart';

final _uuidV4Pattern = RegExp(
  r'^[0-9a-f]{8}-[0-9a-f]{4}-4[0-9a-f]{3}-[89ab][0-9a-f]{3}-[0-9a-f]{12}$',
);

class NoteFolderId {
  const NoteFolderId._(this.value);

  factory NoteFolderId.generate() => NoteFolderId._(generateUuidV4Util());

  factory NoteFolderId.create(String value) {
    if (!_uuidV4Pattern.hasMatch(value)) {
      throw InvalidNoteFolderIdError(value);
    }
    return NoteFolderId._(value);
  }

  factory NoteFolderId.empty() =>
      const NoteFolderId._('00000000-0000-0000-0000-000000000000');

  final String value;

  @override
  bool operator ==(Object other) =>
      other is NoteFolderId && other.value == value;

  @override
  int get hashCode => value.hashCode;

  @override
  String toString() => value;
}

class InvalidNoteFolderIdError extends DomainError {
  InvalidNoteFolderIdError(String value)
      : super('"$value" is not a valid note folder id');
}
