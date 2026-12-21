import 'package:core/modules/kakebo/domain/value_objects/calendar_day.dart';
import 'package:core/modules/kakebo/domain/value_objects/kakebo_period.dart';

const kakeboMonthNames = [
  'January',
  'February',
  'March',
  'April',
  'May',
  'June',
  'July',
  'August',
  'September',
  'October',
  'November',
  'December',
];

const kakeboWeekdayNames = [
  'Monday',
  'Tuesday',
  'Wednesday',
  'Thursday',
  'Friday',
  'Saturday',
  'Sunday',
];

String shortMonthUtil(int month) => kakeboMonthNames[month - 1].substring(0, 3);

String shortWeekdayUtil(int weekday) =>
    kakeboWeekdayNames[weekday - 1].substring(0, 3);

String formatDayUtil(CalendarDay day) =>
    '${day.day} ${kakeboMonthNames[day.month - 1]} ${day.year}';

String formatShortDayUtil(CalendarDay day) =>
    '${day.day} ${shortMonthUtil(day.month)}';

String formatLongDayUtil(CalendarDay day) =>
    '${kakeboWeekdayNames[day.weekday - 1]}, ${formatDayUtil(day)}';

String formatPeriodTitleUtil(KakeboPeriod period) {
  final start = period.start;
  final end = period.end;
  return switch (period.view) {
    KakeboView.day => formatLongDayUtil(start),
    KakeboView.week when start.year != end.year =>
      '${formatShortDayUtil(start)} ${start.year} – '
          '${formatShortDayUtil(end)} ${end.year}',
    KakeboView.week when start.month != end.month =>
      '${formatShortDayUtil(start)} – ${formatShortDayUtil(end)} ${end.year}',
    KakeboView.week =>
      '${start.day}–${end.day} ${shortMonthUtil(end.month)} ${end.year}',
    KakeboView.month => '${kakeboMonthNames[start.month - 1]} ${start.year}',
    KakeboView.year => '${start.year}',
  };
}
