import 'package:core/modules/kakebo/domain/value_objects/category_kind.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:frontend/modules/kakebo/application/account/accounts_state_service.dart';
import 'package:frontend/modules/kakebo/presentation/accounts/accounts_view.dart';
import 'package:frontend/modules/kakebo/presentation/categories/categories_view.dart';

import '../application/kakebo_read_model_mother.dart';

void main() {
  Widget app(Widget child) => MaterialApp(home: Scaffold(body: child));

  group('AccountsView', () {
    testWidgets('lists accounts with balances and the total', (tester) async {
      String? edited;
      String? deleted;
      var created = false;
      await tester.pumpWidget(
        app(
          AccountsView(
            accounts: [
              AccountSummary(
                account: KakeboReadModelMother.account(openingCents: 1000),
                balanceCents: 123456,
                movementCount: 3,
              ),
              AccountSummary(
                account: KakeboReadModelMother.account(id: 'b', name: 'Cash'),
                balanceCents: -500,
                movementCount: 1,
              ),
            ],
            totalCents: 122956,
            onNewAccount: () => created = true,
            onEdit: (summary) => edited = summary.account.id,
            onDelete: (summary) => deleted = summary.account.id,
            onOpenCalendar: () {},
          ),
        ),
      );

      expect(find.text('Checking'), findsOneWidget);
      expect(find.text('1.234,56 €'), findsOneWidget);
      expect(find.text('Opening 10,00 € · 3 movements'), findsOneWidget);
      expect(find.text('Opening 0,00 € · 1 movement'), findsOneWidget);
      expect(find.text('1.229,56 €'), findsOneWidget);
      await tester.tap(find.byKey(const ValueKey('account-edit-a')));
      await tester.tap(find.byKey(const ValueKey('account-delete-b')));
      await tester.tap(find.byKey(const ValueKey('accounts-new')));
      expect((edited, deleted, created), ('a', 'b', true));
    });
  });

  group('CategoriesView', () {
    testWidgets('splits categories by kind with their use', (tester) async {
      CategoryKind? newKind;
      String? renamed;
      await tester.pumpWidget(
        app(
          CategoriesView(
            income: [
              KakeboReadModelMother.category(
                id: 'pay',
                name: 'Salary',
                kind: CategoryKind.income,
              ),
            ],
            expense: const [],
            usageOf: (category) => 4,
            onNewCategory: (kind) => newKind = kind,
            onRename: (category) => renamed = category.id,
            onDelete: (_) {},
          ),
        ),
      );

      expect(find.text('No expense categories yet.'), findsOneWidget);
      expect(find.text('Salary'), findsOneWidget);
      expect(find.text('4 movements'), findsOneWidget);
      await tester.tap(find.byKey(const ValueKey('categories-new-expense')));
      await tester.tap(find.byKey(const ValueKey('category-rename-pay')));
      expect((newKind, renamed), (CategoryKind.expense, 'pay'));
    });
  });
}
