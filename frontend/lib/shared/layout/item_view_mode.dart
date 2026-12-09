import 'package:core/shared/pagination/page_request.dart';
import 'package:flutter/widgets.dart';
import 'package:frontend/shared/layout/responsive_item_grid.dart';

enum ItemViewMode { list, twoColumns, grid }

const itemViewModeWideBreakpoint = 640.0;

const _gridMobileTargetColumns = 4;
const _gridMobileMinItemWidth = 80.0;
const _gridMobileMaxItemWidth = 130.0;

const itemViewModeGridMobilePageSize = 20;

const itemViewModeGridDesktopMinItemWidth = 140.0;
const itemViewModeGridDesktopMaxItemWidth = 220.0;
const itemViewModeGridDesktopRows = 4;
const _unlimitedColumns = 100;

extension ItemViewModeLayout on ItemViewMode {
  int targetColumns(bool isWide) => switch (this) {
    ItemViewMode.list => 1,
    ItemViewMode.twoColumns => 2,
    ItemViewMode.grid => isWide ? _unlimitedColumns : _gridMobileTargetColumns,
  };

  double minItemWidth(bool isWide) {
    if (this != ItemViewMode.grid) return 140;
    return isWide
        ? itemViewModeGridDesktopMinItemWidth
        : _gridMobileMinItemWidth;
  }

  double maxItemWidth(bool isWide) => switch (this) {
    ItemViewMode.list => 480,
    ItemViewMode.twoColumns => 220,
    ItemViewMode.grid =>
      isWide ? itemViewModeGridDesktopMaxItemWidth : _gridMobileMaxItemWidth,
  };

  bool showDetails(bool isWide) => isWide || this != ItemViewMode.grid;
}

int itemViewModeGridAwarePageSize(BuildContext context, ItemViewMode mode) {
  final isWide = MediaQuery.sizeOf(context).width >= itemViewModeWideBreakpoint;
  final effectiveMode = isWide ? ItemViewMode.grid : mode;
  if (effectiveMode != ItemViewMode.grid) return PageRequest.defaultPageSize;
  if (!isWide) return itemViewModeGridMobilePageSize;

  final availableWidth = MediaQuery.sizeOf(context).width - 32;
  final columns = ResponsiveItemGrid.columnsThatFit(
    availableWidth: availableWidth,
    minItemWidth: itemViewModeGridDesktopMinItemWidth,
  );
  return columns * itemViewModeGridDesktopRows;
}

const itemViewModeDesktopMaxRows = 3;
const itemViewModeDesktopFitMinItemWidth = 90.0;
const _cardImageAspectRatio = 3 / 4;
const _gridSpacing = 12.0;

class DesktopItemGridLayout {
  const DesktopItemGridLayout({
    required this.columns,
    required this.rows,
    required this.itemWidth,
  });

  final int columns;
  final int rows;
  final double itemWidth;

  int get pageSize => columns * rows;
}

DesktopItemGridLayout desktopItemGridLayout({
  required double availableWidth,
  required double availableHeight,
  required double cardChromeHeight,
}) {
  var rows = itemViewModeDesktopMaxRows;
  var itemWidth = 0.0;
  while (true) {
    final rowHeight = (availableHeight - _gridSpacing * (rows - 1)) / rows;
    final imageHeight = rowHeight - cardChromeHeight;
    itemWidth = imageHeight * _cardImageAspectRatio;
    if (itemWidth >= itemViewModeDesktopFitMinItemWidth || rows == 1) break;
    rows--;
  }
  final widthCap = availableWidth < itemViewModeGridDesktopMaxItemWidth
      ? availableWidth
      : itemViewModeGridDesktopMaxItemWidth;
  final clampedWidth = itemWidth.clamp(1.0, widthCap).toDouble();
  final columns = ResponsiveItemGrid.columnsThatFit(
    availableWidth: availableWidth,
    minItemWidth: clampedWidth,
  );
  return DesktopItemGridLayout(
    columns: columns,
    rows: rows,
    itemWidth: clampedWidth,
  );
}
