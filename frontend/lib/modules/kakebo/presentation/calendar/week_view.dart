import 'package:core/modules/kakebo/domain/value_objects/calendar_day.dart';
import 'package:flutter/material.dart';
import 'package:frontend/modules/kakebo/application/calendar/kakebo_calendar_state_service.dart';
import 'package:frontend/modules/kakebo/presentation/kakebo_colors_util.dart';
import 'package:frontend/modules/kakebo/presentation/kakebo_date_format_util.dart';
import 'package:frontend/modules/kakebo/presentation/kakebo_money_format_util.dart';

class WeekView extends StatelessWidget {
  const WeekView({required this.data, required this.onDayTap, super.key});

  final KakeboCalendarLoaded data;
  final ValueChanged<CalendarDay> onDayTap;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        for (final day in data.period.days)
          _WeekDayRow(day: day, data: data, onTap: () => onDayTap(day)),
      ],
    );
  }
}

class _WeekDayRow extends StatelessWidget {
  const _WeekDayRow({
    required this.day,
    required this.data,
    required this.onTap,
  });

  final CalendarDay day;
  final KakeboCalendarLoaded data;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final visible = data.visibleAccountIds;
    final flow = data.ledger.flowOn(day, visible);
    final balances = data.ledger.balancesAt(day, visible);
    final isToday = day == data.today;
    final count = data.movementsOn(day).length;
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: InkWell(
        key: ValueKey('kakebo-day-${day.iso}'),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            border: Border.all(
              color: isToday ? theme.colorScheme.primary : theme.dividerColor,
              width: isToday ? 2 : 1,
            ),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(
                width: 56,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      shortWeekdayUtil(day.weekday),
                      style: theme.textTheme.labelMedium?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                    Text(
                      formatShortDayUtil(day),
                      style: theme.textTheme.titleSmall?.copyWith(
                        color: isToday ? theme.colorScheme.primary : null,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Wrap(
                      spacing: 12,
                      runSpacing: 2,
                      children: [
                        for (final account in data.accounts)
                          if (balances.containsKey(account.id))
                            Text(
                              formatMoneyUtil(balances[account.id]!),
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: accountColorUtil(account.color),
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                      ],
                    ),
                    if (count > 0)
                      Text(
                        '$count ${count == 1 ? 'movement' : 'movements'}',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                  ],
                ),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    formatMoneyUtil(data.ledger.totalAt(day, visible)),
                    style: theme.textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  if (flow.incomeCents != 0)
                    Text(
                      formatMoneyUtil(flow.incomeCents, signed: true),
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: incomeColorUtil(theme),
                      ),
                    ),
                  if (flow.expenseCents != 0)
                    Text(
                      formatMoneyUtil(-flow.expenseCents),
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: expenseColorUtil(theme),
                      ),
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
