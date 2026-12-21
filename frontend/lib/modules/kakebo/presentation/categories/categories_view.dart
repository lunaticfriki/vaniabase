import 'package:core/modules/kakebo/domain/value_objects/category_kind.dart';
import 'package:flutter/material.dart';
import 'package:frontend/modules/kakebo/application/category/movement_category_read_model.dart';
import 'package:frontend/modules/kakebo/presentation/kakebo_colors_util.dart';
import 'package:pixelarticons/pixel.dart';

const categoriesTitle = 'Categories';

class CategoriesView extends StatelessWidget {
  const CategoriesView({
    required this.income,
    required this.expense,
    required this.usageOf,
    required this.onNewCategory,
    required this.onRename,
    required this.onDelete,
    super.key,
  });

  final List<MovementCategoryReadModel> income;
  final List<MovementCategoryReadModel> expense;
  final int Function(MovementCategoryReadModel category) usageOf;
  final ValueChanged<CategoryKind> onNewCategory;
  final ValueChanged<MovementCategoryReadModel> onRename;
  final ValueChanged<MovementCategoryReadModel> onDelete;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 720),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  categoriesTitle,
                  style: theme.textTheme.headlineSmall?.copyWith(
                    color: theme.colorScheme.primary,
                  ),
                ),
                const SizedBox(height: 12),
                _section(
                  theme,
                  kind: CategoryKind.expense,
                  title: 'Expenses',
                  color: expenseColorUtil(theme),
                  categories: expense,
                ),
                const SizedBox(height: 24),
                _section(
                  theme,
                  kind: CategoryKind.income,
                  title: 'Incomes',
                  color: incomeColorUtil(theme),
                  categories: income,
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _section(
    ThemeData theme, {
    required CategoryKind kind,
    required String title,
    required Color color,
    required List<MovementCategoryReadModel> categories,
  }) {
    final muted = theme.textTheme.bodySmall?.copyWith(
      color: theme.colorScheme.onSurfaceVariant,
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Icon(
              kind == CategoryKind.income
                  ? Pixel.trendingup
                  : Pixel.trendingdown,
              color: color,
            ),
            const SizedBox(width: 8),
            Expanded(child: Text(title, style: theme.textTheme.titleMedium)),
            TextButton.icon(
              key: ValueKey('categories-new-${kind.name}'),
              onPressed: () => onNewCategory(kind),
              icon: const Icon(Pixel.plus),
              label: const Text('New category'),
            ),
          ],
        ),
        if (categories.isEmpty)
          Padding(
            padding: const EdgeInsets.all(16),
            child: Text('No ${kind.name} categories yet.'),
          ),
        for (final category in categories)
          ListTile(
            key: ValueKey('category-${category.id}'),
            contentPadding: const EdgeInsets.symmetric(horizontal: 4),
            title: Text(category.name),
            subtitle: Text(
              '${usageOf(category)} '
              '${usageOf(category) == 1 ? 'movement' : 'movements'}',
              style: muted,
            ),
            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                IconButton(
                  key: ValueKey('category-rename-${category.id}'),
                  onPressed: () => onRename(category),
                  icon: const Icon(Pixel.edit),
                  tooltip: 'Rename category',
                ),
                IconButton(
                  key: ValueKey('category-delete-${category.id}'),
                  onPressed: () => onDelete(category),
                  icon: Icon(Pixel.trash, color: theme.colorScheme.error),
                  tooltip: 'Delete category',
                ),
              ],
            ),
          ),
      ],
    );
  }
}
