import 'package:core/modules/kakebo/domain/errors/kakebo_errors.dart';
import 'package:core/modules/kakebo/domain/services/movement_category_policy.dart';
import 'package:core/modules/kakebo/domain/value_objects/category_kind.dart';
import 'package:core/modules/kakebo/domain/value_objects/movement_kind.dart';
import 'package:test/test.dart';

void main() {
  group('MovementCategoryPolicy', () {
    test('accepts categories of the same kind', () {
      MovementCategoryPolicy.ensureFits(
        MovementKind.income,
        CategoryKind.income,
      );
      MovementCategoryPolicy.ensureFits(
        MovementKind.expense,
        CategoryKind.expense,
      );
    });

    test('rejects a category of the other kind', () {
      expect(
        () => MovementCategoryPolicy.ensureFits(
          MovementKind.expense,
          CategoryKind.income,
        ),
        throwsA(isA<CategoryKindMismatchError>()),
      );
    });

    test('rejects any category on a transfer', () {
      expect(
        () => MovementCategoryPolicy.ensureFits(
          MovementKind.transfer,
          CategoryKind.expense,
        ),
        throwsA(isA<TransferCannotBeCategorizedError>()),
      );
    });
  });
}
