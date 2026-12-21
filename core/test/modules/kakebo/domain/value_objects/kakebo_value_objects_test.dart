import 'package:core/modules/kakebo/domain/value_objects/account_color.dart';
import 'package:core/modules/kakebo/domain/value_objects/account_id.dart';
import 'package:core/modules/kakebo/domain/value_objects/account_name.dart';
import 'package:core/modules/kakebo/domain/value_objects/category_kind.dart';
import 'package:core/modules/kakebo/domain/value_objects/category_name.dart';
import 'package:core/modules/kakebo/domain/value_objects/money.dart';
import 'package:core/modules/kakebo/domain/value_objects/movement_amount.dart';
import 'package:core/modules/kakebo/domain/value_objects/movement_concept.dart';
import 'package:core/modules/kakebo/domain/value_objects/movement_kind.dart';
import 'package:test/test.dart';

void main() {
  group('AccountId', () {
    test('accepts a uuid v4 and rejects anything else', () {
      final id = AccountId.generate();

      expect(AccountId.create(id.value), id);
      expect(
        () => AccountId.create('nope'),
        throwsA(isA<InvalidAccountIdError>()),
      );
    });
  });

  group('AccountName', () {
    test('trims and accepts 1-50 characters', () {
      expect(AccountName.create('  Savings ').value, 'Savings');
      expect(
        () => AccountName.create('  '),
        throwsA(isA<InvalidAccountNameError>()),
      );
      expect(
        () => AccountName.create('x' * 51),
        throwsA(isA<InvalidAccountNameError>()),
      );
    });
  });

  group('CategoryName', () {
    test('trims and accepts 1-50 characters', () {
      expect(CategoryName.create(' Rent ').value, 'Rent');
      expect(
        () => CategoryName.create(''),
        throwsA(isA<InvalidCategoryNameError>()),
      );
    });
  });

  group('MovementConcept', () {
    test('may be empty but not longer than 200 characters', () {
      expect(MovementConcept.create('  ').isEmpty, isTrue);
      expect(MovementConcept.create(' Bread ').value, 'Bread');
      expect(
        () => MovementConcept.create('x' * 201),
        throwsA(isA<InvalidMovementConceptError>()),
      );
    });
  });

  group('MovementAmount', () {
    test('must be greater than zero', () {
      expect(MovementAmount.parse('3,50').cents, 350);
      for (final value in ['0', '-1']) {
        expect(
          () => MovementAmount.parse(value),
          throwsA(isA<NonPositiveMovementAmountError>()),
          reason: value,
        );
      }
      expect(
        () => MovementAmount.create(Money.zero()),
        throwsA(isA<NonPositiveMovementAmountError>()),
      );
    });
  });

  group('AccountColor', () {
    test('parse reads a name and rejects unknown ones', () {
      expect(AccountColor.parse('teal'), AccountColor.teal);
      expect(
        () => AccountColor.parse('red'),
        throwsA(isA<InvalidAccountColorError>()),
      );
    });

    test('firstUnused picks the first unused colour in the default order', () {
      expect(AccountColor.firstUnused([]), AccountColor.blue);
      expect(
        AccountColor.firstUnused([AccountColor.blue, AccountColor.magenta]),
        AccountColor.orange,
      );
      expect(AccountColor.firstUnused(AccountColor.values), AccountColor.blue);
      expect(
        AccountColor.defaultOrder.toSet(),
        AccountColor.values.toSet(),
      );
    });
  });

  group('kinds', () {
    test('parse their names and reject unknown ones', () {
      expect(CategoryKind.parse('income'), CategoryKind.income);
      expect(MovementKind.parse('transfer'), MovementKind.transfer);
      expect(
        () => CategoryKind.parse('transfer'),
        throwsA(isA<InvalidCategoryKindError>()),
      );
      expect(
        () => MovementKind.parse('gift'),
        throwsA(isA<InvalidMovementKindError>()),
      );
    });

    test('a movement kind knows which categories fit it', () {
      expect(MovementKind.income.categoryKind, CategoryKind.income);
      expect(MovementKind.expense.categoryKind, CategoryKind.expense);
      expect(MovementKind.transfer.categoryKind, isNull);
    });
  });
}
