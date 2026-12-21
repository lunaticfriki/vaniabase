import 'package:core/shared/errors/domain_error.dart';

enum CategoryKind {
  income,
  expense;

  static CategoryKind parse(String value) {
    return CategoryKind.values.firstWhere(
      (kind) => kind.name == value,
      orElse: () => throw InvalidCategoryKindError(value),
    );
  }
}

class InvalidCategoryKindError extends DomainError {
  InvalidCategoryKindError(String value)
      : super('"$value" is not a valid category kind');
}
