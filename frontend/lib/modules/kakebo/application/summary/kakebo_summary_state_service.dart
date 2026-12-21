import 'dart:async';

import 'package:core/modules/kakebo/domain/services/kakebo_ledger.dart';
import 'package:core/modules/kakebo/domain/value_objects/calendar_day.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:frontend/modules/kakebo/application/account/bank_account_read_model.dart';
import 'package:frontend/modules/kakebo/application/account/bank_account_read_service.dart';
import 'package:frontend/modules/kakebo/application/account/sort_accounts_util.dart';
import 'package:frontend/modules/kakebo/application/ledger/build_kakebo_ledger_util.dart';
import 'package:frontend/modules/kakebo/application/movement/movement_read_model.dart';
import 'package:frontend/modules/kakebo/application/movement/movement_read_service.dart';

sealed class KakeboSummaryState {
  const KakeboSummaryState();
}

class KakeboSummaryLoading extends KakeboSummaryState {
  const KakeboSummaryLoading();
}

class KakeboSummaryError extends KakeboSummaryState {
  const KakeboSummaryError(this.message);

  final String message;
}

class KakeboSummaryLoaded extends KakeboSummaryState {
  const KakeboSummaryLoaded({
    required this.accounts,
    required this.balances,
    required this.totalCents,
    required this.monthFlow,
    required this.today,
  });

  final List<BankAccountReadModel> accounts;
  final Map<String, int> balances;
  final int totalCents;
  final KakeboFlow monthFlow;
  final CalendarDay today;
}

class KakeboSummaryStateService extends Cubit<KakeboSummaryState> {
  KakeboSummaryStateService(
    BankAccountReadService accountReadService,
    MovementReadService movementReadService, {
    CalendarDay? today,
  }) : _today = today ?? CalendarDay.today(),
       super(const KakeboSummaryLoading()) {
    _subscriptions = [
      accountReadService.watchAccounts().listen((accounts) {
        _accounts = sortAccountsUtil(accounts);
        _refresh();
      }, onError: _fail),
      movementReadService.watchMovements().listen((movements) {
        _movements = movements;
        _refresh();
      }, onError: _fail),
    ];
  }

  final CalendarDay _today;
  late final List<StreamSubscription<Object?>> _subscriptions;
  List<BankAccountReadModel>? _accounts;
  List<MovementReadModel>? _movements;

  void _refresh() {
    final accounts = _accounts;
    final movements = _movements;
    if (accounts == null || movements == null) return;
    final ledger = buildKakeboLedgerUtil(
      accounts: accounts,
      movements: movements,
    );
    final keys = ledger.accountKeys;
    final balances = ledger.balancesAt(_today, keys);
    emit(
      KakeboSummaryLoaded(
        accounts: accounts,
        balances: balances,
        totalCents: balances.values.fold(0, (sum, cents) => sum + cents),
        monthFlow: ledger.flowBetween(_today.startOfMonth, _today, keys),
        today: _today,
      ),
    );
  }

  void _fail(Object error) => emit(KakeboSummaryError(error.toString()));

  @override
  Future<void> close() async {
    for (final subscription in _subscriptions) {
      await subscription.cancel();
    }
    return super.close();
  }
}
