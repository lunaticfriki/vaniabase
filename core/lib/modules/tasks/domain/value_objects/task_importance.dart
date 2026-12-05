import 'package:core/shared/errors/domain_error.dart';

enum TaskImportance {
  low,
  mid,
  high;

  static TaskImportance parse(String value) {
    return TaskImportance.values.firstWhere(
      (importance) => importance.name == value,
      orElse: () => throw InvalidTaskImportanceError(value),
    );
  }
}

class InvalidTaskImportanceError extends DomainError {
  InvalidTaskImportanceError(String value)
      : super('"$value" is not a valid task importance');
}
