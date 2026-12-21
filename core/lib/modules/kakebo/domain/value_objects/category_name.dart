import 'package:core/shared/errors/domain_error.dart';

class CategoryName {
  const CategoryName._(this.value);

  static const maxLength = 50;

  factory CategoryName.create(String value) {
    final trimmed = value.trim();
    if (trimmed.isEmpty || trimmed.length > maxLength) {
      throw InvalidCategoryNameError(value);
    }
    return CategoryName._(trimmed);
  }

  factory CategoryName.empty() => const CategoryName._('');

  final String value;

  @override
  bool operator ==(Object other) =>
      other is CategoryName && other.value == value;

  @override
  int get hashCode => value.hashCode;

  @override
  String toString() => value;
}

class InvalidCategoryNameError extends DomainError {
  InvalidCategoryNameError(String value)
      : super('"$value" is not a valid category name (1-50 characters)');
}
