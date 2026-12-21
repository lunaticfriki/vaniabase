import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:core/modules/kakebo/domain/value_objects/account_color.dart';
import 'package:core/modules/kakebo/domain/value_objects/calendar_day.dart';
import 'package:core/modules/kakebo/domain/value_objects/category_kind.dart';
import 'package:core/modules/kakebo/domain/value_objects/movement_kind.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:frontend/modules/kakebo/application/movement/movement_input.dart';
import 'package:frontend/modules/kakebo/infrastructure/acl/kakebo_mapper.dart';

void main() {
  final created = DateTime(2026, 11, 1, 10);

  group('KakeboMapper', () {
    test('maps an account', () {
      final account = KakeboMapper.toAccount('a1', {
        'name': 'Checking',
        'color': 'teal',
        'opening_balance_cents': 12345,
        'created_at': Timestamp.fromDate(created),
      });

      expect(account.id, 'a1');
      expect(account.name, 'Checking');
      expect(account.color, AccountColor.teal);
      expect(account.openingBalanceCents, 12345);
      expect(account.createdAt, created);
    });

    test('maps a category and a movement', () {
      final category = KakeboMapper.toCategory('c1', {
        'name': 'Salary',
        'kind': 'income',
      });
      final movement = KakeboMapper.toMovement('m1', {
        'kind': 'income',
        'date': '2026-12-21',
        'amount_cents': 250000,
        'account_id': 'a1',
        'category_id': 'c1',
        'concept': 'December',
      });

      expect(category.kind, CategoryKind.income);
      expect(movement.kind, MovementKind.income);
      expect(movement.day, CalendarDay.of(2026, 12, 21));
      expect(movement.amountCents, 250000);
      expect(movement.categoryId, 'c1');
      expect(movement.concept, 'December');
    });

    test('a transfer keeps its destination and drops any category', () {
      final movement = KakeboMapper.toMovement('m1', {
        'kind': 'transfer',
        'date': '2026-12-21',
        'amount_cents': 100,
        'account_id': 'a',
        'to_account_id': 'b',
        'category_id': 'c',
      });

      expect(movement.toAccountId, 'b');
      expect(movement.categoryId, isNull);
    });

    test('falls back to defaults for missing or unknown fields', () {
      final account = KakeboMapper.toAccount('a', {'color': 'red'});
      final category = KakeboMapper.toCategory('c', {'kind': 'gift'});
      final movement = KakeboMapper.toMovement('m', {
        'kind': 'gift',
        'date': '21/12/2026',
        'amount_cents': -300,
        'to_account_id': 'b',
      });

      expect(account.color, AccountColor.purple);
      expect(account.openingBalanceCents, 0);
      expect(category.kind, CategoryKind.expense);
      expect(movement.kind, MovementKind.expense);
      expect(movement.day, CalendarDay.of(1970, 1, 1));
      expect(movement.amountCents, 300);
      expect(movement.accountId, '');
      expect(movement.toAccountId, isNull);
    });

    test('writes a movement input as document fields', () {
      final data = KakeboMapper.fromMovementInput(
        MovementInput(
          kind: MovementKind.transfer,
          day: CalendarDay.of(2026, 1, 2),
          amountCents: 500,
          accountId: 'a',
          toAccountId: 'b',
        ),
      );

      expect(data, {
        'kind': 'transfer',
        'date': '2026-01-02',
        'amount_cents': 500,
        'account_id': 'a',
        'to_account_id': 'b',
        'category_id': null,
        'concept': '',
      });
    });
  });
}
