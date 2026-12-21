import 'package:core/modules/kakebo/domain/services/kakebo_ledger.dart';
import 'package:core/modules/kakebo/domain/value_objects/calendar_day.dart';
import 'package:core/modules/kakebo/domain/value_objects/movement_kind.dart';
import 'package:test/test.dart';

CalendarDay _day(int day) => CalendarDay.of(2026, 12, day);

LedgerEntry _entry(
  MovementKind kind,
  int day,
  int cents,
  String account, [
  String? to,
]) =>
    LedgerEntry(
      kind: kind,
      day: _day(day),
      amountCents: cents,
      accountKey: account,
      toAccountKey: to,
    );

void main() {
  final accounts = [
    const LedgerAccount(key: 'a', openingCents: 10000),
    const LedgerAccount(key: 'b', openingCents: 5000),
    const LedgerAccount(key: 'c', openingCents: 0),
  ];
  final all = {'a', 'b', 'c'};
  final ledger = KakeboLedger.build(
    accounts: accounts,
    entries: [
      _entry(MovementKind.expense, 10, 2500, 'a'),
      _entry(MovementKind.income, 3, 200000, 'b'),
      _entry(MovementKind.expense, 10, 500, 'a'),
      _entry(MovementKind.transfer, 12, 3000, 'b', 'c'),
      _entry(MovementKind.income, 12, 100, 'ghost'),
      _entry(MovementKind.transfer, 15, 700, 'a', 'ghost'),
    ],
  );

  group('KakeboLedger', () {
    test('a balance is the opening balance before any movement', () {
      expect(ledger.balanceOf('a', _day(1)), 10000);
      expect(ledger.balanceOf('b', _day(2)), 5000);
    });

    test('a balance accumulates every movement up to that day', () {
      expect(ledger.balanceOf('a', _day(10)), 7000);
      expect(ledger.balanceOf('a', _day(11)), 7000);
      expect(ledger.balanceOf('b', _day(3)), 205000);
      expect(ledger.balanceOf('b', _day(12)), 202000);
      expect(ledger.balanceOf('c', _day(12)), 3000);
      expect(ledger.balanceOf('a', _day(31)), 6300);
    });

    test('an unknown account has no balance and moves nothing', () {
      expect(ledger.balanceOf('ghost', _day(31)), 0);
      expect(ledger.accountKeys, all);
    });

    test('the total sums only the selected accounts', () {
      expect(ledger.totalAt(_day(12), all), 7000 + 202000 + 3000);
      expect(ledger.totalAt(_day(12), {'b'}), 202000);
      expect(ledger.balancesAt(_day(12), {'a', 'c'}), {'a': 7000, 'c': 3000});
    });

    test('a day flow has its incomes, expenses and net', () {
      final flow = ledger.flowOn(_day(10), all);

      expect(flow.incomeCents, 0);
      expect(flow.expenseCents, 3000);
      expect(flow.netCents, -3000);
      expect(ledger.flowOn(_day(9), all).isEmpty, isTrue);
    });

    test('a transfer inside the selection is invisible', () {
      final flow = ledger.flowOn(_day(12), all);

      expect(flow.transferInCents, 0);
      expect(flow.transferOutCents, 0);
    });

    test('a transfer across the selection shows as in or out', () {
      expect(ledger.flowOn(_day(12), {'b'}).transferOutCents, 3000);
      expect(ledger.flowOn(_day(12), {'c'}).transferInCents, 3000);
      expect(ledger.flowOn(_day(15), all).transferOutCents, 700);
    });

    test('the balance change of a period matches its flow', () {
      final from = _day(1);
      final to = _day(31);
      for (final selection in [
        all,
        {'a'},
        {'b'},
        {'c'},
        {'a', 'c'},
      ]) {
        final flow = ledger.flowBetween(from, to, selection);
        expect(
          ledger.totalAt(to, selection) -
              ledger.totalAt(from.addDays(-1), selection),
          flow.balanceChangeCents,
          reason: '$selection',
        );
      }
    });

    test('series has one point per day with per-account balances', () {
      final points = ledger.series(_day(9), _day(12), {'a', 'b'});

      expect(points.map((p) => p.day), [_day(9), _day(10), _day(11), _day(12)]);
      expect(points[1].byAccount, {'a': 7000, 'b': 205000});
      expect(points[3].totalCents, 7000 + 202000);
    });
  });

  group('MovementKind.effectSign', () {
    test('incomes add, expenses subtract, transfers move', () {
      expect(
        MovementKind.income.effectSign(isSource: true, isDestination: false),
        1,
      );
      expect(
        MovementKind.expense.effectSign(isSource: true, isDestination: false),
        -1,
      );
      expect(
        MovementKind.transfer.effectSign(isSource: true, isDestination: false),
        -1,
      );
      expect(
        MovementKind.transfer.effectSign(isSource: false, isDestination: true),
        1,
      );
      expect(
        MovementKind.income.effectSign(isSource: false, isDestination: true),
        0,
      );
    });
  });
}
