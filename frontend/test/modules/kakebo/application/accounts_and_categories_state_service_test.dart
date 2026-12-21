import 'package:core/modules/kakebo/domain/value_objects/account_color.dart';
import 'package:core/modules/kakebo/domain/value_objects/account_name.dart';
import 'package:core/modules/kakebo/domain/value_objects/calendar_day.dart';
import 'package:core/modules/kakebo/domain/value_objects/category_kind.dart';
import 'package:core/modules/kakebo/domain/value_objects/category_name.dart';
import 'package:core/modules/kakebo/domain/value_objects/movement_kind.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:frontend/modules/kakebo/application/account/accounts_state_service.dart';
import 'package:frontend/modules/kakebo/application/category/categories_state_service.dart';
import 'package:mocktail/mocktail.dart';

import 'kakebo_fakes.dart';
import 'kakebo_read_model_mother.dart';

void main() {
  late MockBankAccountReadService accountReads;
  late MockBankAccountWriteService accountWrites;
  late MockMovementCategoryReadService categoryReads;
  late MockMovementCategoryWriteService categoryWrites;
  late MockMovementReadService movementReads;

  setUpAll(() {
    registerFallbackValue(AccountColor.blue);
    registerFallbackValue(CategoryKind.expense);
  });

  setUp(() {
    accountReads = MockBankAccountReadService();
    accountWrites = MockBankAccountWriteService();
    categoryReads = MockMovementCategoryReadService();
    categoryWrites = MockMovementCategoryWriteService();
    movementReads = MockMovementReadService();
    when(() => accountReads.watchAccounts()).thenAnswer(
      (_) => Stream.value([
        KakeboReadModelMother.account(openingCents: 10000),
        KakeboReadModelMother.account(
          id: 'b',
          color: AccountColor.magenta,
          createdAt: DateTime(2026, 3, 1),
        ),
      ]),
    );
    when(() => categoryReads.watchCategories()).thenAnswer(
      (_) => Stream.value([
        KakeboReadModelMother.category(),
        KakeboReadModelMother.category(
          id: 'pay',
          name: 'Salary',
          kind: CategoryKind.income,
        ),
      ]),
    );
    when(() => movementReads.watchMovements()).thenAnswer(
      (_) => Stream.value([
        KakeboReadModelMother.movement(id: '1', cents: 2000, categoryId: 'cat'),
        KakeboReadModelMother.movement(
          id: '2',
          kind: MovementKind.transfer,
          toAccountId: 'b',
          cents: 500,
        ),
        KakeboReadModelMother.movement(
          id: '3',
          cents: 99999,
          day: CalendarDay.of(2027, 1, 1),
          categoryId: 'cat',
        ),
      ]),
    );
    when(
      () => accountWrites.createAccount(
        name: any(named: 'name'),
        color: any(named: 'color'),
        openingBalanceCents: any(named: 'openingBalanceCents'),
      ),
    ).thenAnswer((_) async => 'new');
    when(
      () => categoryWrites.createCategory(
        name: any(named: 'name'),
        kind: any(named: 'kind'),
      ),
    ).thenAnswer((_) async => 'new');
  });

  group('AccountsStateService', () {
    Future<AccountsStateService> loaded() async {
      final service = AccountsStateService(
        accountReads,
        movementReads,
        accountWrites,
        today: CalendarDay.of(2026, 12, 31),
      );
      addTearDown(service.close);
      await pumpEventQueue();
      return service;
    }

    test('sums balances as of today, with movement counts', () async {
      final state = (await loaded()).state as AccountsLoaded;

      expect(state.accounts.map((s) => s.balanceCents), [7500, 500]);
      expect(state.accounts.map((s) => s.movementCount), [3, 1]);
      expect(state.totalCents, 8000);
      expect(state.usedColors, {AccountColor.blue, AccountColor.magenta});
    });

    test('create validates with the domain before writing', () async {
      final service = await loaded();

      await service.create(
        name: ' Cash ',
        color: AccountColor.orange,
        openingBalance: '-12,5',
      );

      verify(
        () => accountWrites.createAccount(
          name: 'Cash',
          color: AccountColor.orange,
          openingBalanceCents: -1250,
        ),
      ).called(1);
      await expectLater(
        service.create(name: '', color: AccountColor.blue, openingBalance: ''),
        throwsA(isA<InvalidAccountNameError>()),
      );
    });
  });

  group('CategoriesStateService', () {
    Future<CategoriesStateService> loaded() async {
      final service = CategoriesStateService(
        categoryReads,
        movementReads,
        categoryWrites,
      );
      addTearDown(service.close);
      await pumpEventQueue();
      return service;
    }

    test('splits categories by kind and counts their use', () async {
      final state = (await loaded()).state as CategoriesLoaded;

      expect(state.expense.map((c) => c.id), ['cat']);
      expect(state.income.map((c) => c.id), ['pay']);
      expect(state.usageOf(state.expense.single), 2);
      expect(state.usageOf(state.income.single), 0);
    });

    test('create validates the name', () async {
      final service = await loaded();

      await service.create(name: ' Rent ', kind: CategoryKind.expense);

      verify(
        () => categoryWrites.createCategory(
          name: 'Rent',
          kind: CategoryKind.expense,
        ),
      ).called(1);
      await expectLater(
        service.create(name: ' ', kind: CategoryKind.income),
        throwsA(isA<InvalidCategoryNameError>()),
      );
    });
  });
}
