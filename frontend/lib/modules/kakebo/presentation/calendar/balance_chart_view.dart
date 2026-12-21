import 'dart:math' as math;

import 'package:core/modules/kakebo/domain/services/kakebo_ledger.dart';
import 'package:flutter/material.dart';
import 'package:frontend/modules/kakebo/application/account/bank_account_read_model.dart';
import 'package:frontend/modules/kakebo/presentation/kakebo_colors_util.dart';
import 'package:frontend/modules/kakebo/presentation/kakebo_date_format_util.dart';
import 'package:frontend/modules/kakebo/presentation/kakebo_money_format_util.dart';

const balanceChartHeight = 200.0;
const _leftGutter = 48.0;
const _bottomGutter = 22.0;
const _topPadding = 8.0;

class BalanceChartView extends StatefulWidget {
  const BalanceChartView({
    required this.points,
    required this.accounts,
    super.key,
  });

  final List<KakeboBalancePoint> points;
  final List<BankAccountReadModel> accounts;

  @override
  State<BalanceChartView> createState() => _BalanceChartViewState();
}

class _BalanceChartViewState extends State<BalanceChartView> {
  int? _hovered;

  @override
  void didUpdateWidget(BalanceChartView oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.points.length != widget.points.length) _hovered = null;
  }

  void _hoverAt(double dx, double width) {
    final count = widget.points.length;
    if (count == 0) return;
    final plotWidth = width - _leftGutter;
    final ratio = ((dx - _leftGutter) / plotWidth).clamp(0.0, 1.0);
    final index = count == 1 ? 0 : (ratio * (count - 1)).round();
    if (index != _hovered) setState(() => _hovered = index);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final points = widget.points;
    if (points.isEmpty) return const SizedBox.shrink();
    final index = _hovered ?? points.length - 1;
    final point = points[index];
    final lines = [
      for (final account in widget.accounts)
        if (point.byAccount.containsKey(account.id)) account,
    ];
    return Column(
      key: const ValueKey('kakebo-balance-chart'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          'Balance evolution',
          style: theme.textTheme.titleMedium?.copyWith(
            color: theme.colorScheme.primary,
          ),
        ),
        const SizedBox(height: 4),
        _Readout(point: point, accounts: lines),
        const SizedBox(height: 8),
        LayoutBuilder(
          builder: (context, constraints) {
            final width = constraints.maxWidth;
            return MouseRegion(
              onHover: (event) => _hoverAt(event.localPosition.dx, width),
              onExit: (_) => setState(() => _hovered = null),
              child: GestureDetector(
                onTapDown: (details) =>
                    _hoverAt(details.localPosition.dx, width),
                onHorizontalDragUpdate: (details) =>
                    _hoverAt(details.localPosition.dx, width),
                child: Semantics(
                  label:
                      'Balance from ${formatDayUtil(points.first.day)} '
                      '(${formatMoneyUtil(points.first.totalCents)}) to '
                      '${formatDayUtil(points.last.day)} '
                      '(${formatMoneyUtil(points.last.totalCents)})',
                  child: SizedBox(
                    height: balanceChartHeight,
                    width: width,
                    child: CustomPaint(
                      key: const ValueKey('kakebo-chart-plot'),
                      painter: _BalanceChartPainter(
                        points: points,
                        series: [
                          if (lines.length > 1)
                            for (final account in lines)
                              _Series(
                                account.id,
                                accountColorUtil(account.color),
                              ),
                        ],
                        totalColor: lines.length == 1
                            ? accountColorUtil(lines.single.color)
                            : theme.colorScheme.onSurface,
                        hovered: _hovered,
                        gridColor: theme.colorScheme.outlineVariant,
                        axisTextStyle: theme.textTheme.labelSmall!.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                        surface: theme.colorScheme.surface,
                        crosshairColor: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ),
                ),
              ),
            );
          },
        ),
      ],
    );
  }
}

class _Readout extends StatelessWidget {
  const _Readout({required this.point, required this.accounts});

  final KakeboBalancePoint point;
  final List<BankAccountReadModel> accounts;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final text = theme.textTheme.bodySmall;
    return Wrap(
      key: const ValueKey('kakebo-chart-readout'),
      spacing: 14,
      runSpacing: 2,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        Text(
          formatLongDayUtil(point.day),
          style: text?.copyWith(color: theme.colorScheme.onSurfaceVariant),
        ),
        Text(
          'Total ${formatMoneyUtil(point.totalCents)}',
          style: text?.copyWith(fontWeight: FontWeight.bold),
        ),
        if (accounts.length > 1)
          for (final account in accounts)
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 8,
                  height: 8,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: accountColorUtil(account.color),
                  ),
                ),
                const SizedBox(width: 4),
                Text(
                  '${account.name} '
                  '${formatMoneyUtil(point.byAccount[account.id] ?? 0)}',
                  style: text,
                ),
              ],
            ),
      ],
    );
  }
}

class _Series {
  const _Series(this.accountId, this.color);

  final String accountId;
  final Color color;
}

class _BalanceChartPainter extends CustomPainter {
  _BalanceChartPainter({
    required this.points,
    required this.series,
    required this.totalColor,
    required this.hovered,
    required this.gridColor,
    required this.axisTextStyle,
    required this.surface,
    required this.crosshairColor,
  });

