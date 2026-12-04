import 'package:core/shared/errors/domain_error.dart';

enum NoteColor {
  none,
  purple,
  magenta,
  yellow,
  blue,
  green,
  orange,
  teal;

  static NoteColor parse(String value) {
    return NoteColor.values.firstWhere(
      (color) => color.name == value,
      orElse: () => throw InvalidNoteColorError(value),
    );
  }
}

class InvalidNoteColorError extends DomainError {
  InvalidNoteColorError(String value)
      : super('"$value" is not a valid note color');
}
