import 'package:core/modules/kakebo/domain/value_objects/account_color.dart';
import 'package:core/modules/kakebo/domain/value_objects/calendar_day.dart';
import 'package:core/modules/kakebo/domain/value_objects/category_kind.dart';
import 'package:core/modules/kakebo/domain/value_objects/movement_kind.dart';
import 'package:frontend/modules/kakebo/application/account/bank_account_read_model.dart';
import 'package:frontend/modules/kakebo/application/category/movement_category_read_model.dart';
import 'package:frontend/modules/kakebo/application/movement/movement_read_model.dart';

class KakeboReadModelMother {
  static final created = DateTime(2026, 1, 1);

  static BankAccountReadModel account({
    String id = 'a',
    String name = 'Checking',
    AccountColor color = AccountColor.blue,
    int openingCents = 0,
    DateTime? createdAt,
  }) => BankAccountReadModel(
    id: id,
    name: name,
    color: color,
    openingBalanceCents: openingCents,
    createdAt: createdAt ?? created,
  );

  static MovementCategoryReadModel category({
    String id = 'cat',
    String name = 'Groceries',
    CategoryKind kind = CategoryKind.expense,
  }) => MovementCategoryReadModel(
    id: id,
    name: name,
    kind: kind,
    createdAt: created,
  );

  static MovementReadModel movement({
    String id = 'm',
    MovementKind kind = MovementKind.expense,
    CalendarDay? day,
    int cents = 1000,
    String accountId = 'a',
    String? toAccountId,
    String? categoryId,
    String concept = '',
    DateTime? createdAt,
  }) => MovementReadModel(
    id: id,
    kind: kind,
    day: day ?? CalendarDay.of(2026, 12, 21),
    amountCents: cents,
    accountId: accountId,
    toAccountId: toAccountId,
    categoryId: categoryId,
    concept: concept,
    createdAt: createdAt ?? created,
  );
}
