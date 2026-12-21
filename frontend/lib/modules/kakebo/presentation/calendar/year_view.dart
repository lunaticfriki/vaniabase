import 'package:core/modules/kakebo/domain/value_objects/calendar_day.dart';
import 'package:flutter/material.dart';
import 'package:frontend/modules/kakebo/application/calendar/kakebo_calendar_state_service.dart';
import 'package:frontend/modules/kakebo/presentation/kakebo_colors_util.dart';
import 'package:frontend/modules/kakebo/presentation/kakebo_date_format_util.dart';
import 'package:frontend/modules/kakebo/presentation/kakebo_money_format_util.dart';

class YearView extends StatelessWidget {
  const YearView({required this.data, required this.onMonthTap, super.key});

  final KakeboCalendarLoaded data;
  final ValueChanged<CalendarDay> onMonthTap;

  @override
  Widget build(BuildContext context) {
    final year = data.period.start.year;
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        final columns = width >= 700
            ? 4
            : width >= 420
            ? 3
            : 2;
        const spacing = 8.0;
        final tileWidth = (width - spacing * (columns - 1)) / columns;
        return Wrap(
          spacing: spacing,
          runSpacing: spacing,
          children: [
            for (var month = 1; month <= 12; month++)
              SizedBox(
                width: tileWidth,
                child: _MonthTile(
                  month: CalendarDay.of(year, month, 1),
                  data: data,
                  onTap: () => onMonthTap(CalendarDay.of(year, month, 1)),
                ),
              ),
          ],
        );
      },
    );
  }
}

class _MonthTile extends StatelessWidget {
  const _MonthTile({
    required this.month,
    required this.data,
    required this.onTap,
  });

  final CalendarDay month;
  final KakeboCalendarLoaded data;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final visible = data.visibleAccountIds;
    final flow = data.ledger.flowBetween(month, month.endOfMonth, visible);
    final closing = data.ledger.totalAt(month.endOfMonth, visible);
    final isCurrent =
        month.year == data.today.year && month.month == data.today.month;
    final small = theme.textTheme.bodySmall;
    Widget line(String text, Color? color) => FittedBox(
      fit: BoxFit.scaleDown,
      alignment: Alignment.centerLeft,
      child: Text(text, style: small?.copyWith(color: color)),
    );
    return InkWell(
      key: ValueKey('kakebo-month-${month.month}'),
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          border: Border.all(
            color: isCurrent ? theme.colorScheme.primary : theme.dividerColor,
            width: isCurrent ? 2 : 1,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              kakeboMonthNames[month.month - 1],
              style: theme.textTheme.titleSmall?.copyWith(
                color: theme.colorScheme.primary,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 4),
            line(
              formatMoneyUtil(flow.incomeCents, signed: true),
              incomeColorUtil(theme),
            ),
            line(formatMoneyUtil(-flow.expenseCents), expenseColorUtil(theme)),
            line(
              'Net ${formatMoneyUtil(flow.netCents, signed: true)}',
              signedAmountColorUtil(theme, flow.netCents),
            ),
            const SizedBox(height: 4),
            FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerLeft,
              child: Text(
                formatMoneyUtil(closing),
                style: theme.textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
