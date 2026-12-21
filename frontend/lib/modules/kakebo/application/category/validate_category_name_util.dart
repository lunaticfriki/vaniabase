import 'package:core/modules/kakebo/domain/value_objects/category_name.dart';

String validateCategoryNameUtil(String name) => CategoryName.create(name).value;
