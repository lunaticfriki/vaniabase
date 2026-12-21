import 'package:core/modules/kakebo/domain/value_objects/calendar_day.dart';
import 'package:core/modules/kakebo/domain/value_objects/kakebo_period.dart';
import 'package:core/modules/kakebo/domain/value_objects/movement_kind.dart';

class LedgerAccount {
  const LedgerAccount({required this.key, required this.openingCents});

  final String key;
  final int openingCents;
}

class LedgerEntry {
  const LedgerEntry({
    required this.kind,
    required this.day,
    required this.amountCents,
    required this.accountKey,
    this.toAccountKey,
  });

  final MovementKind kind;
  final CalendarDay day;
  final int amountCents;
  final String accountKey;
  final String? toAccountKey;

  int effectOn(String account) =>
      amountCents *
      kind.effectSign(
        isSource: account == accountKey,
        isDestination: account == toAccountKey,
      );
}

class KakeboFlow {
  const KakeboFlow({
    this.incomeCents = 0,
    this.expenseCents = 0,
    this.transferInCents = 0,
    this.transferOutCents = 0,
  });

  final int incomeCents;
  final int expenseCents;
  final int transferInCents;
  final int transferOutCents;

  int get netCents => incomeCents - expenseCents;

  int get transferNetCents => transferInCents - transferOutCents;

  int get balanceChangeCents => netCents + transferNetCents;

  bool get isEmpty =>
      incomeCents == 0 &&
      expenseCents == 0 &&
      transferInCents == 0 &&
      transferOutCents == 0;

  KakeboFlow operator +(KakeboFlow other) => KakeboFlow(
        incomeCents: incomeCents + other.incomeCents,
        expenseCents: expenseCents + other.expenseCents,
        transferInCents: transferInCents + other.transferInCents,
        transferOutCents: transferOutCents + other.transferOutCents,
      );

  static KakeboFlow of(LedgerEntry entry, Set<String> selected) {
    final fromSelected = selected.contains(entry.accountKey);
    final toSelected = selected.contains(entry.toAccountKey);
    return switch (entry.kind) {
      MovementKind.income when fromSelected =>
        KakeboFlow(incomeCents: entry.amountCents),
      MovementKind.expense when fromSelected =>
        KakeboFlow(expenseCents: entry.amountCents),
      MovementKind.transfer when fromSelected && !toSelected =>
        KakeboFlow(transferOutCents: entry.amountCents),
      MovementKind.transfer when toSelected && !fromSelected =>
        KakeboFlow(transferInCents: entry.amountCents),
      _ => const KakeboFlow(),
    };
  }
}

class KakeboBalancePoint {
  const KakeboBalancePoint({
    required this.day,
    required this.byAccount,
    required this.totalCents,
  });

  final CalendarDay day;
  final Map<String, int> byAccount;
  final int totalCents;
}

class _AccountHistory {
  _AccountHistory(this.openingCents);

  final int openingCents;
  final List<CalendarDay> days = [];
  final List<int> cumulative = [];

  void record(CalendarDay day, int change) {
    final previous = cumulative.isEmpty ? 0 : cumulative.last;
    if (days.isNotEmpty && days.last == day) {
      cumulative[cumulative.length - 1] = previous + change;
      return;
    }
    days.add(day);
    cumulative.add(previous + change);
  }

  int balanceAt(CalendarDay day) {
    var low = 0;
    var high = days.length - 1;
    var found = -1;
    while (low <= high) {
      final mid = (low + high) >> 1;
      if (days[mid].isAfter(day)) {
        high = mid - 1;
      } else {
        found = mid;
        low = mid + 1;
      }
    }
    return openingCents + (found < 0 ? 0 : cumulative[found]);
  }
}

class KakeboLedger {
  KakeboLedger._(this._order, this._histories, this._entriesByDay);

  factory KakeboLedger.build({
    required List<LedgerAccount> accounts,
    required List<LedgerEntry> entries,
  }) {
    final histories = {
      for (final account in accounts)
        account.key: _AccountHistory(account.openingCents),
    };
    final sorted = entries.toList()..sort((a, b) => a.day.compareTo(b.day));
    final byDay = <CalendarDay, List<LedgerEntry>>{};
    for (final entry in sorted) {
      byDay.putIfAbsent(entry.day, () => []).add(entry);
      for (final key in {entry.accountKey, entry.toAccountKey}) {
        final history = histories[key];
        if (key == null || history == null) continue;
        history.record(entry.day, entry.effectOn(key));
      }
    }
    return KakeboLedger._(
      [for (final account in accounts) account.key],
      histories,
      byDay,
    );
  }

  final List<String> _order;
  final Map<String, _AccountHistory> _histories;
  final Map<CalendarDay, List<LedgerEntry>> _entriesByDay;

  Set<String> get accountKeys => _order.toSet();

  int balanceOf(String accountKey, CalendarDay day) =>
      _histories[accountKey]?.balanceAt(day) ?? 0;

  Map<String, int> balancesAt(CalendarDay day, Set<String> accountKeys) => {
        for (final key in _order)
          if (accountKeys.contains(key)) key: balanceOf(key, day),
      };

  int totalAt(CalendarDay day, Set<String> accountKeys) =>
      balancesAt(day, accountKeys).values.fold(0, (sum, cents) => sum + cents);

  KakeboFlow flowOn(CalendarDay day, Set<String> accountKeys) =>
      (_entriesByDay[day] ?? const <LedgerEntry>[]).fold(
        const KakeboFlow(),
        (flow, entry) => flow + KakeboFlow.of(entry, accountKeys),
      );

  KakeboFlow flowBetween(
    CalendarDay from,
    CalendarDay to,
    Set<String> accountKeys,
  ) =>
      KakeboPeriod.daysBetween(from, to).fold(
        const KakeboFlow(),
        (flow, day) => flow + flowOn(day, accountKeys),
      );

  KakeboBalancePoint pointAt(CalendarDay day, Set<String> accountKeys) {
    final byAccount = balancesAt(day, accountKeys);
    return KakeboBalancePoint(
      day: day,
      byAccount: byAccount,
      totalCents: byAccount.values.fold(0, (sum, cents) => sum + cents),
    );
  }

  List<KakeboBalancePoint> series(
    CalendarDay from,
    CalendarDay to,
    Set<String> accountKeys,
  ) =>
      [
        for (final day in KakeboPeriod.daysBetween(from, to))
          pointAt(day, accountKeys),
      ];
}
