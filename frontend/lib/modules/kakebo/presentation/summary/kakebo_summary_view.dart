import 'package:core/modules/kakebo/domain/services/kakebo_ledger.dart';
import 'package:core/modules/kakebo/domain/value_objects/calendar_day.dart';
import 'package:flutter/material.dart';
import 'package:frontend/modules/kakebo/application/account/bank_account_read_model.dart';
import 'package:frontend/modules/kakebo/presentation/kakebo_colors_util.dart';
import 'package:frontend/modules/kakebo/presentation/kakebo_date_format_util.dart';
import 'package:frontend/modules/kakebo/presentation/kakebo_money_format_util.dart';

const kakeboSummaryTitle = 'Kakebo';

class KakeboSummaryView extends StatelessWidget {
  const KakeboSummaryView({
    required this.onSeeAll,
    this.accounts = const [],
    this.balances = const {},
    this.totalCents = 0,
    this.monthFlow = const KakeboFlow(),
    this.today,
    this.loading = false,
    this.errorMessage,
    super.key,
  });

  final List<BankAccountReadModel> accounts;
  final Map<String, int> balances;
  final int totalCents;
  final KakeboFlow monthFlow;
  final CalendarDay? today;
  final VoidCallback onSeeAll;
  final bool loading;
  final String? errorMessage;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                kakeboSummaryTitle,
                style: theme.textTheme.headlineSmall?.copyWith(
                  color: theme.colorScheme.primary,
                ),
              ),
            ),
            TextButton(onPressed: onSeeAll, child: const Text('See all')),
          ],
        ),
        const SizedBox(height: 8),
        _body(theme),
      ],
    );
  }

  Widget _body(ThemeData theme) {
    if (loading) {
      return const Padding(
        padding: EdgeInsets.symmetric(vertical: 16),
        child: Center(child: CircularProgressIndicator()),
      );
    }
    final error = errorMessage;
    if (error != null) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 16),
        child: Text(
          error,
          textAlign: TextAlign.center,
          style: TextStyle(color: theme.colorScheme.error),
        ),
      );
    }
    if (accounts.isEmpty) {
      return const Padding(
        padding: EdgeInsets.symmetric(vertical: 16),
        child: Center(child: Text('No accounts yet.')),
      );
    }
    final day = today;
    final month = day == null ? 'This month' : kakeboMonthNames[day.month - 1];
    return Container(
      key: const ValueKey('kakebo-home-summary'),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(border: Border.all(color: theme.dividerColor)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _row(theme, 'Balance', formatMoneyUtil(totalCents), strong: true),
          const SizedBox(height: 8),
          Text(
            month,
            style: theme.textTheme.labelLarge?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
          _row(
            theme,
            'Incomes',
            formatMoneyUtil(monthFlow.incomeCents, signed: true),
            color: incomeColorUtil(theme),
          ),
          _row(
            theme,
            'Expenses',
            formatMoneyUtil(-monthFlow.expenseCents),
            color: expenseColorUtil(theme),
          ),
          _row(
            theme,
            'Net',
            formatMoneyUtil(monthFlow.netCents, signed: true),
            color: signedAmountColorUtil(theme, monthFlow.netCents),
            strong: true,
          ),
          const Divider(height: 20),
          for (final account in accounts)
            _row(
              theme,
              account.name,
              formatMoneyUtil(balances[account.id] ?? 0),
              key: ValueKey('kakebo-home-account-${account.id}'),
              dot: accountColorUtil(account.color),
            ),
        ],
      ),
    );
  }

  Widget _row(
    ThemeData theme,
    String label,
    String value, {
    Key? key,
    Color? color,
    Color? dot,
    bool strong = false,
  }) {
    return Padding(
      key: key,
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        children: [
          if (dot != null) ...[
            Container(width: 10, height: 10, color: dot),
            const SizedBox(width: 8),
          ],
          Expanded(
            child: Text(
              label,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ),
          Text(
            value,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: color,
              fontWeight: strong ? FontWeight.bold : null,
            ),
          ),
        ],
      ),
    );
  }
}
