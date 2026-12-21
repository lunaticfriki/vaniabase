import 'package:core/modules/kakebo/domain/value_objects/calendar_day.dart';
import 'package:core/modules/kakebo/domain/value_objects/kakebo_period.dart';
import 'package:test/test.dart';

void main() {
  final anchor = CalendarDay.of(2026, 12, 23);

  group('KakeboPeriod', () {
    test('knows its bounds for each view', () {
      final cases = {
        KakeboView.day: (anchor, anchor),
        KakeboView.week: (
          CalendarDay.of(2026, 12, 21),
          CalendarDay.of(2026, 12, 27)
        ),
        KakeboView.month: (
          CalendarDay.of(2026, 12, 1),
          CalendarDay.of(2026, 12, 31)
        ),
        KakeboView.year: (
          CalendarDay.of(2026, 1, 1),
          CalendarDay.of(2026, 12, 31)
        ),
      };
      for (final MapEntry(key: view, value: (start, end)) in cases.entries) {
        final period = KakeboPeriod(view, anchor);
        expect(period.start, start, reason: view.name);
        expect(period.end, end, reason: view.name);
      }
    });

    test('steps to the previous and next period of the same size', () {
      expect(
        KakeboPeriod(KakeboView.day, anchor).next.anchor,
        CalendarDay.of(2026, 12, 24),
      );
      expect(
        KakeboPeriod(KakeboView.week, anchor).previous.start,
        CalendarDay.of(2026, 12, 14),
      );
      expect(
        KakeboPeriod(KakeboView.month, anchor).next.start,
        CalendarDay.of(2027, 1, 1),
      );
      expect(
        KakeboPeriod(KakeboView.year, anchor).previous.start,
        CalendarDay.of(2025, 1, 1),
      );
    });

    test('lists its days and knows which it contains', () {
      final week = KakeboPeriod(KakeboView.week, anchor);

      expect(week.days, hasLength(7));
      expect(week.contains(CalendarDay.of(2026, 12, 27)), isTrue);
      expect(week.contains(CalendarDay.of(2026, 12, 28)), isFalse);
      expect(KakeboPeriod(KakeboView.year, anchor).days, hasLength(365));
    });

    test('a day charts the 30 days ending on it, others chart themselves', () {
      expect(
        KakeboPeriod(KakeboView.day, anchor).chartStart,
        CalendarDay.of(2026, 11, 24),
      );
      expect(
        KakeboPeriod(KakeboView.month, anchor).chartStart,
        CalendarDay.of(2026, 12, 1),
      );
    });

    test('withView keeps the anchor', () {
      final period = KakeboPeriod(KakeboView.month, anchor).withView(
        KakeboView.week,
      );

      expect(period, KakeboPeriod(KakeboView.week, anchor));
    });
  });
}
