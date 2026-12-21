import 'package:core/modules/kakebo/domain/value_objects/account_color.dart';
import 'package:core/modules/kakebo/domain/value_objects/calendar_day.dart';
import 'package:core/modules/kakebo/domain/value_objects/category_kind.dart';
import 'package:core/modules/kakebo/domain/value_objects/movement_kind.dart';
import 'package:core/shared/errors/domain_error.dart';
import 'package:frontend/modules/kakebo/application/account/bank_account_read_model.dart';
import 'package:frontend/modules/kakebo/application/category/movement_category_read_model.dart';
import 'package:frontend/modules/kakebo/application/movement/movement_input.dart';
import 'package:frontend/modules/kakebo/application/movement/movement_read_model.dart';
import 'package:frontend/modules/kakebo/infrastructure/acl/firestore_date_util.dart';

class KakeboMapper {
  static BankAccountReadModel toAccount(String id, Map<String, dynamic> data) {
    return BankAccountReadModel(
      id: id,
      name: data['name'] as String? ?? '',
      color: _parseOr(data['color'], AccountColor.parse, AccountColor.purple),
      openingBalanceCents: _intOf(data['opening_balance_cents']),
      createdAt: firestoreDateUtil(data['created_at']),
    );
  }

  static MovementCategoryReadModel toCategory(
    String id,
    Map<String, dynamic> data,
  ) {
    return MovementCategoryReadModel(
      id: id,
      name: data['name'] as String? ?? '',
      kind: _parseOr(data['kind'], CategoryKind.parse, CategoryKind.expense),
      createdAt: firestoreDateUtil(data['created_at']),
    );
  }

  static MovementReadModel toMovement(String id, Map<String, dynamic> data) {
    final kind = _parseOr(
      data['kind'],
      MovementKind.parse,
      MovementKind.expense,
    );
    return MovementReadModel(
      id: id,
      kind: kind,
      day: _parseOr(data['date'], CalendarDay.parse, _epochDay),
      amountCents: _intOf(data['amount_cents']).abs(),
      accountId: data['account_id'] as String? ?? '',
      toAccountId: kind == MovementKind.transfer
          ? data['to_account_id'] as String?
          : null,
      categoryId: kind == MovementKind.transfer
          ? null
          : data['category_id'] as String?,
      concept: data['concept'] as String? ?? '',
      createdAt: firestoreDateUtil(data['created_at']),
    );
  }

  static Map<String, dynamic> fromMovementInput(MovementInput input) => {
    'kind': input.kind.name,
    'date': input.day.iso,
    'amount_cents': input.amountCents,
    'account_id': input.accountId,
    'to_account_id': input.toAccountId,
    'category_id': input.categoryId,
    'concept': input.concept,
  };

  static final _epochDay = CalendarDay.of(1970, 1, 1);

  static int _intOf(Object? value) => value is num ? value.round() : 0;

  static T _parseOr<T>(Object? value, T Function(String) parse, T fallback) {
    if (value is! String) return fallback;
    try {
      return parse(value);
    } on DomainError {
      return fallback;
    }
  }
}
