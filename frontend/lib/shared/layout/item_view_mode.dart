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
