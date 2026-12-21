import 'package:core/modules/kakebo/domain/errors/kakebo_errors.dart';
import 'package:core/modules/kakebo/domain/value_objects/category_kind.dart';
import 'package:core/modules/kakebo/domain/value_objects/movement_kind.dart';

class MovementCategoryPolicy {
  const MovementCategoryPolicy._();

  static void ensureFits(MovementKind movement, CategoryKind category) {
    final expected = movement.categoryKind;
    if (expected == null) throw TransferCannotBeCategorizedError();
    if (expected != category) {
      throw CategoryKindMismatchError(movement, category);
    }
  }
}
