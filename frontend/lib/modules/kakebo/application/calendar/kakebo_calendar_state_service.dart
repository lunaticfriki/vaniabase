import 'dart:async';

import 'package:core/modules/kakebo/domain/services/kakebo_ledger.dart';
import 'package:core/modules/kakebo/domain/value_objects/calendar_day.dart';
import 'package:core/modules/kakebo/domain/value_objects/kakebo_period.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:frontend/modules/kakebo/application/account/bank_account_read_model.dart';
import 'package:frontend/modules/kakebo/application/account/bank_account_read_service.dart';
import 'package:frontend/modules/kakebo/application/account/sort_accounts_util.dart';
import 'package:frontend/modules/kakebo/application/category/movement_category_read_model.dart';
import 'package:frontend/modules/kakebo/application/category/movement_category_read_service.dart';
import 'package:frontend/modules/kakebo/application/ledger/build_kakebo_ledger_util.dart';
import 'package:frontend/modules/kakebo/application/movement/group_movements_by_day_util.dart';
import 'package:frontend/modules/kakebo/application/movement/movement_read_model.dart';
import 'package:frontend/modules/kakebo/application/movement/movement_read_service.dart';

sealed class KakeboCalendarState {
  const KakeboCalendarState();
}

class KakeboCalendarLoading extends KakeboCalendarState {
  const KakeboCalendarLoading();
}

class KakeboCalendarError extends KakeboCalendarState {
  const KakeboCalendarError(this.message);

  final String message;
}

class KakeboCalendarLoaded extends KakeboCalendarState {
  const KakeboCalendarLoaded({
    required this.accounts,
    required this.ledger,
    required this.movementsByDay,
    required this.categories,
    required this.period,
    required this.today,
    this.hiddenAccountIds = const {},
  });

  final List<BankAccountReadModel> accounts;
  final KakeboLedger ledger;
  final Map<CalendarDay, List<MovementReadModel>> movementsByDay;
  final Map<String, MovementCategoryReadModel> categories;
  final KakeboPeriod period;
  final CalendarDay today;
  final Set<String> hiddenAccountIds;

  Set<String> get visibleAccountIds => {
    for (final account in accounts)
      if (!hiddenAccountIds.contains(account.id)) account.id,
  };

  List<MovementReadModel> movementsOn(CalendarDay day) =>
      movementsByDay[day] ?? const [];

  KakeboCalendarLoaded copyWith({
    KakeboPeriod? period,
    Set<String>? hiddenAccountIds,
  }) => KakeboCalendarLoaded(
    accounts: accounts,
    ledger: ledger,
    movementsByDay: movementsByDay,
    categories: categories,
    period: period ?? this.period,
    today: today,
    hiddenAccountIds: hiddenAccountIds ?? this.hiddenAccountIds,
  );
}

class KakeboCalendarStateService extends Cubit<KakeboCalendarState> {
  KakeboCalendarStateService(
    BankAccountReadService accountReadService,
    MovementCategoryReadService categoryReadService,
    MovementReadService movementReadService, {
    CalendarDay? today,
    KakeboView initialView = KakeboView.month,
  }) : _today = today ?? CalendarDay.today(),
       super(const KakeboCalendarLoading()) {
    _period = KakeboPeriod(initialView, _today);
    _subscriptions = [
      accountReadService.watchAccounts().listen((accounts) {
        _accounts = sortAccountsUtil(accounts);
        _refresh();
      }, onError: _fail),
      categoryReadService.watchCategories().listen((categories) {
        _categories = {
          for (final category in categories) category.id: category,
        };
        _refresh();
      }, onError: _fail),
      movementReadService.watchMovements().listen((movements) {
        _movements = movements;
        _refresh();
      }, onError: _fail),
    ];
  }

  final CalendarDay _today;
  late KakeboPeriod _period;
  late final List<StreamSubscription<Object?>> _subscriptions;
  List<BankAccountReadModel>? _accounts;
  Map<String, MovementCategoryReadModel>? _categories;
  List<MovementReadModel>? _movements;
  Set<String> _hidden = const {};

  void _refresh() {
    final accounts = _accounts;
    final categories = _categories;
    final movements = _movements;
    if (accounts == null || categories == null || movements == null) return;
    _hidden = _hidden.intersection({for (final a in accounts) a.id});
    emit(
      KakeboCalendarLoaded(
        accounts: accounts,
        ledger: buildKakeboLedgerUtil(accounts: accounts, movements: movements),
        movementsByDay: groupMovementsByDayUtil(movements),
        categories: categories,
        period: _period,
        today: _today,
        hiddenAccountIds: _hidden,
      ),
    );
  }

  void _fail(Object error) => emit(KakeboCalendarError(error.toString()));

  void setView(KakeboView view) => _show(_period.withView(view));

  void previous() => _show(_period.previous);

  void next() => _show(_period.next);

  void goToToday() => _show(KakeboPeriod(_period.view, _today));

  void openDay(CalendarDay day) => _show(KakeboPeriod(KakeboView.day, day));

  void openMonth(CalendarDay day) => _show(KakeboPeriod(KakeboView.month, day));

  void _show(KakeboPeriod period) {
    _period = period;
    final current = state;
    if (current is KakeboCalendarLoaded) emit(current.copyWith(period: period));
  }

  void toggleAccount(String accountId) {
    final current = state;
    if (current is! KakeboCalendarLoaded) return;
    if (!current.accounts.any((account) => account.id == accountId)) return;
    final hidden = {..._hidden};
    if (!hidden.remove(accountId)) {
      if (current.visibleAccountIds.length <= 1) return;
      hidden.add(accountId);
    }
    _hidden = hidden;
    emit(current.copyWith(hiddenAccountIds: hidden));
  }

  @override
  Future<void> close() async {
    for (final subscription in _subscriptions) {
      await subscription.cancel();
    }
    return super.close();
  }
}
