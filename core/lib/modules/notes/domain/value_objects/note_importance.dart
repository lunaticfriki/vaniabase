import 'package:core/shared/errors/domain_error.dart';

enum NoteImportance {
  low,
  mid,
  high;

  static NoteImportance parse(String value) {
    return NoteImportance.values.firstWhere(
      (importance) => importance.name == value,
      orElse: () => throw InvalidNoteImportanceError(value),
    );
  }
}

class InvalidNoteImportanceError extends DomainError {
  InvalidNoteImportanceError(String value)
      : super('"$value" is not a valid note importance');
}
