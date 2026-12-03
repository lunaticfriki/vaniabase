import 'package:core/shared/errors/domain_error.dart';

class NoteBody {
  const NoteBody._(this.value);

  factory NoteBody.create(String value) {
    final trimmed = value.trim();
    if (trimmed.isEmpty || trimmed.length > 100000) {
      throw InvalidNoteBodyError(value);
    }
    return NoteBody._(trimmed);
  }

  factory NoteBody.empty() => const NoteBody._('');

  final String value;

  @override
  bool operator ==(Object other) => other is NoteBody && other.value == value;

  @override
  int get hashCode => value.hashCode;

  @override
  String toString() => value;
}

class InvalidNoteBodyError extends DomainError {
  InvalidNoteBodyError(String value)
      : super('"$value" is not a valid note body (1-100000 characters)');
}