  final List<KakeboBalancePoint> points;
  final List<_Series> series;
  final Color totalColor;
  final int? hovered;
  final Color gridColor;
  final TextStyle axisTextStyle;
  final Color surface;
  final Color crosshairColor;

  @override
  void paint(Canvas canvas, Size size) {
    final plot = Rect.fromLTRB(
      _leftGutter,
      _topPadding,
      size.width,
      size.height - _bottomGutter,
    );
    final values = [
      for (final point in points) ...[
        point.totalCents,
        for (final line in series) point.byAccount[line.accountId] ?? 0,
      ],
    ];
    var low = values.reduce(math.min).toDouble();
    var high = values.reduce(math.max).toDouble();
    if (high == low) {
      final pad = math.max(100.0, high.abs() * 0.1);
      high += pad;
      low -= pad;
    } else {
      final pad = (high - low) * 0.08;
      high += pad;
      low -= pad;
    }
    double x(int index) => points.length == 1
        ? plot.center.dx
        : plot.left + plot.width * index / (points.length - 1);
    double y(num cents) =>
        plot.bottom - plot.height * (cents - low) / (high - low);

    _paintGrid(canvas, plot, low, high, y);
    _paintXLabels(canvas, plot, x);

    for (final line in series) {
      _paintLine(
        canvas,
        [for (final p in points) p.byAccount[line.accountId] ?? 0],
        line.color,
        2,
        x,
        y,
      );
    }
    _paintLine(
      canvas,
      [for (final p in points) p.totalCents],
      totalColor,
      3,
      x,
      y,
    );

    final index = hovered;
    if (index == null) return;
    final cx = x(index);
    canvas.drawLine(
      Offset(cx, plot.top),
      Offset(cx, plot.bottom),
      Paint()
        ..color = crosshairColor
        ..strokeWidth = 1,
    );
    final point = points[index];
    for (final line in series) {
      _paintDot(
        canvas,
        Offset(cx, y(point.byAccount[line.accountId] ?? 0)),
        line.color,
      );
    }
    _paintDot(canvas, Offset(cx, y(point.totalCents)), totalColor);
  }

  void _paintGrid(
    Canvas canvas,
    Rect plot,
    double low,
    double high,
    double Function(num) y,
  ) {
    final grid = Paint()
      ..color = gridColor.withValues(alpha: 0.6)
      ..strokeWidth = 1;
    for (var step = 0; step <= 3; step++) {
      final cents = low + (high - low) * step / 3;
      final dy = y(cents);
      canvas.drawLine(Offset(plot.left, dy), Offset(plot.right, dy), grid);
      _paintText(
        canvas,
        formatMoneyCompactUtil(cents.round()),
        Offset(plot.left - 6, dy),
        alignRight: true,
      );
    }
    if (low < 0 && high > 0) {
      canvas.drawLine(
        Offset(plot.left, y(0)),
        Offset(plot.right, y(0)),
        Paint()
          ..color = crosshairColor
          ..strokeWidth = 1,
      );
    }
  }

  void _paintXLabels(Canvas canvas, Rect plot, double Function(int) x) {
    final indexes = {0, (points.length - 1) ~/ 2, points.length - 1};
    for (final index in indexes) {
      final painter = _layout(formatShortDayUtil(points[index].day));
      final dx = (x(index) - painter.width / 2).clamp(
        plot.left,
        plot.right - painter.width,
      );
      painter.paint(canvas, Offset(dx, plot.bottom + 6));
    }
  }

  void _paintLine(
    Canvas canvas,
    List<int> values,
    Color color,
    double width,
    double Function(int) x,
    double Function(num) y,
  ) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = width
      ..style = PaintingStyle.stroke
      ..strokeJoin = StrokeJoin.round
      ..strokeCap = StrokeCap.round;
    if (values.length == 1) {
      _paintDot(canvas, Offset(x(0), y(values.single)), color);
      return;
    }
    final path = Path()..moveTo(x(0), y(values.first));
    for (var i = 1; i < values.length; i++) {
      path.lineTo(x(i), y(values[i]));
    }
    canvas.drawPath(path, paint);
  }

  void _paintDot(Canvas canvas, Offset center, Color color) {
    canvas.drawCircle(center, 6, Paint()..color = surface);
    canvas.drawCircle(center, 4, Paint()..color = color);
  }

  TextPainter _layout(String text) => TextPainter(
    text: TextSpan(text: text, style: axisTextStyle),
    textDirection: TextDirection.ltr,
  )..layout();

  void _paintText(
    Canvas canvas,
    String text,
    Offset anchor, {
    bool alignRight = false,
  }) {
    final painter = _layout(text);
    final dx = alignRight ? anchor.dx - painter.width : anchor.dx;
    painter.paint(canvas, Offset(dx, anchor.dy - painter.height / 2));
  }

  @override
  bool shouldRepaint(_BalanceChartPainter oldDelegate) =>
      oldDelegate.points != points ||
      oldDelegate.hovered != hovered ||
      oldDelegate.totalColor != totalColor ||
      oldDelegate.gridColor != gridColor ||
      oldDelegate.series.length != series.length;
}
