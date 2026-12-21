import 'package:core/shared/errors/domain_error.dart';

class MovementConcept {
  const MovementConcept._(this.value);

  static const maxLength = 200;

  factory MovementConcept.create(String value) {
    final trimmed = value.trim();
    if (trimmed.length > maxLength) throw InvalidMovementConceptError(value);
    return MovementConcept._(trimmed);
  }

  factory MovementConcept.empty() => const MovementConcept._('');

  final String value;

  bool get isEmpty => value.isEmpty;

  @override
  bool operator ==(Object other) =>
      other is MovementConcept && other.value == value;

  @override
  int get hashCode => value.hashCode;

  @override
  String toString() => value;
}

class InvalidMovementConceptError extends DomainError {
  InvalidMovementConceptError(String value)
      : super('a movement concept can be at most 200 characters');
}
