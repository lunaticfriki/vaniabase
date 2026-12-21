import 'dart:async';

import 'package:core/modules/kakebo/domain/value_objects/category_kind.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:frontend/modules/kakebo/application/category/movement_category_read_model.dart';
import 'package:frontend/modules/kakebo/application/category/movement_category_read_service.dart';
import 'package:frontend/modules/kakebo/application/category/movement_category_write_service.dart';
import 'package:frontend/modules/kakebo/application/category/sort_categories_util.dart';
import 'package:frontend/modules/kakebo/application/category/validate_category_name_util.dart';
import 'package:frontend/modules/kakebo/application/movement/movement_read_model.dart';
import 'package:frontend/modules/kakebo/application/movement/movement_read_service.dart';

sealed class CategoriesState {
  const CategoriesState();
}

class CategoriesLoading extends CategoriesState {
  const CategoriesLoading();
}

class CategoriesError extends CategoriesState {
  const CategoriesError(this.message);

  final String message;
}

class CategoriesLoaded extends CategoriesState {
  const CategoriesLoaded({
    required this.income,
    required this.expense,
    required this.usage,
  });

  final List<MovementCategoryReadModel> income;
  final List<MovementCategoryReadModel> expense;
  final Map<String, int> usage;

  int usageOf(MovementCategoryReadModel category) => usage[category.id] ?? 0;
}

class CategoriesStateService extends Cubit<CategoriesState> {
  CategoriesStateService(
    MovementCategoryReadService categoryReadService,
    MovementReadService movementReadService,
    this._writeService,
  ) : super(const CategoriesLoading()) {
    _subscriptions = [
      categoryReadService.watchCategories().listen((categories) {
        _categories = sortCategoriesUtil(categories);
        _refresh();
      }, onError: _fail),
      movementReadService.watchMovements().listen((movements) {
        _movements = movements;
        _refresh();
      }, onError: _fail),
    ];
  }

  final MovementCategoryWriteService _writeService;
  late final List<StreamSubscription<Object?>> _subscriptions;
  List<MovementCategoryReadModel>? _categories;
  List<MovementReadModel>? _movements;

  void _refresh() {
    final categories = _categories;
    final movements = _movements;
    if (categories == null || movements == null) return;
    final usage = <String, int>{};
    for (final movement in movements) {
      final categoryId = movement.categoryId;
      if (categoryId != null) usage[categoryId] = (usage[categoryId] ?? 0) + 1;
    }
    emit(
      CategoriesLoaded(
        income: [
          for (final c in categories)
            if (c.kind == CategoryKind.income) c,
        ],
        expense: [
          for (final c in categories)
            if (c.kind == CategoryKind.expense) c,
        ],
        usage: usage,
      ),
    );
  }

  void _fail(Object error) => emit(CategoriesError(error.toString()));

  Future<void> create({
    required String name,
    required CategoryKind kind,
  }) async => _writeService.createCategory(
    name: validateCategoryNameUtil(name),
    kind: kind,
  );

  Future<void> rename({required String id, required String name}) async =>
      _writeService.renameCategory(
        id: id,
        name: validateCategoryNameUtil(name),
      );

  Future<void> delete(String id) => _writeService.deleteCategory(id: id);

  @override
  Future<void> close() async {
    for (final subscription in _subscriptions) {
      await subscription.cancel();
    }
    return super.close();
  }
}
