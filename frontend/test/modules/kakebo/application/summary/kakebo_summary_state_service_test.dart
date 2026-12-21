import 'package:bloc_test/bloc_test.dart';
import 'package:core/modules/kakebo/domain/value_objects/calendar_day.dart';
import 'package:core/modules/kakebo/domain/value_objects/movement_kind.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:frontend/modules/kakebo/application/summary/kakebo_summary_state_service.dart';
import 'package:mocktail/mocktail.dart';

import '../kakebo_fakes.dart';
import '../kakebo_read_model_mother.dart';

void main() {
  late MockBankAccountReadService accounts;
  late MockMovementReadService movements;
  final today = CalendarDay.of(2026, 12, 21);

  setUp(() {
    accounts = MockBankAccountReadService();
    movements = MockMovementReadService();
    when(() => accounts.watchAccounts()).thenAnswer(
      (_) => Stream.value([
        KakeboReadModelMother.account(
          id: 'b',
          name: 'Savings',
          openingCents: 5000,
          createdAt: DateTime(2026, 2, 1),
        ),
        KakeboReadModelMother.account(id: 'a', openingCents: 10000),
      ]),
    );
    when(() => movements.watchMovements()).thenAnswer(
      (_) => Stream.value([
        KakeboReadModelMother.movement(id: 'm1', cents: 2500),
        KakeboReadModelMother.movement(
          id: 'm2',
          kind: MovementKind.income,
          cents: 4000,
          day: CalendarDay.of(2026, 12, 1),
        ),
        KakeboReadModelMother.movement(
          id: 'old',
          cents: 1000,
          day: CalendarDay.of(2026, 11, 30),
        ),
        KakeboReadModelMother.movement(
          id: 'future',
          cents: 700,
          day: CalendarDay.of(2026, 12, 28),
        ),
        KakeboReadModelMother.movement(
          id: 't',
          kind: MovementKind.transfer,
          cents: 300,
          toAccountId: 'b',
          day: CalendarDay.of(2026, 12, 10),
        ),
      ]),
    );
  });

  group('KakeboSummaryStateService', () {
    blocTest<KakeboSummaryStateService, KakeboSummaryState>(
      'sums balances up to today and this month’s flow so far',
      build: () => KakeboSummaryStateService(accounts, movements, today: today),
      expect: () => [
        isA<KakeboSummaryLoaded>()
            .having((s) => s.accounts.map((a) => a.id), 'accounts', ['a', 'b'])
            .having((s) => s.balances, 'balances', {'a': 10200, 'b': 5300})
            .having((s) => s.totalCents, 'total', 15500)
            .having((s) => s.monthFlow.incomeCents, 'income', 4000)
            .having((s) => s.monthFlow.expenseCents, 'expense', 2500)
            .having((s) => s.monthFlow.transferNetCents, 'transfers', 0),
      ],
    );

    blocTest<KakeboSummaryStateService, KakeboSummaryState>(
      'reports a failing stream',
      setUp: () => when(
        () => movements.watchMovements(),
      ).thenAnswer((_) => Stream.error('boom')),
      build: () => KakeboSummaryStateService(accounts, movements, today: today),
      expect: () => [
        isA<KakeboSummaryError>().having((s) => s.message, 'message', 'boom'),
      ],
    );
  });
}
