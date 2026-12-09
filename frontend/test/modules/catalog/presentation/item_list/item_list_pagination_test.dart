import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:frontend/modules/catalog/application/item/item_list_state_service.dart';
import 'package:frontend/modules/catalog/application/item/item_read_service.dart';
import 'package:frontend/modules/catalog/presentation/item_card_view.dart';
import 'package:frontend/modules/catalog/presentation/item_list/item_list_view.dart';
import 'package:frontend/shared/layout/app_footer_view.dart';
import 'package:frontend/shared/layout/item_view_mode.dart';
import 'package:mocktail/mocktail.dart';

import '../../application/item/item_read_model_mother.dart';

class MockItemReadService extends Mock implements ItemReadService {}

void main() {
  testWidgets(
    'typing a page number in the pagination control jumps the visible items',
    (tester) async {
      tester.view.physicalSize = const Size(400, 900);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final readService = MockItemReadService();
      when(
        () =>
            readService.watchAll(category: null, format: null, completed: null),
      ).thenAnswer((_) => Stream.value(ItemReadModelMother.list(45)));
      final service = ItemListStateService(readService);
      addTearDown(service.close);

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: BlocProvider.value(
              value: service,
              child: BlocBuilder<ItemListStateService, ItemListState>(
                builder: (context, state) => state is ItemListLoaded
                    ? ItemListView(
                        title: 'Test',
                        result: state.result,
                        onPrevious: service.previousPage,
                        onNext: service.nextPage,
                        onPageChanged: service.goToPage,
                        onItemTap: (_) {},
                        viewMode: ItemViewMode.grid,
                        onViewModeChanged: (_) {},
                      )
                    : const SizedBox(),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byType(ItemCardView), findsNWidgets(10));

      await tester.enterText(find.byType(TextField), '5');
      await tester.testTextInput.receiveAction(TextInputAction.done);
      await tester.pumpAndSettle();

      expect(find.byType(ItemCardView), findsNWidgets(5));
      expect((service.state as ItemListLoaded).result.page, 5);
    },
  );

  for (final size in const [
    Size(1440, 900),
    Size(1280, 720),
    Size(1920, 1080),
  ]) {
    testWidgets(
      'desktop ${size.width.toInt()}x${size.height.toInt()} fits the page in the viewport without scrolling',
      (tester) async {
        tester.view.physicalSize = size;
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.reset);
        final readService = MockItemReadService();
        when(
          () => readService.watchAll(
            category: null,
            format: null,
            completed: null,
          ),
        ).thenAnswer((_) => Stream.value(ItemReadModelMother.list(200)));
        final service = ItemListStateService(readService);
        addTearDown(service.close);

        await tester.pumpWidget(
          MaterialApp(
            home: Scaffold(
              appBar: AppBar(title: const Text('Header')),
              body: BlocProvider.value(
                value: service,
                child: BlocBuilder<ItemListStateService, ItemListState>(
                  builder: (context, state) => state is ItemListLoaded
                      ? ItemListView(
                          title: 'Test',
                          result: state.result,
                          onPrevious: service.previousPage,
                          onNext: service.nextPage,
                          onPageChanged: service.goToPage,
                          onPageSizeChanged: service.setPageSize,
                          onItemTap: (_) {},
                          viewMode: ItemViewMode.grid,
                          onViewModeChanged: (_) {},
                        )
                      : const SizedBox(),
                ),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.byType(SingleChildScrollView), findsNothing);
        final cards = find.byType(ItemCardView);
        final pageSize = (service.state as ItemListLoaded).result.pageSize;
        expect(cards, findsNWidgets(pageSize));
        final rowTops = {
          for (final element in cards.evaluate())
            tester.getTopLeft(find.byWidget(element.widget)).dy,
        };
        expect(rowTops.length, lessThanOrEqualTo(3));
        final footerTop = tester.getTopLeft(find.byType(AppFooterView)).dy;
        for (final element in cards.evaluate()) {
          final bottom = tester.getBottomLeft(find.byWidget(element.widget)).dy;
          expect(bottom, lessThanOrEqualTo(footerTop));
        }
        expect(
          tester.getBottomLeft(find.byType(AppFooterView)).dy,
          lessThanOrEqualTo(size.height),
        );
      },
    );
  }
}
