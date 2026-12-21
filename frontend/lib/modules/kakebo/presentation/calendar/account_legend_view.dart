import 'package:flutter/material.dart';
import 'package:frontend/modules/kakebo/application/account/bank_account_read_model.dart';
import 'package:frontend/modules/kakebo/presentation/kakebo_colors_util.dart';
import 'package:frontend/modules/kakebo/presentation/kakebo_money_format_util.dart';
import 'package:pixelarticons/pixel.dart';

class AccountLegendView extends StatelessWidget {
  const AccountLegendView({
    required this.accounts,
    required this.balances,
    required this.hiddenAccountIds,
    required this.totalCents,
    required this.onToggle,
    required this.onManageAccounts,
    super.key,
  });

  final List<BankAccountReadModel> accounts;
  final Map<String, int> balances;
  final Set<String> hiddenAccountIds;
  final int totalCents;
  final ValueChanged<String> onToggle;
  final VoidCallback onManageAccounts;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        for (final account in accounts)
          _LegendChip(
            key: ValueKey('kakebo-legend-${account.id}'),
            color: accountColorUtil(account.color),
            label: account.name,
            amount: formatMoneyUtil(balances[account.id] ?? 0),
            hidden: hiddenAccountIds.contains(account.id),
            onTap: () => onToggle(account.id),
          ),
        Container(
          key: const ValueKey('kakebo-legend-total'),
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          decoration: BoxDecoration(color: theme.colorScheme.primaryContainer),
          child: Text(
            'Total ${formatMoneyUtil(totalCents)}',
            style: theme.textTheme.labelLarge?.copyWith(
              color: theme.colorScheme.onPrimaryContainer,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
        TextButton.icon(
          key: const ValueKey('kakebo-manage-accounts'),
          onPressed: onManageAccounts,
          icon: const Icon(Pixel.creditcard, size: 18),
          label: const Text('Accounts'),
        ),
      ],
    );
  }
}

class _LegendChip extends StatelessWidget {
  const _LegendChip({
    required this.color,
    required this.label,
    required this.amount,
    required this.hidden,
    required this.onTap,
    super.key,
  });

  final Color color;
  final String label;
  final String amount;
  final bool hidden;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final text = theme.textTheme.labelLarge?.copyWith(
      decoration: hidden ? TextDecoration.lineThrough : null,
      color: hidden ? theme.hintColor : null,
    );
    return Tooltip(
      message: hidden ? 'Show $label' : 'Hide $label',
      child: InkWell(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          decoration: BoxDecoration(
            border: Border.all(
              color: hidden ? theme.dividerColor : color,
              width: 2,
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 10,
                height: 10,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: hidden ? Colors.transparent : color,
                  border: Border.all(color: color, width: 2),
                ),
              ),
              const SizedBox(width: 8),
              Text(label, style: text),
              const SizedBox(width: 8),
              Text(amount, style: text?.copyWith(fontWeight: FontWeight.bold)),
            ],
          ),
        ),
      ),
    );
  }
}
