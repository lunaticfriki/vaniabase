import 'package:core/modules/kakebo/domain/value_objects/calendar_day.dart';

enum KakeboView { day, week, month, year }

class KakeboPeriod {
  const KakeboPeriod(this.view, this.anchor);

  final KakeboView view;
  final CalendarDay anchor;

  CalendarDay get start => switch (view) {
        KakeboView.day => anchor,
        KakeboView.week => anchor.startOfWeek,
        KakeboView.month => anchor.startOfMonth,
        KakeboView.year => anchor.startOfYear,
      };

  CalendarDay get end => switch (view) {
        KakeboView.day => anchor,
        KakeboView.week => anchor.startOfWeek.addDays(6),
        KakeboView.month => anchor.endOfMonth,
        KakeboView.year => anchor.endOfYear,
      };

  CalendarDay get chartStart =>
      view == KakeboView.day ? anchor.addDays(-29) : start;

  KakeboPeriod get previous => KakeboPeriod(view, _shift(-1));

  KakeboPeriod get next => KakeboPeriod(view, _shift(1));

  KakeboPeriod withView(KakeboView view) => KakeboPeriod(view, anchor);

  bool contains(CalendarDay day) => !day.isBefore(start) && !day.isAfter(end);

  List<CalendarDay> get days => daysBetween(start, end);

  CalendarDay _shift(int step) => switch (view) {
        KakeboView.day => anchor.addDays(step),
        KakeboView.week => anchor.addDays(7 * step),
        KakeboView.month => anchor.addMonths(step),
        KakeboView.year => anchor.addMonths(12 * step),
      };

  static List<CalendarDay> daysBetween(CalendarDay from, CalendarDay to) => [
        for (var i = 0; i <= from.daysUntil(to); i++) from.addDays(i),
      ];

  @override
  bool operator ==(Object other) =>
      other is KakeboPeriod && other.view == view && other.anchor == anchor;

  @override
  int get hashCode => Object.hash(view, anchor);
}
