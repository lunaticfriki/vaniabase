import 'package:core/modules/kakebo/domain/value_objects/calendar_day.dart';
import 'package:test/test.dart';

void main() {
  group('CalendarDay', () {
    test('parse reads yyyy-MM-dd and iso writes it back', () {
      final day = CalendarDay.parse('2026-02-03');

      expect((day.year, day.month, day.day), (2026, 2, 3));
      expect(day.iso, '2026-02-03');
    });

    test('rejects days that do not exist', () {
      expect(
        () => CalendarDay.parse('2026-02-30'),
        throwsA(isA<InvalidCalendarDayError>()),
      );
      expect(
        () => CalendarDay.parse('3 Feb'),
        throwsA(isA<InvalidCalendarDayError>()),
      );
    });

    test('addDays crosses months and years', () {
      expect(
          CalendarDay.of(2026, 12, 31).addDays(1), CalendarDay.of(2027, 1, 1));
      expect(
          CalendarDay.of(2026, 3, 1).addDays(-1), CalendarDay.of(2026, 2, 28));
    });

    test('addMonths clamps to the last day of the month', () {
      expect(
        CalendarDay.of(2026, 1, 31).addMonths(1),
        CalendarDay.of(2026, 2, 28),
      );
      expect(
        CalendarDay.of(2026, 1, 15).addMonths(-1),
        CalendarDay.of(2025, 12, 15),
      );
    });

    test('weeks start on Monday', () {
      expect(
        CalendarDay.of(2026, 12, 20).startOfWeek,
        CalendarDay.of(2026, 12, 14),
      );
      expect(
        CalendarDay.of(2026, 12, 21).startOfWeek,
        CalendarDay.of(2026, 12, 21),
      );
    });

    test('knows the bounds of its month and year', () {
      final day = CalendarDay.of(2028, 2, 10);

      expect(day.startOfMonth, CalendarDay.of(2028, 2, 1));
      expect(day.endOfMonth, CalendarDay.of(2028, 2, 29));
      expect(day.startOfYear, CalendarDay.of(2028, 1, 1));
      expect(day.endOfYear, CalendarDay.of(2028, 12, 31));
    });

    test('orders and measures distance in days', () {
      final a = CalendarDay.of(2026, 1, 1);
      final b = CalendarDay.of(2026, 3, 1);

      expect(a.isBefore(b), isTrue);
      expect(b.isAfter(a), isTrue);
      expect(a.daysUntil(b), 59);
    });
  });
}
