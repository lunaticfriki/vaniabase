import 'package:core/modules/kakebo/domain/services/kakebo_ledger.dart';
import 'package:flutter/material.dart';
import 'package:frontend/modules/kakebo/presentation/kakebo_colors_util.dart';
import 'package:frontend/modules/kakebo/presentation/kakebo_money_format_util.dart';

class PeriodSummaryView extends StatelessWidget {
  const PeriodSummaryView({
    required this.openingCents,
    required this.closingCents,
    required this.flow,
    super.key,
  });

  final int openingCents;
  final int closingCents;
  final KakeboFlow flow;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final rows = <(String, String, Color?, bool)>[
      ('Start', formatMoneyUtil(openingCents), null, false),
      (
        'Incomes',
        formatMoneyUtil(flow.incomeCents, signed: true),
        incomeColorUtil(theme),
        false,
      ),
      (
        'Expenses',
        formatMoneyUtil(-flow.expenseCents),
        expenseColorUtil(theme),
        false,
      ),
      (
        'Net',
        formatMoneyUtil(flow.netCents, signed: true),
        signedAmountColorUtil(theme, flow.netCents),
        true,
      ),
      if (flow.transferNetCents != 0)
        (
          'Transfers',
          formatMoneyUtil(flow.transferNetCents, signed: true),
          null,
          false,
        ),
      ('End', formatMoneyUtil(closingCents), null, true),
    ];
    return Container(
      key: const ValueKey('kakebo-period-summary'),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(border: Border.all(color: theme.dividerColor)),
      child: Column(
        children: [
          for (final (label, value, color, strong) in rows)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 3),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      label,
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
            ),
        ],
      ),
    );
  }
}
