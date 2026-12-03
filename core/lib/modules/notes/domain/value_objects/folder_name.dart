import 'package:core/shared/errors/domain_error.dart';

class FolderName {
  const FolderName._(this.value);

  factory FolderName.create(String value) {
    final trimmed = value.trim();
    if (trimmed.isEmpty || trimmed.length > 100) {
      throw InvalidFolderNameError(value);
    }
    return FolderName._(trimmed);
  }

  factory FolderName.empty() => const FolderName._('');

  final String value;

  @override
  bool operator ==(Object other) => other is FolderName && other.value == value;

  @override
  int get hashCode => value.hashCode;

  @override
  String toString() => value;
}

class InvalidFolderNameError extends DomainError {
  InvalidFolderNameError(String value)
      : super('"$value" is not a valid folder name (1-100 characters)');
}
