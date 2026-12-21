import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:frontend/composition_root.dart';
import 'package:frontend/modules/kakebo/application/category/categories_state_service.dart';
import 'package:frontend/modules/kakebo/application/category/movement_category_read_model.dart';
import 'package:frontend/modules/kakebo/application/category/movement_category_read_service.dart';
import 'package:frontend/modules/kakebo/application/category/movement_category_write_service.dart';
import 'package:frontend/modules/kakebo/application/movement/movement_read_service.dart';
import 'package:frontend/modules/kakebo/presentation/categories/categories_view.dart';
import 'package:frontend/modules/kakebo/presentation/categories/category_dialog.dart';
import 'package:frontend/modules/kakebo/presentation/confirm_kakebo_delete_util.dart';
import 'package:frontend/modules/kakebo/presentation/run_kakebo_change_util.dart';

class CategoriesContainer extends StatefulWidget {
  const CategoriesContainer({super.key});

  @override
  State<CategoriesContainer> createState() => _CategoriesContainerState();
}

class _CategoriesContainerState extends State<CategoriesContainer> {
  late final CategoriesStateService _stateService;

  @override
  void initState() {
    super.initState();
    _stateService = CategoriesStateService(
      getIt<MovementCategoryReadService>(),
      getIt<MovementReadService>(),
      getIt<MovementCategoryWriteService>(),
    );
  }

  @override
  void dispose() {
    _stateService.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider.value(
      value: _stateService,
      child: BlocBuilder<CategoriesStateService, CategoriesState>(
        builder: (context, state) => switch (state) {
          CategoriesLoading() => const Center(
            child: CircularProgressIndicator(),
          ),
          CategoriesError(:final message) => Center(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Text(message, textAlign: TextAlign.center),
            ),
          ),
          CategoriesLoaded() => CategoriesView(
            income: state.income,
            expense: state.expense,
            usageOf: state.usageOf,
            onNewCategory: (kind) => showCategoryDialog(
              context,
              initialKind: kind,
              onSave: _stateService.create,
            ),
            onRename: (category) => showCategoryDialog(
              context,
              category: category,
              onSave: ({required name, required kind}) =>
                  _stateService.rename(id: category.id, name: name),
            ),
            onDelete: (category) =>
                _confirmAndDelete(context, category, state.usageOf(category)),
          ),
        },
      ),
    );
  }

  Future<void> _confirmAndDelete(
    BuildContext context,
    MovementCategoryReadModel category,
    int usage,
  ) async {
    final confirmed = await confirmKakeboDeleteUtil(
      context,
      title: 'Delete category',
      message: usage == 0
          ? '"${category.name}" will be deleted.'
          : '"${category.name}" will be deleted. Its $usage '
                '${usage == 1 ? 'movement stays' : 'movements stay'}, '
                'with no category.',
    );
    if (confirmed && context.mounted) {
      await runKakeboChangeUtil(
        context,
        () => _stateService.delete(category.id),
        done: 'Category deleted',
      );
    }
  }
}
