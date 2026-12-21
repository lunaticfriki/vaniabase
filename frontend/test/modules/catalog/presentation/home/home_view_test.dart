import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:frontend/modules/catalog/presentation/home/home_view.dart';
import 'package:frontend/modules/catalog/presentation/item_card_view.dart';
import 'package:frontend/shared/layout/item_view_mode_toggle.dart';
import 'package:frontend/shared/layout/responsive_item_grid.dart';

import '../../application/item/item_read_model_mother.dart';

void main() {
  final items = ItemReadModelMother.list(10);

  Future<void> pumpAt(
    WidgetTester tester,
    Size size, {
    List<Widget> extraSections = const [Text('Latest notes')],
  }) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: HomeView(
            items: items,
            onItemTap: (_) {},
            extraSections: extraSections,
          ),
        ),
      ),
    );
  }

  group('HomeView', () {
    testWidgets('desktop shows a single row with only the items that fit', (
      tester,
    ) async {
      await pumpAt(tester, const Size(800, 900));

      final fit = ResponsiveItemGrid.columnsThatFit(
        availableWidth: 800 - 32,
        minItemWidth: 150,
        maxColumns: items.length,
      );
      final cards = find.byType(ItemCardView);
      expect(cards, findsNWidgets(fit));
      final tops = {
        for (final element in cards.evaluate())
          tester.getTopLeft(find.byWidget(element.widget)).dy,
      };
      expect(tops, hasLength(1), reason: 'every card is on the same row');
      expect(find.byType(ItemViewModeToggle), findsNothing);
    });

    testWidgets('mobile always shows the grid with every item, no toggle', (
      tester,
    ) async {
      await pumpAt(tester, const Size(375, 2000));

      expect(find.byType(ItemCardView), findsNWidgets(items.length));
      expect(find.byType(ItemViewModeToggle), findsNothing);
      final card = tester.widget<ItemCardView>(find.byType(ItemCardView).first);
      expect(card.showDetails, isFalse, reason: 'dense image-only grid');
    });

    for (final size in const [
      Size(1600, 900),
      Size(800, 900),
      Size(375, 2000),
    ]) {
      testWidgets(
        'titles and items share the same left edge at ${size.width}px',
        (tester) async {
          await pumpAt(tester, size);

          final itemsTitle = tester.getTopLeft(find.text('Latest items')).dx;
          expect(tester.getTopLeft(find.text('Latest notes')).dx, itemsTitle);
          expect(
            tester.getTopLeft(find.byType(ItemCardView).first).dx,
            moreOrLessEquals(itemsTitle, epsilon: 24),
          );
        },
      );
    }

    testWidgets('renders extra sections below the items', (tester) async {
      await pumpAt(tester, const Size(800, 900));

      expect(find.text('Latest notes'), findsOneWidget);
      expect(find.text('Latest items'), findsOneWidget);
      expect(
        tester.getTopLeft(find.text('Latest notes')).dy,
        greaterThan(tester.getTopLeft(find.byType(ItemCardView).first).dy),
      );
    });

    testWidgets('desktop puts the extra sections side by side', (tester) async {
      await pumpAt(
        tester,
        const Size(1200, 900),
        extraSections: const [Text('Tasks to do'), Text('Latest notes')],
      );

      final tasks = tester.getTopLeft(find.text('Tasks to do'));
      final notes = tester.getTopLeft(find.text('Latest notes'));
      expect(tasks.dy, notes.dy);
      expect(tasks.dx, lessThan(notes.dx));
    });

    testWidgets('desktop wraps sections that do not fit in one row', (
      tester,
    ) async {
      const sections = [
        Text('Tasks to do'),
        Text('Kakebo'),
        Text('Latest notes'),
      ];

      await pumpAt(tester, const Size(1200, 900), extraSections: sections);
      final wideTops = {
        for (final title in ['Tasks to do', 'Kakebo', 'Latest notes'])
          tester.getTopLeft(find.text(title)).dy,
      };
      expect(wideTops, hasLength(1));

      await pumpAt(tester, const Size(800, 1400), extraSections: sections);
      final tasks = tester.getTopLeft(find.text('Tasks to do'));
      final kakebo = tester.getTopLeft(find.text('Kakebo'));
      final notes = tester.getTopLeft(find.text('Latest notes'));
      expect(kakebo.dy, tasks.dy);
      expect(kakebo.dx, greaterThan(tasks.dx));
      expect(notes.dy, greaterThan(tasks.dy));
      expect(notes.dx, tasks.dx);
    });

    testWidgets('mobile stacks the extra sections', (tester) async {
      await pumpAt(
        tester,
        const Size(400, 2400),
        extraSections: const [Text('Tasks to do'), Text('Latest notes')],
      );

      expect(
        tester.getTopLeft(find.text('Tasks to do')).dy,
        lessThan(tester.getTopLeft(find.text('Latest notes')).dy),
      );
    });
  });
}
