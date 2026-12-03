import 'package:flutter/material.dart';
import 'package:frontend/modules/catalog/application/item/item_read_model.dart';
import 'package:frontend/modules/catalog/presentation/item_card_view.dart';
import 'package:frontend/shared/layout/app_footer_view.dart';
import 'package:frontend/shared/layout/item_view_mode.dart';
import 'package:frontend/shared/layout/responsive_item_grid.dart';

/// Home is a preview page: "Latest items" stays compact so the sections
/// below it (e.g. latest notes) are visible without much scrolling.
/// - Desktop: a single row of small cards, as many as fit the window.
/// - Mobile: always the dense image-only grid (no view-mode toggle).
class HomeView extends StatelessWidget {
  const HomeView({
    required this.items,
    required this.onItemTap,
    this.extraSections = const [],
    super.key,
  });

  final List<ItemReadModel> items;
  final void Function(ItemReadModel item) onItemTap;

  /// Extra sections (e.g. other modules' previews) rendered below the grid.
  final List<Widget> extraSections;

  static const _gutter = 16.0;
  static const _spacing = 12.0;
  static const _desktopRowMinItemWidth = 110.0;
  static const _desktopRowMaxItemWidth = 140.0;

  /// Every home section (titles, items, extra sections) shares this centred
  /// column, so all titles start at the same x.
  static const contentMaxWidth = 1100.0;

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    final isWide = width >= itemViewModeWideBreakpoint;
    final contentWidth = (width - _gutter * 2).clamp(0.0, contentMaxWidth);

    return CustomScrollView(
      slivers: [
        _section(
          top: _gutter,
          child: Text(
            'Latest items',
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
              color: Theme.of(context).colorScheme.primary,
            ),
          ),
        ),
        _section(
          top: _gutter,
          bottom: _gutter,
          child: items.isEmpty
              ? const Text('No items yet.')
              : isWide
              ? _desktopRow(contentWidth)
              : _mobileGrid(width, contentWidth),
        ),
        for (final section in extraSections)
          _section(top: 8, bottom: _gutter, child: section),
        const SliverToBoxAdapter(child: AppFooterView()),
      ],
    );
  }

  Widget _section({required Widget child, double top = 0, double bottom = 0}) {
    return SliverPadding(
      padding: EdgeInsets.fromLTRB(_gutter, top, _gutter, bottom),
      sliver: SliverToBoxAdapter(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: contentMaxWidth),
            child: SizedBox(width: double.infinity, child: child),
          ),
        ),
      ),
    );
  }

  /// Only as many items as fit in one row, left-aligned under the title.
  Widget _desktopRow(double contentWidth) {
    final columns = ResponsiveItemGrid.columnsThatFit(
      availableWidth: contentWidth,
      minItemWidth: _desktopRowMinItemWidth,
      maxColumns: items.length,
    );
    final itemWidth = ((contentWidth - _spacing * (columns - 1)) / columns)
        .clamp(_desktopRowMinItemWidth, _desktopRowMaxItemWidth);
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (final (index, item) in items.take(columns).indexed) ...[
          if (index > 0) const SizedBox(width: _spacing),
          SizedBox(
            key: ValueKey(item.id),
            width: itemWidth,
            child: ItemCardView(item: item, onTap: () => onItemTap(item)),
          ),
        ],
      ],
    );
  }

  Widget _mobileGrid(double width, double contentWidth) {
    const mode = ItemViewMode.grid;
    return ResponsiveItemGrid<ItemReadModel>(
      items: items,
      keyBuilder: (item) => ValueKey(item.id),
      targetColumns: mode.targetColumns(false),
      horizontalPadding: width - contentWidth,
      minItemWidth: mode.minItemWidth(false),
      maxItemWidth: mode.maxItemWidth(false),
      itemBuilder: (context, item) => ItemCardView(
        item: item,
        onTap: () => onItemTap(item),
        showDetails: mode.showDetails(false),
      ),
    );
  }
}
