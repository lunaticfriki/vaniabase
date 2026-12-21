import 'package:core/modules/identity/domain/value_objects/user_id.dart';
import 'package:core/modules/kakebo/domain/value_objects/account_color.dart';
import 'package:core/modules/kakebo/domain/value_objects/account_id.dart';
import 'package:core/modules/kakebo/domain/value_objects/account_name.dart';
import 'package:core/modules/kakebo/domain/value_objects/money.dart';
import 'package:core/shared/value_objects/timestamp.dart';

class BankAccount {
  BankAccount._(
    this.id,
    this.ownerId,
    this.createdAt,
    this._name,
    this._color,
    this._openingBalance,
    this._updatedAt,
  );

  factory BankAccount.create({
    required UserId ownerId,
    required AccountName name,
    required AccountColor color,
    Money? openingBalance,
  }) {
    final now = Timestamp.now();
    return BankAccount._(
      AccountId.generate(),
      ownerId,
      now,
      name,
      color,
      openingBalance ?? Money.zero(),
      now,
    );
  }

  factory BankAccount.fromPersistence({
    required AccountId id,
    required UserId ownerId,
    required AccountName name,
    required AccountColor color,
    required Money openingBalance,
    required Timestamp createdAt,
    required Timestamp updatedAt,
  }) {
    return BankAccount._(
      id,
      ownerId,
      createdAt,
      name,
      color,
      openingBalance,
      updatedAt,
    );
  }

  factory BankAccount.empty() {
    final now = Timestamp.empty();
    return BankAccount._(
      AccountId.empty(),
      UserId.empty(),
      now,
      AccountName.empty(),
      AccountColor.purple,
      Money.zero(),
      now,
    );
  }

  final AccountId id;
  final UserId ownerId;
  final Timestamp createdAt;

  AccountName _name;
  AccountColor _color;
  Money _openingBalance;
  Timestamp _updatedAt;

  AccountName get name => _name;
  AccountColor get color => _color;
  Money get openingBalance => _openingBalance;
  Timestamp get updatedAt => _updatedAt;

  void rename(AccountName name) {
    if (name == _name) return;
    _name = name;
    _updatedAt = Timestamp.now();
  }

  void recolor(AccountColor color) {
    if (color == _color) return;
    _color = color;
    _updatedAt = Timestamp.now();
  }

  void changeOpeningBalance(Money openingBalance) {
    if (openingBalance == _openingBalance) return;
    _openingBalance = openingBalance;
    _updatedAt = Timestamp.now();
  }

  bool isOwnedBy(UserId userId) => ownerId == userId;

  @override
  bool operator ==(Object other) => other is BankAccount && other.id == id;

  @override
  int get hashCode => id.hashCode;
}
