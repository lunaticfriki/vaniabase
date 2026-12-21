import 'package:core/modules/kakebo/domain/value_objects/category_kind.dart';
import 'package:core/modules/kakebo/domain/value_objects/category_name.dart';
import 'package:test/test.dart';

import 'kakebo_mother.dart';

void main() {
  group('MovementCategory', () {
    test('keeps its kind and can be renamed', () {
      final category = MovementCategoryMother.groceries();

      category.rename(CategoryName.create('Food'));

      expect(category.kind, CategoryKind.expense);
      expect(category.name, CategoryName.create('Food'));
    });

    test('renaming to the same name is not an edit', () {
      final category = MovementCategoryMother.groceries();
      final before = category.updatedAt;

      category.rename(CategoryName.create('Groceries'));

      expect(category.updatedAt, same(before));
    });
  });
}
