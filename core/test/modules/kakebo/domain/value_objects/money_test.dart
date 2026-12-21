import 'package:core/modules/kakebo/domain/value_objects/money.dart';
import 'package:test/test.dart';

void main() {
  group('Money', () {
    test('parse reads units and up to two decimals, with . or ,', () {
      expect(Money.parse('12').cents, 1200);
      expect(Money.parse('12.5').cents, 1250);
      expect(Money.parse('12,05').cents, 1205);
      expect(Money.parse(' -3,40 ').cents, -340);
      expect(Money.parse('+0.99').cents, 99);
    });

    test('parse rejects anything else', () {
      for (final value in ['', 'abc', '1.234', '1,2,3', '12.', '1 000x']) {
        expect(
          () => Money.parse(value),
          throwsA(isA<InvalidMoneyError>()),
          reason: value,
        );
      }
    });

    test('cents rejects amounts beyond the supported range', () {
      expect(
        () => Money.cents(Money.maxCents + 1),
        throwsA(isA<MoneyOutOfRangeError>()),
      );
    });

    test('adds, subtracts and negates', () {
      final a = Money.cents(1000);
      final b = Money.cents(250);

      expect((a + b).cents, 1250);
      expect((a - b).cents, 750);
      expect((-a).cents, -1000);
    });

    test('knows its sign', () {
      expect(Money.zero().isZero, isTrue);
      expect(Money.cents(1).isPositive, isTrue);
      expect(Money.cents(-1).isNegative, isTrue);
    });

    test('toString prints two decimals', () {
      expect(Money.cents(123456).toString(), '1234.56');
      expect(Money.cents(-5).toString(), '-0.05');
    });

    test('compares by cents', () {
      expect(Money.cents(5), Money.cents(5));
      expect(Money.cents(1).compareTo(Money.cents(2)), lessThan(0));
    });
  });
}
