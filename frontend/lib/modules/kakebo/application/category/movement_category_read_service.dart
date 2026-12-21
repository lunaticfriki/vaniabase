import 'package:frontend/modules/kakebo/application/category/movement_category_read_model.dart';

abstract class MovementCategoryReadService {
  Stream<List<MovementCategoryReadModel>> watchCategories();
}
