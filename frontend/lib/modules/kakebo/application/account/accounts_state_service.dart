import 'dart:async';

import 'package:core/modules/kakebo/domain/value_objects/account_color.dart';
import 'package:core/modules/kakebo/domain/value_objects/calendar_day.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:frontend/modules/kakebo/application/account/bank_account_read_model.dart';
import 'package:frontend/modules/kakebo/application/account/bank_account_read_service.dart';
import 'package:frontend/modules/kakebo/application/account/bank_account_write_service.dart';
import 'package:frontend/modules/kakebo/application/account/sort_accounts_util.dart';
import 'package:frontend/modules/kakebo/application/account/validate_account_input_util.dart';
import 'package:frontend/modules/kakebo/application/ledger/build_kakebo_ledger_util.dart';
import 'package:frontend/modules/kakebo/application/movement/movement_read_model.dart';
import 'package:frontend/modules/kakebo/application/movement/movement_read_service.dart';

class AccountSummary {
  const AccountSummary({
    required this.account,
    required this.balanceCents,
    required this.movementCount,
  });

  final BankAccountReadModel account;
  final int balanceCents;
  final int movementCount;
}

sealed class AccountsState {
  const AccountsState();
}

class AccountsLoading extends AccountsState {
  const AccountsLoading();
}

class AccountsError extends AccountsState {
  const AccountsError(this.message);

  final String message;
}

class AccountsLoaded extends AccountsState {
  const AccountsLoaded(this.accounts);

  final List<AccountSummary> accounts;

  int get totalCents =>
      accounts.fold(0, (sum, summary) => sum + summary.balanceCents);

  Set<AccountColor> get usedColors => {
    for (final summary in accounts) summary.account.color,
  };
}

class AccountsStateService extends Cubit<AccountsState> {
  AccountsStateService(
    BankAccountReadService accountReadService,
    MovementReadService movementReadService,
    this._writeService, {
    CalendarDay? today,
  }) : _today = today ?? CalendarDay.today(),
       super(const AccountsLoading()) {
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

  final BankAccountWriteService _writeService;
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
    emit(
      AccountsLoaded([
        for (final account in accounts)
          AccountSummary(
            account: account,
            balanceCents: ledger.balanceOf(account.id, _today),
            movementCount: movements
                .where((movement) => movement.involves(account.id))
                .length,
          ),
      ]),
    );
  }

  void _fail(Object error) => emit(AccountsError(error.toString()));

  Future<void> create({
    required String name,
    required AccountColor color,
    required String openingBalance,
  }) async {
    final input = validateAccountInputUtil(
      name: name,
      openingBalance: openingBalance,
    );
    await _writeService.createAccount(
      name: input.name,
      color: color,
      openingBalanceCents: input.openingBalanceCents,
    );
  }

  Future<void> update({
    required String id,
    required String name,
    required AccountColor color,
    required String openingBalance,
  }) async {
    final input = validateAccountInputUtil(
      name: name,
      openingBalance: openingBalance,
    );
    await _writeService.updateAccount(
      id: id,
      name: input.name,
      color: color,
      openingBalanceCents: input.openingBalanceCents,
    );
  }

  Future<void> delete(String id) => _writeService.deleteAccount(id: id);

  @override
  Future<void> close() async {
    for (final subscription in _subscriptions) {
      await subscription.cancel();
    }
    return super.close();
  }
}
