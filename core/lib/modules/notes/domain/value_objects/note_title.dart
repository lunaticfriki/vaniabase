import 'package:core/shared/errors/domain_error.dart';

class NoteTitle {
  const NoteTitle._(this.value);

  factory NoteTitle.create(String value) {
    final trimmed = value.trim();
    if (trimmed.isEmpty || trimmed.length > 200) {
      throw InvalidNoteTitleError(value);
    }
    return NoteTitle._(trimmed);
  }

  factory NoteTitle.empty() => const NoteTitle._('');

  final String value;

  @override
  bool operator ==(Object other) => other is NoteTitle && other.value == value;

  @override
  int get hashCode => value.hashCode;

  @override
  String toString() => value;
}

class InvalidNoteTitleError extends DomainError {
  InvalidNoteTitleError(String value)
      : super('"$value" is not a valid note title (1-200 characters)');
}
