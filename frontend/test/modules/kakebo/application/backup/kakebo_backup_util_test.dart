import 'dart:convert';

import 'package:core/modules/kakebo/domain/value_objects/account_color.dart';
import 'package:core/modules/kakebo/domain/value_objects/calendar_day.dart';
import 'package:core/modules/kakebo/domain/value_objects/category_kind.dart';
import 'package:core/modules/kakebo/domain/value_objects/movement_kind.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:frontend/modules/kakebo/application/account/bank_account_read_model.dart';
import 'package:frontend/modules/kakebo/application/backup/kakebo_backup_read_service.dart';
import 'package:frontend/modules/kakebo/application/backup/kakebo_backup_util.dart';
import 'package:frontend/modules/kakebo/application/category/movement_category_read_model.dart';
import 'package:frontend/modules/kakebo/application/movement/movement_read_model.dart';

import '../kakebo_read_model_mother.dart';

class _FakeReadService implements KakeboBackupReadService {
  _FakeReadService({
    this.accounts = const [],
    this.categories = const [],
    this.movements = const [],
  });

  final List<BankAccountReadModel> accounts;
  final List<MovementCategoryReadModel> categories;
  final List<MovementReadModel> movements;

  @override
  Future<List<BankAccountReadModel>> fetchAllAccounts() async => accounts;

  @override
  Future<List<MovementCategoryReadModel>> fetchAllCategories() async =>
      categories;

  @override
  Future<List<MovementReadModel>> fetchAllMovements() async => movements;
}

Map<String, dynamic> _decode(List<int> bytes) =>
    jsonDecode(utf8.decode(bytes)) as Map<String, dynamic>;

void main() {
  final exportedAt = DateTime.utc(2026, 12, 21);

  test('serialises accounts, categories and movements', () {
    final file = buildKakeboBackup(
      accounts: [
        KakeboReadModelMother.account(
          color: AccountColor.teal,
          openingCents: 12345,
          createdAt: DateTime.utc(2026, 1, 1),
        ),
      ],
      categories: [KakeboReadModelMother.category(kind: CategoryKind.income)],
      movements: [
        KakeboReadModelMother.movement(
          kind: MovementKind.transfer,
          day: CalendarDay.of(2026, 3, 4),
          cents: 2500,
          toAccountId: 'b',
          concept: 'Savings',
          createdAt: DateTime.utc(2026, 3, 4, 8),
        ),
      ],
      exportedAt: exportedAt,
    );

    final json = _decode(file.bytes);
    expect(json['module'], 'kakebo');
    expect(json['accounts'], [
      {
        'id': 'a',
        'name': 'Checking',
        'color': 'teal',
        'openingBalanceCents': 12345,
        'createdAt': '2026-01-01T00:00:00.000Z',
      },
    ]);
    expect((json['categories'] as List).single, {
      'id': 'cat',
      'name': 'Groceries',
      'kind': 'income',
      'createdAt': isA<String>(),
    });
    expect(json['movements'], [
      {
        'id': 'm',
        'kind': 'transfer',
        'day': '2026-03-04',
        'amountCents': 2500,
        'accountId': 'a',
        'toAccountId': 'b',
        'categoryId': null,
        'concept': 'Savings',
        'createdAt': '2026-03-04T08:00:00.000Z',
      },
    ]);
    expect(json['counts'], {'accounts': 1, 'categories': 1, 'movements': 1});
    expect(file.fileName, 'vaniabase-kakebo-2026-12-21.json');
  });

  test('loads everything from the read service, movements by day', () async {
    final file = await loadKakeboBackup(
      _FakeReadService(
        accounts: [KakeboReadModelMother.account()],
        categories: [KakeboReadModelMother.category()],
        movements: [
          KakeboReadModelMother.movement(
            id: 'later',
            day: CalendarDay.of(2026, 6, 1),
          ),
          KakeboReadModelMother.movement(
            id: 'earlier',
            day: CalendarDay.of(2026, 2, 1),
          ),
        ],
      ),
      now: exportedAt,
    );

    final ids = (_decode(file.bytes)['movements'] as List).map((m) => m['id']);
    expect(ids, ['earlier', 'later']);
    expect(file.recordCount, 4);
  });
}
