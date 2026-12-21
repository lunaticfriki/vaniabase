import 'package:core/modules/kakebo/domain/services/kakebo_ledger.dart';
import 'package:core/modules/kakebo/domain/value_objects/calendar_day.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:frontend/modules/kakebo/application/account/bank_account_read_model.dart';
import 'package:frontend/modules/kakebo/presentation/summary/kakebo_summary_view.dart';

import '../../application/kakebo_read_model_mother.dart';

void main() {
  Widget buildApp({
    List<BankAccountReadModel> accounts = const [],
    Map<String, int> balances = const {},
    int totalCents = 0,
    KakeboFlow monthFlow = const KakeboFlow(),
    VoidCallback? onSeeAll,
  }) {
    return MaterialApp(
      home: Scaffold(
        body: KakeboSummaryView(
          accounts: accounts,
          balances: balances,
          totalCents: totalCents,
          monthFlow: monthFlow,
          today: CalendarDay.of(2026, 12, 21),
          onSeeAll: onSeeAll ?? () {},
        ),
      ),
    );
  }

  group('KakeboSummaryView', () {
    testWidgets('shows the balance, the month and each account', (
      tester,
    ) async {
      await tester.pumpWidget(
        buildApp(
          accounts: [
            KakeboReadModelMother.account(id: 'a', name: 'Checking'),
            KakeboReadModelMother.account(id: 'b', name: 'Savings'),
          ],
          balances: const {'a': 120050, 'b': 3000},
          totalCents: 123050,
          monthFlow: const KakeboFlow(incomeCents: 4000, expenseCents: 2500),
        ),
      );

      expect(find.text(kakeboSummaryTitle), findsOneWidget);
      expect(find.text('1.230,50 €'), findsOneWidget);
      expect(find.text('December'), findsOneWidget);
      expect(find.text('+40,00 €'), findsOneWidget);
      expect(find.text('−25,00 €'), findsOneWidget);
      expect(find.text('+15,00 €'), findsOneWidget);
      expect(find.text('Checking'), findsOneWidget);
      expect(find.text('1.200,50 €'), findsOneWidget);
      expect(find.text('Savings'), findsOneWidget);
      expect(find.text('30,00 €'), findsOneWidget);
    });

    testWidgets('says so when there are no accounts', (tester) async {
      await tester.pumpWidget(buildApp());

      expect(find.text('No accounts yet.'), findsOneWidget);
    });

    testWidgets('See all opens the kakebo', (tester) async {
      var opened = false;
      await tester.pumpWidget(buildApp(onSeeAll: () => opened = true));

      await tester.tap(find.text('See all'));

      expect(opened, isTrue);
    });
  });
}
