import 'package:core/modules/kakebo/domain/value_objects/calendar_day.dart';
import 'package:flutter/material.dart';
import 'package:frontend/modules/kakebo/application/calendar/kakebo_calendar_state_service.dart';
import 'package:frontend/modules/kakebo/presentation/kakebo_colors_util.dart';
import 'package:frontend/modules/kakebo/presentation/kakebo_date_format_util.dart';
import 'package:frontend/modules/kakebo/presentation/kakebo_money_format_util.dart';

const monthGridCompactCellWidth = 80.0;

class MonthGridView extends StatelessWidget {
  const MonthGridView({required this.data, required this.onDayTap, super.key});

  final KakeboCalendarLoaded data;
  final ValueChanged<CalendarDay> onDayTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final start = data.period.start;
    final leading = start.weekday - 1;
    final days = data.period.days;
    final cells = leading + days.length;
    final rows = (cells / 7).ceil();
    return LayoutBuilder(
      builder: (context, constraints) {
        final cellWidth = constraints.maxWidth / 7;
        final compact = cellWidth < monthGridCompactCellWidth;
        final cellHeight = compact ? 72.0 : 88.0;
        return Column(
          children: [
            Row(
              children: [
                for (var weekday = 1; weekday <= 7; weekday++)
                  SizedBox(
                    width: cellWidth,
                    child: Padding(
                      padding: const EdgeInsets.only(bottom: 4),
                      child: Text(
                        compact
                            ? shortWeekdayUtil(weekday).substring(0, 1)
                            : shortWeekdayUtil(weekday),
                        textAlign: TextAlign.center,
                        style: theme.textTheme.labelMedium?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
            for (var row = 0; row < rows; row++)
              Row(
                children: [
                  for (var column = 0; column < 7; column++)
                    SizedBox(
                      width: cellWidth,
                      height: cellHeight,
                      child: _cell(row * 7 + column - leading, days, compact),
                    ),
                ],
              ),
          ],
        );
      },
    );
  }

  Widget _cell(int index, List<CalendarDay> days, bool compact) {
    if (index < 0 || index >= days.length) return const SizedBox.shrink();
    final day = days[index];
    return _DayCell(
      day: day,
      data: data,
      compact: compact,
      onTap: () => onDayTap(day),
    );
  }
}

class _DayCell extends StatelessWidget {
  const _DayCell({
    required this.day,
    required this.data,
    required this.compact,
    required this.onTap,
  });

  final CalendarDay day;
  final KakeboCalendarLoaded data;
  final bool compact;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final visible = data.visibleAccountIds;
    final total = data.ledger.totalAt(day, visible);
    final flow = data.ledger.flowOn(day, visible);
    final isToday = day == data.today;
    final isFuture = day.isAfter(data.today);
    String money(int cents, {bool signed = false}) => compact
        ? formatMoneyCompactUtil(cents, signed: signed)
        : formatMoneyUtil(cents, signed: signed);
    final small = theme.textTheme.labelSmall;
    return Padding(
      padding: const EdgeInsets.all(1.5),
      child: InkWell(
        key: ValueKey('kakebo-day-${day.iso}'),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.all(4),
          decoration: BoxDecoration(
            color: flow.isEmpty
                ? null
                : theme.colorScheme.surfaceContainerHighest.withValues(
                    alpha: 0.5,
                  ),
            border: Border.all(
              color: isToday ? theme.colorScheme.primary : theme.dividerColor,
              width: isToday ? 2 : 1,
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '${day.day}',
                style: theme.textTheme.labelMedium?.copyWith(
                  fontWeight: isToday ? FontWeight.bold : null,
                  color: isToday ? theme.colorScheme.primary : null,
                ),
              ),
              Expanded(
                child: Align(
                  alignment: Alignment.bottomLeft,
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: Alignment.bottomLeft,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          money(total),
                          style: small?.copyWith(
                            fontWeight: FontWeight.bold,
                            color: isFuture ? theme.hintColor : null,
                          ),
                        ),
                        if (flow.incomeCents != 0)
                          Text(
                            money(flow.incomeCents, signed: true),
                            style: small?.copyWith(
                              color: incomeColorUtil(theme),
                            ),
                          ),
                        if (flow.expenseCents != 0)
                          Text(
                            money(-flow.expenseCents),
                            style: small?.copyWith(
                              color: expenseColorUtil(theme),
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
