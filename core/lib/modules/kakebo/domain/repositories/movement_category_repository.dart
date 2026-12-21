import 'package:core/modules/identity/domain/value_objects/user_id.dart';
import 'package:core/modules/kakebo/domain/entities/movement_category.dart';
import 'package:core/modules/kakebo/domain/value_objects/category_id.dart';
import 'package:core/modules/kakebo/domain/value_objects/category_kind.dart';

abstract class MovementCategoryRepository {
  Future<MovementCategory?> findById(CategoryId id);

  Future<List<MovementCategory>> listByOwner(
    UserId ownerId, {
    CategoryKind? kind,
  });

  Future<void> save(MovementCategory category);

  Future<void> delete(CategoryId id);
}
