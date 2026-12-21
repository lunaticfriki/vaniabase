import 'package:core/modules/kakebo/domain/errors/kakebo_errors.dart';
import 'package:core/modules/kakebo/domain/value_objects/calendar_day.dart';
import 'package:core/modules/kakebo/domain/value_objects/category_kind.dart';
import 'package:core/modules/kakebo/domain/value_objects/money.dart';
import 'package:core/modules/kakebo/domain/value_objects/movement_amount.dart';
import 'package:core/modules/kakebo/domain/value_objects/movement_kind.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:frontend/modules/kakebo/application/movement/validate_movement_input_util.dart';

import 'kakebo_read_model_mother.dart';

void main() {
  final day = CalendarDay.of(2026, 12, 21);

  group('validateMovementInputUtil', () {
    test('builds the input with cents, trimmed concept and category', () {
      final input = validateMovementInputUtil(
        kind: MovementKind.expense,
        day: day,
        amount: '12,50',
        accountId: 'a',
        toAccountId: 'b',
        category: KakeboReadModelMother.category(),
        concept: '  Bread ',
      );

      expect(input.amountCents, 1250);
      expect(input.accountId, 'a');
      expect(input.toAccountId, isNull);
      expect(input.categoryId, 'cat');
      expect(input.concept, 'Bread');
    });

    test('a transfer keeps both accounts and no category', () {
      final input = validateMovementInputUtil(
        kind: MovementKind.transfer,
        day: day,
        amount: '5',
        accountId: 'a',
        toAccountId: 'b',
      );

      expect(input.toAccountId, 'b');
      expect(input.categoryId, isNull);
    });

    test('rejects what the domain rejects', () {
      expect(
        () => validateMovementInputUtil(
          kind: MovementKind.expense,
          day: day,
          amount: 'abc',
          accountId: 'a',
        ),
        throwsA(isA<InvalidMoneyError>()),
      );
      expect(
        () => validateMovementInputUtil(
          kind: MovementKind.expense,
          day: day,
          amount: '0',
          accountId: 'a',
        ),
        throwsA(isA<NonPositiveMovementAmountError>()),
      );
      expect(
        () => validateMovementInputUtil(
          kind: MovementKind.transfer,
          day: day,
          amount: '1',
          accountId: 'a',
          toAccountId: 'a',
        ),
        throwsA(isA<TransferToSameAccountError>()),
      );
      expect(
        () => validateMovementInputUtil(
          kind: MovementKind.income,
          day: day,
          amount: '1',
          accountId: 'a',
          category: KakeboReadModelMother.category(kind: CategoryKind.expense),
        ),
        throwsA(isA<CategoryKindMismatchError>()),
      );
    });

    test('needs an account', () {
      expect(
        () => validateMovementInputUtil(
          kind: MovementKind.expense,
          day: day,
          amount: '1',
          accountId: null,
        ),
        throwsA(isA<MissingAccountError>()),
      );
    });
  });
}
