import 'package:core/modules/kakebo/domain/value_objects/calendar_day.dart';
import 'package:core/modules/kakebo/domain/value_objects/category_kind.dart';
import 'package:core/modules/kakebo/domain/value_objects/movement_kind.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:frontend/modules/kakebo/application/movement/movement_read_model.dart';
import 'package:frontend/modules/kakebo/presentation/movement_form/movement_form_view.dart';

import '../application/kakebo_read_model_mother.dart';

class _Submitted {
  _Submitted(
    this.kind,
    this.day,
    this.amount,
    this.accountId,
    this.toAccountId,
    this.categoryId,
    this.concept,
  );

  final MovementKind kind;
  final CalendarDay day;
  final String amount;
  final String? accountId;
  final String? toAccountId;
  final String? categoryId;
  final String concept;
}

void main() {
  final accounts = [
    KakeboReadModelMother.account(),
    KakeboReadModelMother.account(id: 'b', name: 'Savings'),
  ];
  final categories = [
    KakeboReadModelMother.category(id: 'food', name: 'Food'),
    KakeboReadModelMother.category(
      id: 'pay',
      name: 'Salary',
      kind: CategoryKind.income,
    ),
  ];

  Future<List<_Submitted>> pump(
    WidgetTester tester, {
    MovementReadModel? movement,
    VoidCallback? onDelete,
  }) async {
    final submitted = <_Submitted>[];
    tester.view.physicalSize = const Size(800, 1200);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: MovementFormView(
            accounts: accounts,
            categories: categories,
            movement: movement,
            initialDay: CalendarDay.of(2026, 12, 21),
            isSubmitting: false,
            errorMessage: null,
            onBack: () {},
            onDelete: onDelete,
            pickDate:
                ({
                  required context,
                  required firstDate,
                  required lastDate,
                  initialDate,
                }) async => DateTime(2026, 12, 5),
            onSubmit:
                ({
                  required kind,
                  required day,
                  required amount,
                  required accountId,
                  toAccountId,
                  categoryId,
                  required concept,
                }) => submitted.add(
                  _Submitted(
                    kind,
                    day,
                    amount,
                    accountId,
                    toAccountId,
                    categoryId,
                    concept,
                  ),
                ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    return submitted;
  }

  group('MovementFormView', () {
    testWidgets('a new expense defaults to the first account and the day', (
      tester,
    ) async {
      final submitted = await pump(tester);

      expect(find.text('New movement'), findsOneWidget);
      expect(find.text('Monday, 21 December 2026'), findsOneWidget);
      await tester.enterText(
        find.byKey(const ValueKey('movement-form-amount')),
        '12,50',
      );
      await tester.enterText(
        find.byKey(const ValueKey('movement-form-concept')),
        'Bread',
      );
      await tester.tap(find.byKey(const ValueKey('movement-form-submit')));

      final sent = submitted.single;
      expect(sent.kind, MovementKind.expense);
      expect(sent.day, CalendarDay.of(2026, 12, 21));
      expect(sent.amount, '12,50');
      expect(sent.accountId, 'a');
      expect(sent.toAccountId, isNull);
      expect(sent.concept, 'Bread');
    });

    testWidgets('an empty amount is not submitted', (tester) async {
      final submitted = await pump(tester);

      await tester.tap(find.byKey(const ValueKey('movement-form-submit')));
      await tester.pump();

      expect(find.text('Enter an amount'), findsOneWidget);
      expect(submitted, isEmpty);
    });

    testWidgets('only categories of the chosen kind are offered', (
      tester,
    ) async {
      await pump(tester);

      await tester.tap(
        find.byKey(const ValueKey('movement-form-category-expense')),
      );
      await tester.pumpAndSettle();
      expect(find.text('Food'), findsWidgets);
      expect(find.text('Salary'), findsNothing);
      await tester.tapAt(Offset.zero);
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const ValueKey('movement-kind-income')));
      await tester.pumpAndSettle();
      await tester.tap(
        find.byKey(const ValueKey('movement-form-category-income')),
      );
      await tester.pumpAndSettle();
      expect(find.text('Salary'), findsWidgets);
      expect(find.text('Food'), findsNothing);
    });

    testWidgets('a transfer asks for both accounts and has no category', (
      tester,
    ) async {
      final submitted = await pump(tester);

      await tester.tap(find.byKey(const ValueKey('movement-kind-transfer')));
      await tester.pumpAndSettle();

      expect(find.text('From'), findsOneWidget);
      expect(find.text('To'), findsOneWidget);
      expect(find.text('Category'), findsNothing);
      await tester.enterText(
        find.byKey(const ValueKey('movement-form-amount')),
        '50',
      );
      await tester.tap(find.byKey(const ValueKey('movement-form-submit')));

      expect(submitted.single.kind, MovementKind.transfer);
      expect(submitted.single.accountId, 'a');
      expect(submitted.single.toAccountId, 'b');
      expect(submitted.single.categoryId, isNull);
    });

    testWidgets('the date picker changes the day', (tester) async {
      final submitted = await pump(tester);

      await tester.tap(find.byKey(const ValueKey('movement-form-date')));
      await tester.pumpAndSettle();
      await tester.enterText(
        find.byKey(const ValueKey('movement-form-amount')),
        '1',
      );
      await tester.tap(find.byKey(const ValueKey('movement-form-submit')));

      expect(submitted.single.day, CalendarDay.of(2026, 12, 5));
    });

    testWidgets('an existing movement is prefilled, its kind fixed', (
      tester,
    ) async {
      var deleted = false;
      final submitted = await pump(
        tester,
        movement: KakeboReadModelMother.movement(
          kind: MovementKind.income,
          cents: 250000,
          accountId: 'b',
          categoryId: 'pay',
          concept: 'December',
        ),
        onDelete: () => deleted = true,
      );

      expect(find.text('Movement'), findsOneWidget);
      expect(find.text('2500,00'), findsOneWidget);
      await tester.tap(find.byKey(const ValueKey('movement-kind-expense')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('movement-form-submit')));

      expect(submitted.single.kind, MovementKind.income);
      expect(submitted.single.accountId, 'b');
      expect(submitted.single.categoryId, 'pay');
      expect(submitted.single.concept, 'December');
      await tester.tap(find.byKey(const ValueKey('movement-form-delete')));
      expect(deleted, isTrue);
    });
  });
}
