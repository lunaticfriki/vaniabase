import 'package:core/shared/errors/domain_error.dart';

final _isoPattern = RegExp(r'^(\d{4})-(\d{2})-(\d{2})$');

class CalendarDay implements Comparable<CalendarDay> {
  const CalendarDay._(this.year, this.month, this.day);

  factory CalendarDay.of(int year, int month, int day) {
    final date = DateTime.utc(year, month, day);
    if (date.year != year || date.month != month || date.day != day) {
      throw InvalidCalendarDayError('$year-$month-$day');
    }
    return CalendarDay._(year, month, day);
  }

  factory CalendarDay.fromDateTime(DateTime date) =>
      CalendarDay._(date.year, date.month, date.day);

  factory CalendarDay.today() => CalendarDay.fromDateTime(DateTime.now());

  factory CalendarDay.parse(String value) {
    final match = _isoPattern.firstMatch(value.trim());
    if (match == null) throw InvalidCalendarDayError(value);
    return CalendarDay.of(
      int.parse(match.group(1)!),
      int.parse(match.group(2)!),
      int.parse(match.group(3)!),
    );
  }

  final int year;
  final int month;
  final int day;

  DateTime get _utc => DateTime.utc(year, month, day);

  int get weekday => _utc.weekday;

  int get daysInMonth => DateTime.utc(year, month + 1, 0).day;

  CalendarDay addDays(int days) =>
      CalendarDay.fromDateTime(_utc.add(Duration(days: days)));

  CalendarDay addMonths(int months) {
    final first = DateTime.utc(year, month + months, 1);
    final lastDay = DateTime.utc(first.year, first.month + 1, 0).day;
    return CalendarDay._(
        first.year, first.month, day > lastDay ? lastDay : day);
  }

  CalendarDay get startOfWeek => addDays(1 - weekday);

  CalendarDay get startOfMonth => CalendarDay._(year, month, 1);

  CalendarDay get endOfMonth => CalendarDay._(year, month, daysInMonth);

  CalendarDay get startOfYear => CalendarDay._(year, 1, 1);

  CalendarDay get endOfYear => CalendarDay._(year, 12, 31);

  int daysUntil(CalendarDay other) => other._utc.difference(_utc).inDays;

  bool isBefore(CalendarDay other) => compareTo(other) < 0;

  bool isAfter(CalendarDay other) => compareTo(other) > 0;

  String get iso => '${year.toString().padLeft(4, '0')}-'
      '${month.toString().padLeft(2, '0')}-'
      '${day.toString().padLeft(2, '0')}';

  @override
  int compareTo(CalendarDay other) {
    if (year != other.year) return year.compareTo(other.year);
    if (month != other.month) return month.compareTo(other.month);
    return day.compareTo(other.day);
  }

  @override
  bool operator ==(Object other) =>
      other is CalendarDay &&
      other.year == year &&
      other.month == month &&
      other.day == day;

  @override
  int get hashCode => Object.hash(year, month, day);

  @override
  String toString() => iso;
}

class InvalidCalendarDayError extends DomainError {
  InvalidCalendarDayError(String value)
      : super('"$value" is not a valid day (yyyy-MM-dd)');
}
