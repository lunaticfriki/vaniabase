import 'package:frontend/modules/kakebo/application/category/movement_category_read_model.dart';

List<MovementCategoryReadModel> sortCategoriesUtil(
  Iterable<MovementCategoryReadModel> categories,
) =>
    categories.toList()
      ..sort((a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()));
