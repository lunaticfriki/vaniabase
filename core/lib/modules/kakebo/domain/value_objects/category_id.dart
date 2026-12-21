import 'package:core/shared/errors/domain_error.dart';
import 'package:core/shared/generate_uuid_util.dart';

final _uuidV4Pattern = RegExp(
  r'^[0-9a-f]{8}-[0-9a-f]{4}-4[0-9a-f]{3}-[89ab][0-9a-f]{3}-[0-9a-f]{12}$',
);

class CategoryId {
  const CategoryId._(this.value);

  factory CategoryId.generate() => CategoryId._(generateUuidV4Util());

  factory CategoryId.create(String value) {
    if (!_uuidV4Pattern.hasMatch(value)) {
      throw InvalidCategoryIdError(value);
    }
    return CategoryId._(value);
  }

  factory CategoryId.empty() =>
      const CategoryId._('00000000-0000-0000-0000-000000000000');

  final String value;

  @override
  bool operator ==(Object other) => other is CategoryId && other.value == value;

  @override
  int get hashCode => value.hashCode;

  @override
  String toString() => value;
}

class InvalidCategoryIdError extends DomainError {
  InvalidCategoryIdError(String value)
      : super('"$value" is not a valid movement category id');
}
