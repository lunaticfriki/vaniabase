import 'package:flutter_test/flutter_test.dart';
import 'package:frontend/shared/layout/item_view_mode.dart';

void main() {
  group('desktopItemGridLayout', () {
    test('fits three rows when the height allows it', () {
      final layout = desktopItemGridLayout(
        availableWidth: 1200,
        availableHeight: 900,
        cardChromeHeight: 70,
      );

      expect(layout.rows, 3);
      final rowHeight = layout.itemWidth * 4 / 3 + 70;
      expect(rowHeight * 3 + 12 * 2, lessThanOrEqualTo(900));
      expect(layout.pageSize, layout.columns * 3);
    });

    test('drops rows when three would make cards too small', () {
      final layout = desktopItemGridLayout(
        availableWidth: 1200,
        availableHeight: 500,
        cardChromeHeight: 70,
      );

      expect(layout.rows, lessThan(3));
      expect(
        layout.itemWidth,
        greaterThanOrEqualTo(itemViewModeDesktopFitMinItemWidth),
      );
    });

    test('never exceeds the desktop max card width on tall screens', () {
      final layout = desktopItemGridLayout(
        availableWidth: 1200,
        availableHeight: 3000,
        cardChromeHeight: 70,
      );

      expect(layout.rows, 3);
      expect(layout.itemWidth, itemViewModeGridDesktopMaxItemWidth);
    });

    test('fills the width with as many columns as fit', () {
      final layout = desktopItemGridLayout(
        availableWidth: 1000,
        availableHeight: 900,
        cardChromeHeight: 70,
      );

      final usedWidth =
          layout.columns * layout.itemWidth + (layout.columns - 1) * 12;
      expect(usedWidth, lessThanOrEqualTo(1000));
      expect(usedWidth + layout.itemWidth + 12, greaterThan(1000));
    });
  });
}
