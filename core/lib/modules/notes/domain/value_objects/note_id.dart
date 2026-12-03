import 'package:core/shared/errors/domain_error.dart';
import 'package:core/shared/generate_uuid_util.dart';

final _uuidV4Pattern = RegExp(
  r'^[0-9a-f]{8}-[0-9a-f]{4}-4[0-9a-f]{3}-[89ab][0-9a-f]{3}-[0-9a-f]{12}$',
);

class NoteId {
  const NoteId._(this.value);

  factory NoteId.generate() => NoteId._(generateUuidV4Util());

  factory NoteId.create(String value) {
    if (!_uuidV4Pattern.hasMatch(value)) {
      throw InvalidNoteIdError(value);
    }
    return NoteId._(value);
  }

  factory NoteId.empty() =>
      const NoteId._('00000000-0000-0000-0000-000000000000');

  final String value;

  @override
  bool operator ==(Object other) => other is NoteId && other.value == value;

  @override
  int get hashCode => value.hashCode;

  @override
  String toString() => value;
}

class InvalidNoteIdError extends DomainError {
  InvalidNoteIdError(String value) : super('"$value" is not a valid note id');
}
