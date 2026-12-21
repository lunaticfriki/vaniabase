import 'package:core/modules/kakebo/domain/entities/bank_account.dart';
import 'package:core/modules/kakebo/domain/value_objects/account_color.dart';
import 'package:core/modules/kakebo/domain/value_objects/account_id.dart';
import 'package:core/modules/kakebo/domain/value_objects/account_name.dart';
import 'package:core/modules/kakebo/domain/value_objects/money.dart';
import 'package:test/test.dart';

import '../../../identity/domain/entities/user_mother.dart';
import 'kakebo_mother.dart';

void main() {
  group('BankAccount', () {
    test('create starts at a zero opening balance unless given one', () {
      final account = BankAccount.create(
        ownerId: UserMother.random().id,
        name: AccountName.create('Savings'),
        color: AccountColor.green,
      );

      expect(account.openingBalance, Money.zero());
      expect(account.createdAt, account.updatedAt);
      expect(BankAccountMother.checking(openingCents: 500).openingBalance,
          Money.cents(500));
    });

    test('rename, recolor and changeOpeningBalance update the account', () {
      final account = BankAccountMother.checking();

      account.rename(AccountName.create('Main'));
      account.recolor(AccountColor.orange);
      account.changeOpeningBalance(Money.cents(-300));

      expect(account.name, AccountName.create('Main'));
      expect(account.color, AccountColor.orange);
      expect(account.openingBalance, Money.cents(-300));
    });

    test('setting the same values is not an edit', () {
      final account = BankAccountMother.checking();
      final before = account.updatedAt;

      account.rename(account.name);
      account.recolor(account.color);
      account.changeOpeningBalance(account.openingBalance);

      expect(account.updatedAt, same(before));
    });

    test('empty returns the neutral instance', () {
      final account = BankAccount.empty();

      expect(account.id, AccountId.empty());
      expect(account.name, AccountName.empty());
    });

    test('isOwnedBy compares the owner', () {
      final owner = UserMother.random().id;
      final account = BankAccount.create(
        ownerId: owner,
        name: AccountName.create('Savings'),
        color: AccountColor.green,
      );

      expect(account.isOwnedBy(owner), isTrue);
      expect(account.isOwnedBy(UserMother.random().id), isFalse);
    });
  });
}
