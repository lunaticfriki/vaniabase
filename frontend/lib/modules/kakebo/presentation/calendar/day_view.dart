import 'package:flutter/material.dart';
import 'package:frontend/modules/kakebo/application/calendar/kakebo_calendar_state_service.dart';
import 'package:frontend/modules/kakebo/application/movement/movement_read_model.dart';
import 'package:frontend/modules/kakebo/presentation/kakebo_colors_util.dart';
import 'package:frontend/modules/kakebo/presentation/kakebo_money_format_util.dart';
import 'package:frontend/modules/kakebo/presentation/movement_tile_view.dart';

class DayView extends StatelessWidget {
  const DayView({required this.data, required this.onMovementTap, super.key});

  final KakeboCalendarLoaded data;
  final ValueChanged<MovementReadModel> onMovementTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final day = data.period.anchor;
    final visible = data.visibleAccountIds;
    final balances = data.ledger.balancesAt(day, visible);
    final accounts = {for (final account in data.accounts) account.id: account};
    final movements = data
        .movementsOn(day)
        .where((movement) => visible.any(movement.involves))
        .toList();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final account in data.accounts)
          if (balances.containsKey(account.id))
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 2),
              child: Row(
                children: [
                  Container(
                    width: 10,
                    height: 10,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: accountColorUtil(account.color),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(child: Text(account.name)),
                  Text(
                    formatMoneyUtil(balances[account.id]!),
                    style: theme.textTheme.bodyMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),
        const Divider(height: 24),
        Text(
          'Movements',
          style: theme.textTheme.titleMedium?.copyWith(
            color: theme.colorScheme.primary,
          ),
        ),
        const SizedBox(height: 4),
        if (movements.isEmpty)
          const Padding(
            padding: EdgeInsets.all(24),
            child: Center(child: Text('No movements this day.')),
          ),
        for (final movement in movements)
          MovementTileView(
            movement: movement,
            accounts: accounts,
            categories: data.categories,
            onTap: () => onMovementTap(movement),
          ),
      ],
    );
  }
}
