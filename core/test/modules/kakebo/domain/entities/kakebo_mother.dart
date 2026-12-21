import 'package:core/modules/kakebo/domain/entities/bank_account.dart';
import 'package:core/modules/kakebo/domain/entities/movement.dart';
import 'package:core/modules/kakebo/domain/entities/movement_category.dart';
import 'package:core/modules/kakebo/domain/value_objects/account_color.dart';
import 'package:core/modules/kakebo/domain/value_objects/account_id.dart';
import 'package:core/modules/kakebo/domain/value_objects/account_name.dart';
import 'package:core/modules/kakebo/domain/value_objects/calendar_day.dart';
import 'package:core/modules/kakebo/domain/value_objects/category_kind.dart';
import 'package:core/modules/kakebo/domain/value_objects/category_name.dart';
import 'package:core/modules/kakebo/domain/value_objects/money.dart';
import 'package:core/modules/kakebo/domain/value_objects/movement_amount.dart';

import '../../../identity/domain/entities/user_mother.dart';

class BankAccountMother {
  static BankAccount checking({int openingCents = 0}) => BankAccount.create(
        ownerId: UserMother.random().id,
        name: AccountName.create('Checking'),
        color: AccountColor.blue,
        openingBalance: Money.cents(openingCents),
      );
}

class MovementCategoryMother {
  static MovementCategory groceries() => MovementCategory.create(
        ownerId: UserMother.random().id,
        name: CategoryName.create('Groceries'),
        kind: CategoryKind.expense,
      );
}

class MovementMother {
  static final day = CalendarDay.of(2026, 12, 21);

  static Movement expense({AccountId? accountId, int cents = 1250}) =>
      Movement.expense(
        ownerId: UserMother.random().id,
        day: day,
        amount: MovementAmount.create(Money.cents(cents)),
        accountId: accountId ?? AccountId.generate(),
      );

  static Movement income({AccountId? accountId, int cents = 200000}) =>
      Movement.income(
        ownerId: UserMother.random().id,
        day: day,
        amount: MovementAmount.create(Money.cents(cents)),
        accountId: accountId ?? AccountId.generate(),
      );

  static Movement transfer({
    required AccountId from,
    required AccountId to,
    int cents = 5000,
  }) =>
      Movement.transfer(
        ownerId: UserMother.random().id,
        day: day,
        amount: MovementAmount.create(Money.cents(cents)),
        fromAccountId: from,
        toAccountId: to,
      );
}
