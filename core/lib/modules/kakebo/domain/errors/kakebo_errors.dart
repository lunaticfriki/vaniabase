import 'package:core/modules/kakebo/domain/value_objects/category_kind.dart';
import 'package:core/modules/kakebo/domain/value_objects/movement_kind.dart';
import 'package:core/shared/errors/domain_error.dart';

class TransferToSameAccountError extends DomainError {
  TransferToSameAccountError()
      : super('a transfer needs two different accounts');
}

class TransferCannotBeCategorizedError extends DomainError {
  TransferCannotBeCategorizedError()
      : super('a transfer between your accounts has no category');
}

class CategoryKindMismatchError extends DomainError {
  CategoryKindMismatchError(MovementKind movement, CategoryKind category)
      : super(
          'an ${movement.name} cannot use an ${category.name} category',
        );
}
