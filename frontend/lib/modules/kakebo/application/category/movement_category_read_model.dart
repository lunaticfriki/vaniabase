import 'package:core/modules/kakebo/domain/value_objects/category_kind.dart';

class MovementCategoryReadModel {
  const MovementCategoryReadModel({
    required this.id,
    required this.name,
    required this.kind,
    required this.createdAt,
  });

  final String id;
  final String name;
  final CategoryKind kind;
  final DateTime createdAt;
}
