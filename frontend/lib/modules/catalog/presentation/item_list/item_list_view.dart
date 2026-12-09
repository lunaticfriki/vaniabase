import 'package:core/shared/pagination/page_result.dart';
import 'package:flutter/material.dart';
import 'package:frontend/modules/catalog/application/item/item_read_model.dart';
import 'package:frontend/modules/catalog/application/item/item_sort_option.dart';
import 'package:frontend/modules/catalog/presentation/item_card_view.dart';
import 'package:frontend/shared/layout/app_footer_view.dart';
import 'package:frontend/shared/layout/item_view_mode.dart';
import 'package:frontend/shared/layout/item_view_mode_toggle.dart';
import 'package:frontend/shared/layout/responsive_item_grid.dart';
import 'package:frontend/shared/pagination/pagination_control_view.dart';
import 'package:frontend/shared/pagination/swipe_page_detector.dart';
import 'package:pixelarticons/pixel.dart';

class ItemListView extends StatelessWidget {
  const ItemListView({
    required this.title,
    required this.result,
    required this.onPrevious,
    required this.onNext,
    required this.onPageChanged,
    required this.onItemTap,
    required this.viewMode,
    required this.onViewModeChanged,
    this.sortOption,
    this.onSortChanged,
    this.onExport,
    this.onPageSizeChanged,
    super.key,
  });

  final String title;
  final PageResult<ItemReadModel> result;
  final ItemSortOption? sortOption;
  final ValueChanged<ItemSortOption>? onSortChanged;
  final VoidCallback? onExport;
  final VoidCallback onPrevious;
  final VoidCallback onNext;
  final ValueChanged<int> onPageChanged;
  final void Function(ItemReadModel item) onItemTap;
  final ItemViewMode viewMode;
  final ValueChanged<ItemViewMode> onViewModeChanged;
  final ValueChanged<int>? onPageSizeChanged;

  static const _desktopGridSlack = 4.0;

  @override
  Widget build(BuildContext context) {
    final isWide =
        MediaQuery.sizeOf(context).width >= itemViewModeWideBreakpoint;
    final effectiveMode = isWide ? ItemViewMode.grid : viewMode;

    return Padding(
      padding: EdgeInsets.fromLTRB(16, 16, 16, isWide ? 0 : 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Text(
                  title,
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    color: Theme.of(context).colorScheme.primary,
                  ),
                ),
              ),
              if (onExport != null)
                IconButton(
                  tooltip: 'Export',
                  icon: const Icon(Pixel.download),
                  onPressed: onExport,
                ),
              if (sortOption != null && onSortChanged != null)
                PopupMenuButton<ItemSortOption>(
                  tooltip: 'Sort',
                  initialValue: sortOption,
                  onSelected: onSortChanged,
                  icon: const Icon(Pixel.sort),
                  itemBuilder: (context) => [
                    for (final option in ItemSortOption.values)
                      PopupMenuItem<ItemSortOption>(
                        value: option,
                        child: Row(
                          children: [
                            Expanded(
                              child: Text(itemSortOptionLabels[option]!),
                            ),
                            if (option == sortOption)
                              const Icon(Pixel.check, size: 18),
                          ],
                        ),
                      ),
                  ],
                ),
              if (!isWide)
                ItemViewModeToggle(
                  mode: viewMode,
                  onChanged: onViewModeChanged,
                ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            '${result.totalItems} item${result.totalItems == 1 ? '' : 's'}',
            style: Theme.of(context).textTheme.bodySmall,
          ),
          const SizedBox(height: 12),
          Expanded(
            child: SwipePageDetector(
              onSwipeNext: result.hasNextPage ? onNext : null,
              onSwipePrevious: result.hasPreviousPage ? onPrevious : null,
              child: isWide
                  ? _desktopGrid(context)
                  : _scrollableGrid(effectiveMode, isWide),
            ),
          ),
          if (isWide) ...[
            const SizedBox(height: 8),
            Visibility.maintain(
              visible: result.totalPages > 1,
              child: _pagination(),
            ),
            const AppFooterView(),
          ] else if (result.totalPages > 1) ...[
            const SizedBox(height: 12),
            _pagination(),
          ],
        ],
      ),
    );
  }

  Widget _pagination() {
    return PaginationControlView(
      page: result.page,
      totalPages: result.totalPages < 1 ? 1 : result.totalPages,
      hasPreviousPage: result.hasPreviousPage,
      hasNextPage: result.hasNextPage,
      onPrevious: onPrevious,
      onNext: onNext,
      onPageChanged: onPageChanged,
    );
  }

  Widget _emptyMessage() {
    return const Padding(
      padding: EdgeInsets.symmetric(vertical: 32),
      child: Center(child: Text('No items yet.')),
    );
  }

  Widget _scrollableGrid(ItemViewMode effectiveMode, bool isWide) {
    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          result.items.isEmpty
              ? _emptyMessage()
              : ResponsiveItemGrid<ItemReadModel>(
                  items: result.items,
                  keyBuilder: (item) => ValueKey(item.id),
                  targetColumns: effectiveMode.targetColumns(isWide),
                  minItemWidth: effectiveMode.minItemWidth(isWide),
                  maxItemWidth: effectiveMode.maxItemWidth(isWide),
                  itemBuilder: (context, item) => ItemCardView(
                    item: item,
                    onTap: () => onItemTap(item),
                    showDetails: effectiveMode.showDetails(isWide),
                  ),
                ),
          const SizedBox(height: 24),
          const AppFooterView(),
        ],
      ),
    );
  }

  Widget _desktopGrid(BuildContext context) {
    final cardChromeHeight = ItemCardView.chromeHeight(context);
    return LayoutBuilder(
      builder: (context, constraints) {
        final layout = desktopItemGridLayout(
          availableWidth: constraints.maxWidth,
          availableHeight: constraints.maxHeight - _desktopGridSlack,
          cardChromeHeight: cardChromeHeight,
        );
        _reportPageSize(layout.pageSize);
        if (result.items.isEmpty) return _emptyMessage();
        return ClipRect(
          child: ResponsiveItemGrid<ItemReadModel>(
            items: result.items.take(layout.pageSize).toList(),
            keyBuilder: (item) => ValueKey(item.id),
            targetColumns: layout.columns,
            horizontalPadding:
                MediaQuery.sizeOf(context).width - constraints.maxWidth,
            minItemWidth: layout.itemWidth,
            maxItemWidth: layout.itemWidth,
            itemBuilder: (context, item) =>
                ItemCardView(item: item, onTap: () => onItemTap(item)),
          ),
        );
      },
    );
  }

  void _reportPageSize(int pageSize) {
    final callback = onPageSizeChanged;
    if (callback == null || pageSize == result.pageSize) return;
    WidgetsBinding.instance.addPostFrameCallback((_) => callback(pageSize));
  }
}
