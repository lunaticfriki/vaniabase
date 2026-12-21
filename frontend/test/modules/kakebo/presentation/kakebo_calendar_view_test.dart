import 'package:core/modules/kakebo/domain/value_objects/calendar_day.dart';
import 'package:core/modules/kakebo/domain/value_objects/kakebo_period.dart';
import 'package:core/modules/kakebo/domain/value_objects/movement_kind.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:frontend/modules/kakebo/application/account/bank_account_read_model.dart';
import 'package:frontend/modules/kakebo/application/calendar/kakebo_calendar_state_service.dart';
import 'package:frontend/modules/kakebo/application/ledger/build_kakebo_ledger_util.dart';
import 'package:frontend/modules/kakebo/application/movement/group_movements_by_day_util.dart';
import 'package:frontend/modules/kakebo/application/movement/movement_read_model.dart';
import 'package:frontend/modules/kakebo/presentation/calendar/kakebo_calendar_view.dart';

import '../application/kakebo_read_model_mother.dart';

void main() {
  final today = CalendarDay.of(2026, 12, 21);
  final defaultAccounts = [
    KakeboReadModelMother.account(openingCents: 10000),
    KakeboReadModelMother.account(
      id: 'b',
      name: 'Savings',
      openingCents: 50000,
    ),
  ];
  final defaultMovements = [
    KakeboReadModelMother.movement(id: 'm1', cents: 2500, concept: 'Bread'),
    KakeboReadModelMother.movement(
      id: 'm2',
      kind: MovementKind.income,
      cents: 100000,
      accountId: 'b',
      categoryId: 'pay',
    ),
  ];

  KakeboCalendarLoaded data({
    KakeboView view = KakeboView.month,
    CalendarDay? anchor,
    List<BankAccountReadModel>? accounts,
    List<MovementReadModel>? movements,
    Set<String> hidden = const {},
  }) {
    final accountList = accounts ?? defaultAccounts;
    final movementList = movements ?? defaultMovements;
    return KakeboCalendarLoaded(
      accounts: accountList,
      ledger: buildKakeboLedgerUtil(
        accounts: accountList,
        movements: movementList,
      ),
      movementsByDay: groupMovementsByDayUtil(movementList),
      categories: {
        'pay': KakeboReadModelMother.category(id: 'pay', name: 'Salary'),
      },
      period: KakeboPeriod(view, anchor ?? today),
      today: today,
      hiddenAccountIds: hidden,
    );
  }

  Future<void> pump(
    WidgetTester tester,
    KakeboCalendarLoaded data, {
    Size size = const Size(1280, 1600),
    ValueChanged<CalendarDay>? onDayTap,
    ValueChanged<CalendarDay>? onMonthTap,
    ValueChanged<String>? onToggleAccount,
    ValueChanged<MovementReadModel>? onMovementTap,
    ValueChanged<KakeboView>? onViewChanged,
    VoidCallback? onManageAccounts,
  }) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: KakeboCalendarView(
            data: data,
            onViewChanged: onViewChanged ?? (_) {},
            onPrevious: () {},
            onNext: () {},
            onToday: () {},
            onDayTap: onDayTap ?? (_) {},
            onMonthTap: onMonthTap ?? (_) {},
            onToggleAccount: onToggleAccount ?? (_) {},
            onMovementTap: onMovementTap ?? (_) {},
            onNewMovement: () {},
            onManageAccounts: onManageAccounts ?? () {},
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  group('KakeboCalendarView', () {
    testWidgets('asks for an account when there are none', (tester) async {
      var managed = false;
      await pump(
        tester,
        data(accounts: [], movements: []),
        onManageAccounts: () => managed = true,
      );

      expect(find.text('No accounts yet'), findsOneWidget);
      await tester.tap(find.byKey(const ValueKey('kakebo-add-first-account')));
      expect(managed, isTrue);
    });

    testWidgets('month: each day shows its total, incomes and expenses', (
      tester,
    ) async {
      DateTime? tapped;
      await pump(
        tester,
        data(),
        onDayTap: (day) => tapped = DateTime(day.year, day.month, day.day),
      );

      expect(find.text('December 2026'), findsOneWidget);
      final cell = find.byKey(const ValueKey('kakebo-day-2026-12-21'));
      expect(
        find.descendant(of: cell, matching: find.text('1.575,00 €')),
        findsOneWidget,
      );
      expect(
        find.descendant(of: cell, matching: find.text('+1.000,00 €')),
        findsOneWidget,
      );
      expect(
        find.descendant(of: cell, matching: find.text('\u221225,00 €')),
        findsOneWidget,
      );
      expect(
        find.descendant(
          of: find.byKey(const ValueKey('kakebo-day-2026-12-20')),
          matching: find.text('600,00 €'),
        ),
        findsOneWidget,
      );
      await tester.tap(cell);
      expect(tapped, DateTime(2026, 12, 21));
    });

    testWidgets('the legend shows each account and the visible total', (
      tester,
    ) async {
      String? toggled;
      await pump(
        tester,
        data(hidden: {'b'}),
        onToggleAccount: (id) => toggled = id,
      );

      expect(
        find.descendant(
          of: find.byKey(const ValueKey('kakebo-legend-total')),
          matching: find.text('Total 75,00 €'),
        ),
        findsOneWidget,
      );
      expect(
        find.descendant(
          of: find.byKey(const ValueKey('kakebo-day-2026-12-21')),
          matching: find.text('75,00 €'),
        ),
        findsOneWidget,
      );
      await tester.tap(find.byKey(const ValueKey('kakebo-legend-b')));
      expect(toggled, 'b');
    });

    testWidgets('the summary sums the period', (tester) async {
      await pump(tester, data());

      final summary = find.byKey(const ValueKey('kakebo-period-summary'));
      for (final text in [
        '600,00 €',
        '+1.000,00 €',
        '\u221225,00 €',
        '+975,00 €',
        '1.575,00 €',
      ]) {
        expect(
          find.descendant(of: summary, matching: find.text(text)),
          findsOneWidget,
          reason: text,
        );
      }
    });

    testWidgets('day: lists the movements, tappable', (tester) async {
      MovementReadModel? opened;
      await pump(
        tester,
        data(view: KakeboView.day),
        onMovementTap: (movement) => opened = movement,
      );

      expect(
        tester
            .widget<Text>(find.byKey(const ValueKey('kakebo-period-title')))
            .data,
        'Monday, 21 December 2026',
      );
      expect(find.text('Bread'), findsOneWidget);
      expect(find.text('Salary'), findsOneWidget);
      await tester.tap(find.byKey(const ValueKey('movement-m1')));
      expect(opened?.id, 'm1');
    });

    testWidgets('day: says so when nothing happened', (tester) async {
      await pump(
        tester,
        data(view: KakeboView.day, anchor: CalendarDay.of(2026, 12, 1)),
      );

      expect(find.text('No movements this day.'), findsOneWidget);
    });

    testWidgets('week: one row per day, tappable', (tester) async {
      CalendarDay? tapped;
      await pump(
        tester,
        data(view: KakeboView.week),
        onDayTap: (day) => tapped = day,
      );

      for (var day = 21; day <= 27; day++) {
        expect(find.byKey(ValueKey('kakebo-day-2026-12-$day')), findsOneWidget);
      }
      expect(find.text('2 movements'), findsOneWidget);
      await tester.tap(find.byKey(const ValueKey('kakebo-day-2026-12-23')));
      expect(tapped, CalendarDay.of(2026, 12, 23));
    });

    testWidgets('year: twelve months, tappable', (tester) async {
      CalendarDay? tapped;
      await pump(
        tester,
        data(view: KakeboView.year),
        onMonthTap: (day) => tapped = day,
      );

      for (var month = 1; month <= 12; month++) {
        expect(find.byKey(ValueKey('kakebo-month-$month')), findsOneWidget);
      }
      await tester.tap(find.byKey(const ValueKey('kakebo-month-3')));
      expect(tapped, CalendarDay.of(2026, 3, 1));
    });

    testWidgets('the view switch reports the chosen view', (tester) async {
      KakeboView? chosen;
      await pump(tester, data(), onViewChanged: (view) => chosen = view);

      await tester.tap(find.byKey(const ValueKey('kakebo-view-year')));
      expect(chosen, KakeboView.year);
    });

    testWidgets('the chart reads out the hovered day', (tester) async {
      await pump(tester, data());

      final readout = find.byKey(const ValueKey('kakebo-chart-readout'));
      expect(
        find.descendant(
          of: readout,
          matching: find.text('Thursday, 31 December 2026'),
        ),
        findsOneWidget,
      );
      final chart = find.byKey(const ValueKey('kakebo-chart-plot'));
      final left = tester.getTopLeft(chart);
      await tester.tapAt(left + const Offset(49, 100));
      await tester.pump();

      expect(
        find.descendant(
          of: readout,
          matching: find.text('Tuesday, 1 December 2026'),
        ),
        findsOneWidget,
      );
      expect(
        find.descendant(of: readout, matching: find.text('Total 600,00 €')),
        findsOneWidget,
      );
    });

    for (final width in [360.0, 800.0]) {
      testWidgets('lays out without overflow at ${width}px', (tester) async {
        for (final view in KakeboView.values) {
          await pump(tester, data(view: view), size: Size(width, 2400));
          expect(tester.takeException(), isNull, reason: view.name);
        }
      });
    }
  });
}
