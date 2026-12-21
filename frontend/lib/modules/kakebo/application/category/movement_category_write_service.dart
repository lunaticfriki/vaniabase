import 'package:core/modules/kakebo/domain/value_objects/category_kind.dart';

abstract class MovementCategoryWriteService {
  Future<String> createCategory({
    required String name,
    required CategoryKind kind,
  });

  Future<void> renameCategory({required String id, required String name});

  Future<void> deleteCategory({required String id});
}
