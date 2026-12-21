import 'package:core/modules/kakebo/domain/value_objects/calendar_day.dart';
import 'package:core/modules/kakebo/domain/value_objects/kakebo_period.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:frontend/modules/kakebo/presentation/kakebo_date_format_util.dart';
import 'package:frontend/modules/kakebo/presentation/kakebo_money_format_util.dart';

void main() {
  group('formatMoneyUtil', () {
    test('formats euros the Spanish way with a real minus', () {
      expect(formatMoneyUtil(0), '0,00 €');
      expect(formatMoneyUtil(123456789), '1.234.567,89 €');
      expect(formatMoneyUtil(-505), '\u22125,05 €');
      expect(formatMoneyUtil(1000, signed: true), '+10,00 €');
    });

    test('compacts large amounts', () {
      expect(formatMoneyCompactUtil(85000), '850');
      expect(formatMoneyCompactUtil(123400), '1,2k');
      expect(formatMoneyCompactUtil(100000), '1k');
      expect(formatMoneyCompactUtil(4560000), '46k');
      expect(formatMoneyCompactUtil(-250000000), '\u22122,5M');
      expect(formatMoneyCompactUtil(5000, signed: true), '+50');
    });

    test('formatAmountInputUtil writes what Money.parse reads', () {
      expect(formatAmountInputUtil(1250), '12,50');
      expect(formatAmountInputUtil(-5), '-0,05');
    });
  });

  group('formatPeriodTitleUtil', () {
    test('names each kind of period', () {
      final day = CalendarDay.of(2026, 12, 21);
      expect(
        formatPeriodTitleUtil(KakeboPeriod(KakeboView.day, day)),
        'Monday, 21 December 2026',
      );
      expect(
        formatPeriodTitleUtil(KakeboPeriod(KakeboView.week, day)),
        '21–27 Dec 2026',
      );
      expect(
        formatPeriodTitleUtil(
          KakeboPeriod(KakeboView.week, CalendarDay.of(2026, 12, 1)),
        ),
        '30 Nov – 6 Dec 2026',
      );
      expect(
        formatPeriodTitleUtil(
          KakeboPeriod(KakeboView.week, CalendarDay.of(2026, 12, 31)),
        ),
        '28 Dec 2026 – 3 Jan 2027',
      );
      expect(
        formatPeriodTitleUtil(KakeboPeriod(KakeboView.month, day)),
        'December 2026',
      );
      expect(formatPeriodTitleUtil(KakeboPeriod(KakeboView.year, day)), '2026');
    });
  });
}
