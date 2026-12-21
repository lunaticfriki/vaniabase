import 'package:core/modules/identity/domain/value_objects/user_id.dart';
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

class Movement {
  Movement._(
    this.id,
    this.ownerId,
    this.kind,
    this.createdAt,
    this._day,
    this._amount,
    this._accountId,
    this._toAccountId,
    this._categoryId,
    this._concept,
    this._updatedAt,
  ) {
    _ensureAccounts(_accountId, _toAccountId);
    if (kind == MovementKind.transfer && _categoryId != null) {
      throw TransferCannotBeCategorizedError();
    }
  }

  factory Movement.income({
    required UserId ownerId,
    required CalendarDay day,
    required MovementAmount amount,
    required AccountId accountId,
    CategoryId? categoryId,
    MovementConcept? concept,
  }) =>
      Movement._create(
        MovementKind.income,
        ownerId,
        day,
        amount,
        accountId,
        null,
        categoryId,
        concept,
      );

  factory Movement.expense({
    required UserId ownerId,
    required CalendarDay day,
    required MovementAmount amount,
    required AccountId accountId,
    CategoryId? categoryId,
    MovementConcept? concept,
  }) =>
      Movement._create(
        MovementKind.expense,
        ownerId,
        day,
        amount,
        accountId,
        null,
        categoryId,
        concept,
      );

  factory Movement.transfer({
    required UserId ownerId,
    required CalendarDay day,
    required MovementAmount amount,
    required AccountId fromAccountId,
    required AccountId toAccountId,
    MovementConcept? concept,
  }) =>
      Movement._create(
        MovementKind.transfer,
        ownerId,
        day,
        amount,
        fromAccountId,
        toAccountId,
        null,
        concept,
      );

  factory Movement._create(
    MovementKind kind,
    UserId ownerId,
    CalendarDay day,
    MovementAmount amount,
    AccountId accountId,
    AccountId? toAccountId,
    CategoryId? categoryId,
    MovementConcept? concept,
  ) {
    final now = Timestamp.now();
    return Movement._(
      MovementId.generate(),
      ownerId,
      kind,
      now,
      day,
      amount,
      accountId,
      toAccountId,
      categoryId,
      concept ?? MovementConcept.empty(),
      now,
    );
  }

  factory Movement.fromPersistence({
    required MovementId id,
    required UserId ownerId,
    required MovementKind kind,
    required CalendarDay day,
    required MovementAmount amount,
    required AccountId accountId,
    AccountId? toAccountId,
    CategoryId? categoryId,
    required MovementConcept concept,
    required Timestamp createdAt,
    required Timestamp updatedAt,
  }) {
    return Movement._(
      id,
      ownerId,
      kind,
      createdAt,
      day,
      amount,
      accountId,
      toAccountId,
      categoryId,
      concept,
      updatedAt,
    );
  }

  final MovementId id;
  final UserId ownerId;
  final MovementKind kind;
  final Timestamp createdAt;

  CalendarDay _day;
  MovementAmount _amount;
  AccountId _accountId;
  AccountId? _toAccountId;
  CategoryId? _categoryId;
  MovementConcept _concept;
  Timestamp _updatedAt;

  CalendarDay get day => _day;
  MovementAmount get amount => _amount;
  AccountId get accountId => _accountId;
  AccountId? get toAccountId => _toAccountId;
  CategoryId? get categoryId => _categoryId;
  MovementConcept get concept => _concept;
  Timestamp get updatedAt => _updatedAt;

  bool get isTransfer => kind == MovementKind.transfer;

  void _ensureAccounts(AccountId accountId, AccountId? toAccountId) {
    if (!isTransfer) return;
    if (toAccountId == null || toAccountId == accountId) {
      throw TransferToSameAccountError();
    }
  }

  Money effectOn(AccountId account) => Money.cents(
        _amount.cents *
            kind.effectSign(
              isSource: account == _accountId,
              isDestination: account == _toAccountId,
            ),
      );

  bool involves(AccountId account) =>
      account == _accountId || account == _toAccountId;

  void reschedule(CalendarDay day) {
    if (day == _day) return;
    _day = day;
    _touch();
  }

  void changeAmount(MovementAmount amount) {
    if (amount == _amount) return;
    _amount = amount;
    _touch();
  }

  void describe(MovementConcept concept) {
    if (concept == _concept) return;
    _concept = concept;
    _touch();
  }

  void categorize(CategoryId? categoryId) {
    if (categoryId == _categoryId) return;
    if (isTransfer && categoryId != null) {
      throw TransferCannotBeCategorizedError();
    }
    _categoryId = categoryId;
    _touch();
  }

  void moveToAccounts(AccountId accountId, {AccountId? toAccountId}) {
    final target = isTransfer ? toAccountId : null;
    if (accountId == _accountId && target == _toAccountId) return;
    _ensureAccounts(accountId, target);
    _accountId = accountId;
    _toAccountId = target;
    _touch();
  }

  void _touch() => _updatedAt = Timestamp.now();

  bool isOwnedBy(UserId userId) => ownerId == userId;

  @override
  bool operator ==(Object other) => other is Movement && other.id == id;

  @override
  int get hashCode => id.hashCode;
}
