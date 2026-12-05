import 'package:core/shared/errors/domain_error.dart';

class TaskName {
  const TaskName._(this.value);

  factory TaskName.create(String value) {
    final trimmed = value.trim();
    if (trimmed.isEmpty || trimmed.length > 200) {
      throw InvalidTaskNameError(value);
    }
    return TaskName._(trimmed);
  }

  factory TaskName.empty() => const TaskName._('');

  final String value;

  @override
  bool operator ==(Object other) => other is TaskName && other.value == value;

  @override
  int get hashCode => value.hashCode;

  @override
  String toString() => value;
}

class InvalidTaskNameError extends DomainError {
  InvalidTaskNameError(String value)
      : super('"$value" is not a valid task name (1-200 characters)');
}
