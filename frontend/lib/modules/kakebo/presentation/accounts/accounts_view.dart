import 'package:flutter/material.dart';
import 'package:frontend/modules/kakebo/application/account/accounts_state_service.dart';
import 'package:frontend/modules/kakebo/presentation/kakebo_colors_util.dart';
import 'package:frontend/modules/kakebo/presentation/kakebo_money_format_util.dart';
import 'package:pixelarticons/pixel.dart';

const accountsTitle = 'Accounts';

class AccountsView extends StatelessWidget {
  const AccountsView({
    required this.accounts,
    required this.totalCents,
    required this.onNewAccount,
    required this.onEdit,
    required this.onDelete,
    required this.onOpenCalendar,
    super.key,
  });

  final List<AccountSummary> accounts;
  final int totalCents;
  final VoidCallback onNewAccount;
  final ValueChanged<AccountSummary> onEdit;
  final ValueChanged<AccountSummary> onDelete;
  final VoidCallback onOpenCalendar;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final muted = theme.textTheme.bodySmall?.copyWith(
      color: theme.colorScheme.onSurfaceVariant,
    );
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 720),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        accountsTitle,
                        style: theme.textTheme.headlineSmall?.copyWith(
                          color: theme.colorScheme.primary,
                        ),
                      ),
                    ),
                    TextButton.icon(
                      key: const ValueKey('accounts-open-calendar'),
                      onPressed: onOpenCalendar,
                      icon: const Icon(Pixel.calendar),
                      label: const Text('Calendar'),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Text('Balances as of today', style: muted),
                const SizedBox(height: 12),
                if (accounts.isEmpty)
                  const Padding(
                    padding: EdgeInsets.all(24),
                    child: Center(child: Text('No accounts yet.')),
                  ),
                for (final summary in accounts)
                  ListTile(
                    key: ValueKey('account-${summary.account.id}'),
                    contentPadding: const EdgeInsets.symmetric(horizontal: 4),
                    leading: Container(
                      width: 16,
                      height: 16,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: accountColorUtil(summary.account.color),
                      ),
                    ),
                    title: Text(summary.account.name),
                    subtitle: Text(
                      'Opening '
                      '${formatMoneyUtil(summary.account.openingBalanceCents)}'
                      ' · ${summary.movementCount} '
                      '${summary.movementCount == 1 ? 'movement' : 'movements'}',
                      style: muted,
                    ),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          formatMoneyUtil(summary.balanceCents),
                          style: theme.textTheme.titleSmall?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        IconButton(
                          key: ValueKey('account-edit-${summary.account.id}'),
                          onPressed: () => onEdit(summary),
                          icon: const Icon(Pixel.edit),
                          tooltip: 'Edit account',
                        ),
                        IconButton(
                          key: ValueKey('account-delete-${summary.account.id}'),
                          onPressed: () => onDelete(summary),
                          icon: Icon(
                            Pixel.trash,
                            color: theme.colorScheme.error,
                          ),
                          tooltip: 'Delete account',
                        ),
                      ],
                    ),
                  ),
                if (accounts.isNotEmpty) ...[
                  const Divider(height: 24),
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          'Total',
                          style: theme.textTheme.titleMedium,
                        ),
                      ),
                      Text(
                        formatMoneyUtil(totalCents),
                        key: const ValueKey('accounts-total'),
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(width: 96),
                    ],
                  ),
                ],
                const SizedBox(height: 16),
                Align(
                  alignment: Alignment.centerLeft,
                  child: FilledButton.icon(
                    key: const ValueKey('accounts-new'),
                    onPressed: onNewAccount,
                    icon: const Icon(Pixel.plus),
                    label: const Text('New account'),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
