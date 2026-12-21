import 'package:core/modules/kakebo/domain/value_objects/calendar_day.dart';
import 'package:core/modules/kakebo/domain/value_objects/kakebo_period.dart';
import 'package:flutter/material.dart';
import 'package:frontend/modules/kakebo/application/calendar/kakebo_calendar_state_service.dart';
import 'package:frontend/modules/kakebo/application/movement/movement_read_model.dart';
import 'package:frontend/modules/kakebo/presentation/calendar/account_legend_view.dart';
import 'package:frontend/modules/kakebo/presentation/calendar/balance_chart_view.dart';
import 'package:frontend/modules/kakebo/presentation/calendar/day_view.dart';
import 'package:frontend/modules/kakebo/presentation/calendar/month_grid_view.dart';
import 'package:frontend/modules/kakebo/presentation/calendar/period_summary_view.dart';
import 'package:frontend/modules/kakebo/presentation/calendar/week_view.dart';
import 'package:frontend/modules/kakebo/presentation/calendar/year_view.dart';
import 'package:frontend/modules/kakebo/presentation/kakebo_date_format_util.dart';
import 'package:pixelarticons/pixel.dart';

const kakeboTitle = 'Kakebo';
const kakeboWideBreakpoint = 1000.0;
const kakeboContentMaxWidth = 1300.0;

String kakeboViewLabelUtil(KakeboView view) => switch (view) {
  KakeboView.day => 'Day',
  KakeboView.week => 'Week',
  KakeboView.month => 'Month',
  KakeboView.year => 'Year',
};

class KakeboCalendarView extends StatelessWidget {
  const KakeboCalendarView({
    required this.data,
    required this.onViewChanged,
    required this.onPrevious,
    required this.onNext,
    required this.onToday,
    required this.onDayTap,
    required this.onMonthTap,
    required this.onToggleAccount,
    required this.onMovementTap,
    required this.onNewMovement,
    required this.onManageAccounts,
    super.key,
  });

  final KakeboCalendarLoaded data;
  final ValueChanged<KakeboView> onViewChanged;
  final VoidCallback onPrevious;
  final VoidCallback onNext;
  final VoidCallback onToday;
  final ValueChanged<CalendarDay> onDayTap;
  final ValueChanged<CalendarDay> onMonthTap;
  final ValueChanged<String> onToggleAccount;
  final ValueChanged<MovementReadModel> onMovementTap;
  final VoidCallback onNewMovement;
  final VoidCallback onManageAccounts;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    if (data.accounts.isEmpty) return _noAccounts(theme);
    final period = data.period;
    final visible = data.visibleAccountIds;
    final ledger = data.ledger;
    final balances = ledger.balancesAt(period.end, visible);
    final summary = PeriodSummaryView(
      openingCents: ledger.totalAt(period.start.addDays(-1), visible),
      closingCents: ledger.totalAt(period.end, visible),
      flow: ledger.flowBetween(period.start, period.end, visible),
    );
    final chart = BalanceChartView(
      points: ledger.series(period.chartStart, period.end, visible),
      accounts: data.accounts,
    );
    final body = switch (period.view) {
      KakeboView.day => DayView(data: data, onMovementTap: onMovementTap),
      KakeboView.week => WeekView(data: data, onDayTap: onDayTap),
      KakeboView.month => MonthGridView(data: data, onDayTap: onDayTap),
      KakeboView.year => YearView(data: data, onMonthTap: onMonthTap),
    };
    return Scaffold(
      backgroundColor: Colors.transparent,
      body: LayoutBuilder(
        builder: (context, constraints) {
          final wide = constraints.maxWidth >= kakeboWideBreakpoint;
          return ListView(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 96),
            children: [
              Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(
                    maxWidth: kakeboContentMaxWidth,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      _toolbar(theme, wide),
                      const SizedBox(height: 12),
                      AccountLegendView(
                        accounts: data.accounts,
                        balances: balances,
                        hiddenAccountIds: data.hiddenAccountIds,
                        totalCents: balances.values.fold(0, (a, b) => a + b),
                        onToggle: onToggleAccount,
                        onManageAccounts: onManageAccounts,
                      ),
                      const SizedBox(height: 16),
                      if (wide)
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(flex: 3, child: body),
                            const SizedBox(width: 24),
                            Expanded(
                              flex: 2,
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: [
                                  summary,
                                  const SizedBox(height: 24),
                                  chart,
                                ],
                              ),
                            ),
                          ],
                        )
                      else ...[
                        summary,
                        const SizedBox(height: 16),
                        body,
                        const SizedBox(height: 24),
                        chart,
                      ],
                    ],
                  ),
                ),
              ),
            ],
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        key: const ValueKey('new-movement'),
        heroTag: 'new-movement-fab',
        onPressed: onNewMovement,
        tooltip: 'New movement',
        child: const Icon(Pixel.plus),
      ),
    );
  }

  Widget _toolbar(ThemeData theme, bool wide) {
    final switcher = SegmentedButton<KakeboView>(
      key: const ValueKey('kakebo-view-switch'),
      showSelectedIcon: false,
      segments: [
        for (final view in KakeboView.values)
          ButtonSegment(
            value: view,
            label: Text(
              kakeboViewLabelUtil(view),
              key: ValueKey('kakebo-view-${view.name}'),
            ),
          ),
      ],
      selected: {data.period.view},
      onSelectionChanged: (selection) => onViewChanged(selection.first),
    );
    final navigation = Row(
      children: [
        IconButton(
          key: const ValueKey('kakebo-previous'),
          onPressed: onPrevious,
          icon: const Icon(Pixel.chevronleft),
          tooltip: 'Previous',
        ),
        Expanded(
          child: Text(
            formatPeriodTitleUtil(data.period),
            key: const ValueKey('kakebo-period-title'),
            textAlign: TextAlign.center,
            style: theme.textTheme.titleLarge?.copyWith(
              color: theme.colorScheme.primary,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
        IconButton(
          key: const ValueKey('kakebo-next'),
          onPressed: onNext,
          icon: const Icon(Pixel.chevronright),
          tooltip: 'Next',
        ),
        TextButton(
          key: const ValueKey('kakebo-today'),
          onPressed: onToday,
          child: const Text('Today'),
        ),
      ],
    );
    if (wide) {
      return Row(
        children: [
          switcher,
          const SizedBox(width: 16),
          Expanded(child: navigation),
        ],
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Center(child: switcher),
        const SizedBox(height: 8),
        navigation,
      ],
    );
  }

  Widget _noAccounts(ThemeData theme) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Pixel.wallet, size: 48, color: theme.colorScheme.primary),
            const SizedBox(height: 12),
            Text(
              'No accounts yet',
              style: theme.textTheme.titleLarge?.copyWith(
                color: theme.colorScheme.primary,
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'Add your bank accounts to start tracking your money.',
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 16),
            FilledButton.icon(
              key: const ValueKey('kakebo-add-first-account'),
              onPressed: onManageAccounts,
              icon: const Icon(Pixel.plus),
              label: const Text('Add an account'),
            ),
          ],
        ),
      ),
    );
  }
}
