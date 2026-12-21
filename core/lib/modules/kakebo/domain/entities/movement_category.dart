import 'package:core/modules/identity/domain/value_objects/user_id.dart';
import 'package:core/modules/kakebo/domain/value_objects/category_id.dart';
import 'package:core/modules/kakebo/domain/value_objects/category_kind.dart';
import 'package:core/modules/kakebo/domain/value_objects/category_name.dart';
import 'package:core/shared/value_objects/timestamp.dart';

class MovementCategory {
  MovementCategory._(
    this.id,
    this.ownerId,
    this.kind,
    this.createdAt,
    this._name,
    this._updatedAt,
  );

  factory MovementCategory.create({
    required UserId ownerId,
    required CategoryName name,
    required CategoryKind kind,
  }) {
    final now = Timestamp.now();
    return MovementCategory._(
      CategoryId.generate(),
      ownerId,
      kind,
      now,
      name,
      now,
    );
  }

  factory MovementCategory.fromPersistence({
    required CategoryId id,
    required UserId ownerId,
    required CategoryName name,
    required CategoryKind kind,
    required Timestamp createdAt,
    required Timestamp updatedAt,
  }) {
    return MovementCategory._(id, ownerId, kind, createdAt, name, updatedAt);
  }

  factory MovementCategory.empty() {
    final now = Timestamp.empty();
    return MovementCategory._(
      CategoryId.empty(),
      UserId.empty(),
      CategoryKind.expense,
      now,
      CategoryName.empty(),
      now,
    );
  }

  final CategoryId id;
  final UserId ownerId;
  final CategoryKind kind;
  final Timestamp createdAt;

  CategoryName _name;
  Timestamp _updatedAt;

  CategoryName get name => _name;
  Timestamp get updatedAt => _updatedAt;

  void rename(CategoryName name) {
    if (name == _name) return;
    _name = name;
    _updatedAt = Timestamp.now();
  }

  bool isOwnedBy(UserId userId) => ownerId == userId;

  @override
  bool operator ==(Object other) => other is MovementCategory && other.id == id;

  @override
  int get hashCode => id.hashCode;
}
