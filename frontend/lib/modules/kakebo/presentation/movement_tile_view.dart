import 'package:core/modules/kakebo/domain/value_objects/movement_kind.dart';
import 'package:flutter/material.dart';
import 'package:frontend/modules/kakebo/application/account/bank_account_read_model.dart';
import 'package:frontend/modules/kakebo/application/category/movement_category_read_model.dart';
import 'package:frontend/modules/kakebo/application/movement/movement_read_model.dart';
import 'package:frontend/modules/kakebo/presentation/kakebo_colors_util.dart';
import 'package:frontend/modules/kakebo/presentation/kakebo_money_format_util.dart';
import 'package:pixelarticons/pixel.dart';

String movementKindLabelUtil(MovementKind kind) => switch (kind) {
  MovementKind.income => 'Income',
  MovementKind.expense => 'Expense',
  MovementKind.transfer => 'Transfer',
};

IconData movementKindIconUtil(MovementKind kind) => switch (kind) {
  MovementKind.income => Pixel.trendingup,
  MovementKind.expense => Pixel.trendingdown,
  MovementKind.transfer => Pixel.arrowshorizontal,
};

class MovementTileView extends StatelessWidget {
  const MovementTileView({
    required this.movement,
    required this.accounts,
    required this.categories,
    required this.onTap,
    super.key,
  });

  final MovementReadModel movement;
  final Map<String, BankAccountReadModel> accounts;
  final Map<String, MovementCategoryReadModel> categories;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final kindColor = switch (movement.kind) {
      MovementKind.income => incomeColorUtil(theme),
      MovementKind.expense => expenseColorUtil(theme),
      MovementKind.transfer => theme.colorScheme.primary,
    };
    final category = categories[movement.categoryId]?.name;
    final title = movement.concept.isNotEmpty
        ? movement.concept
        : category ?? movementKindLabelUtil(movement.kind);
    final amount = switch (movement.kind) {
      MovementKind.income => formatMoneyUtil(
        movement.amountCents,
        signed: true,
      ),
      MovementKind.expense => formatMoneyUtil(-movement.amountCents),
      MovementKind.transfer => formatMoneyUtil(movement.amountCents),
    };
    return ListTile(
      key: ValueKey('movement-${movement.id}'),
      contentPadding: const EdgeInsets.symmetric(horizontal: 4),
      onTap: onTap,
      leading: CircleAvatar(
        radius: 18,
        backgroundColor: kindColor.withValues(alpha: 0.15),
        child: Icon(movementKindIconUtil(movement.kind), color: kindColor),
      ),
      title: Text(title, maxLines: 1, overflow: TextOverflow.ellipsis),
      subtitle: Wrap(
        spacing: 6,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          if (movement.concept.isNotEmpty && category != null)
            Text('$category ·', style: theme.textTheme.bodySmall),
          _AccountLabel(account: accounts[movement.accountId]),
          if (movement.kind == MovementKind.transfer) ...[
            Icon(Pixel.arrowright, size: 14, color: theme.hintColor),
            _AccountLabel(account: accounts[movement.toAccountId]),
          ],
        ],
      ),
      trailing: Text(
        amount,
        style: theme.textTheme.titleSmall?.copyWith(
          color: movement.kind == MovementKind.transfer
              ? theme.colorScheme.onSurface
              : kindColor,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }
}

class _AccountLabel extends StatelessWidget {
  const _AccountLabel({required this.account});

  final BankAccountReadModel? account;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final account = this.account;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 8,
          height: 8,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: account == null
                ? theme.hintColor
                : accountColorUtil(account.color),
          ),
        ),
        const SizedBox(width: 4),
        Flexible(
          child: Text(
            account?.name ?? 'Deleted account',
            overflow: TextOverflow.ellipsis,
            style: theme.textTheme.bodySmall,
          ),
        ),
      ],
    );
  }
}
