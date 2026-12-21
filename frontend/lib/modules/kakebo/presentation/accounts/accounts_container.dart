import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:frontend/composition_root.dart';
import 'package:frontend/modules/kakebo/application/account/accounts_state_service.dart';
import 'package:frontend/modules/kakebo/application/account/bank_account_read_service.dart';
import 'package:frontend/modules/kakebo/application/account/bank_account_write_service.dart';
import 'package:frontend/modules/kakebo/application/movement/movement_read_service.dart';
import 'package:frontend/modules/kakebo/presentation/accounts/account_dialog.dart';
import 'package:frontend/modules/kakebo/presentation/accounts/accounts_view.dart';
import 'package:frontend/modules/kakebo/presentation/confirm_kakebo_delete_util.dart';
import 'package:frontend/modules/kakebo/presentation/run_kakebo_change_util.dart';
import 'package:go_router/go_router.dart';

class AccountsContainer extends StatefulWidget {
  const AccountsContainer({super.key});

  @override
  State<AccountsContainer> createState() => _AccountsContainerState();
}

class _AccountsContainerState extends State<AccountsContainer> {
  late final AccountsStateService _stateService;

  @override
  void initState() {
    super.initState();
    _stateService = AccountsStateService(
      getIt<BankAccountReadService>(),
      getIt<MovementReadService>(),
      getIt<BankAccountWriteService>(),
    );
  }

  @override
  void dispose() {
    _stateService.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider.value(
      value: _stateService,
      child: BlocBuilder<AccountsStateService, AccountsState>(
        builder: (context, state) => switch (state) {
          AccountsLoading() => const Center(child: CircularProgressIndicator()),
          AccountsError(:final message) => Center(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Text(message, textAlign: TextAlign.center),
            ),
          ),
          AccountsLoaded(:final accounts) => AccountsView(
            accounts: accounts,
            totalCents: state.totalCents,
            onOpenCalendar: () => context.go('/kakebo'),
            onNewAccount: () => showAccountDialog(
              context,
              usedColors: state.usedColors,
              onSave: _stateService.create,
            ),
            onEdit: (summary) => showAccountDialog(
              context,
              account: summary.account,
              usedColors: state.usedColors,
              onSave:
                  ({required name, required color, required openingBalance}) =>
                      _stateService.update(
                        id: summary.account.id,
                        name: name,
                        color: color,
                        openingBalance: openingBalance,
                      ),
            ),
            onDelete: (summary) => _confirmAndDelete(context, summary),
          ),
        },
      ),
    );
  }

  Future<void> _confirmAndDelete(
    BuildContext context,
    AccountSummary summary,
  ) async {
    final count = summary.movementCount;
    final confirmed = await confirmKakeboDeleteUtil(
      context,
      title: 'Delete account',
      message: count == 0
          ? '"${summary.account.name}" will be permanently deleted.'
          : '"${summary.account.name}" and its $count '
                '${count == 1 ? 'movement' : 'movements'} (including '
                'transfers to or from it) will be permanently deleted. '
                'This cannot be undone.',
    );
    if (confirmed && context.mounted) {
      await runKakeboChangeUtil(
        context,
        () => _stateService.delete(summary.account.id),
        done: 'Account deleted',
      );
    }
  }
}
