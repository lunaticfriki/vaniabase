import 'package:core/modules/kakebo/domain/entities/movement.dart';
import 'package:core/modules/kakebo/domain/errors/kakebo_errors.dart';
import 'package:core/modules/kakebo/domain/value_objects/account_id.dart';
import 'package:core/modules/kakebo/domain/value_objects/calendar_day.dart';
import 'package:core/modules/kakebo/domain/value_objects/category_id.dart';
import 'package:core/modules/kakebo/domain/value_objects/money.dart';
import 'package:core/modules/kakebo/domain/value_objects/movement_amount.dart';
import 'package:core/modules/kakebo/domain/value_objects/movement_concept.dart';
import 'package:core/modules/kakebo/domain/value_objects/movement_id.dart';
import 'package:core/modules/kakebo/domain/value_objects/movement_kind.dart';
import 'package:core/shared/value_objects/timestamp.dart';
import 'package:test/test.dart';

import '../../../identity/domain/entities/user_mother.dart';
import 'kakebo_mother.dart';

void main() {
  final a = AccountId.generate();
  final b = AccountId.generate();
  final c = AccountId.generate();

  group('Movement', () {
    test('an income adds to its account only', () {
      final income = MovementMother.income(accountId: a, cents: 1000);

      expect(income.kind, MovementKind.income);
      expect(income.effectOn(a), Money.cents(1000));
      expect(income.effectOn(b), Money.zero());
    });

    test('an expense takes from its account', () {
      final expense = MovementMother.expense(accountId: a, cents: 250);

      expect(expense.effectOn(a), Money.cents(-250));
    });

    test('a transfer moves money from one account to the other', () {
      final transfer = MovementMother.transfer(from: a, to: b, cents: 700);

      expect(transfer.effectOn(a), Money.cents(-700));
      expect(transfer.effectOn(b), Money.cents(700));
      expect(transfer.effectOn(c), Money.zero());
      expect(transfer.involves(b), isTrue);
      expect(transfer.involves(c), isFalse);
    });

    test('a transfer needs two different accounts', () {
      expect(
        () => MovementMother.transfer(from: a, to: a),
        throwsA(isA<TransferToSameAccountError>()),
      );
    });

    test('a transfer cannot be categorized', () {
      final transfer = MovementMother.transfer(from: a, to: b);

      expect(
        () => transfer.categorize(CategoryId.generate()),
        throwsA(isA<TransferCannotBeCategorizedError>()),
      );
      expect(
        () => Movement.fromPersistence(
          id: MovementId.generate(),
          ownerId: UserMother.random().id,
          kind: MovementKind.transfer,
          day: MovementMother.day,
          amount: MovementAmount.create(Money.cents(1)),
          accountId: a,
          toAccountId: b,
          categoryId: CategoryId.generate(),
          concept: MovementConcept.empty(),
          createdAt: Timestamp.now(),
          updatedAt: Timestamp.now(),
        ),
        throwsA(isA<TransferCannotBeCategorizedError>()),
      );
    });

    test('edits change the movement and bump updatedAt', () {
      final expense = MovementMother.expense(accountId: a);
      final category = CategoryId.generate();
      final day = CalendarDay.of(2026, 1, 2);

      expense.reschedule(day);
      expense.changeAmount(MovementAmount.create(Money.cents(99)));
      expense.describe(MovementConcept.create('Bread'));
      expense.categorize(category);
      expense.moveToAccounts(b);

      expect(expense.day, day);
      expect(expense.amount.cents, 99);
      expect(expense.concept.value, 'Bread');
      expect(expense.categoryId, category);
      expect(expense.accountId, b);
      expect(
          expense.updatedAt.value.isBefore(expense.createdAt.value), isFalse);
    });

    test('setting the same values is not an edit', () {
      final expense = MovementMother.expense(accountId: a);
      final before = expense.updatedAt;

      expense.reschedule(expense.day);
      expense.changeAmount(expense.amount);
      expense.describe(expense.concept);
      expense.categorize(null);
      expense.moveToAccounts(a);

      expect(expense.updatedAt, same(before));
    });

    test('moving a transfer keeps both accounts different', () {
      final transfer = MovementMother.transfer(from: a, to: b);

      transfer.moveToAccounts(c, toAccountId: a);

      expect(transfer.accountId, c);
      expect(transfer.toAccountId, a);
      expect(
        () => transfer.moveToAccounts(b, toAccountId: b),
        throwsA(isA<TransferToSameAccountError>()),
      );
    });

    test('moving an income ignores a destination account', () {
      final income = MovementMother.income(accountId: a);

      income.moveToAccounts(b, toAccountId: c);

      expect(income.accountId, b);
      expect(income.toAccountId, isNull);
    });
  });
}
