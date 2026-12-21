import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:frontend/modules/catalog/application/backup/catalog_backup_read_service.dart';
import 'package:frontend/modules/catalog/application/backup/catalog_backup_util.dart';
import 'package:frontend/modules/catalog/application/item/item_read_model.dart';

ItemReadModel _item({String id = 'i1', int year = 1965, DateTime? createdAt}) {
  final created = createdAt ?? DateTime.utc(2026, 1, 1);
  return ItemReadModel(
    id: id,
    ownerId: 'owner',
    title: 'Dune',
    creator: const ['Frank Herbert'],
    publisher: 'Chilton Books',
    category: 'book',
    format: const ['hardcover'],
    tags: const ['sci-fi'],
    topic: 'Science Fiction',
    year: year,
    description: 'A desert planet epic',
    language: const ['en'],
    imageUrl: 'https://example.com/dune.jpg',
    completed: true,
    reference: 'ISBN-1',
    createdAt: created,
    updatedAt: created.add(const Duration(days: 1)),
  );
}

class _FakeReadService implements CatalogBackupReadService {
  _FakeReadService(this.items);

  final List<ItemReadModel> items;

  @override
  Future<List<ItemReadModel>> fetchAllItems() async => items;
}

Map<String, dynamic> _decode(List<int> bytes) =>
    jsonDecode(utf8.decode(bytes)) as Map<String, dynamic>;

void main() {
  final exportedAt = DateTime.utc(2026, 12, 21);

  test('serialises every item field, including ids and timestamps', () {
    final file = buildCatalogBackup([_item()], exportedAt: exportedAt);

    final json = _decode(file.bytes);
    expect(json['module'], 'catalog');
    expect(json['items'], [
      {
        'id': 'i1',
        'title': 'Dune',
        'creator': ['Frank Herbert'],
        'publisher': 'Chilton Books',
        'category': 'book',
        'format': ['hardcover'],
        'tags': ['sci-fi'],
        'topic': 'Science Fiction',
        'year': 1965,
        'description': 'A desert planet epic',
        'language': ['en'],
        'imageUrl': 'https://example.com/dune.jpg',
        'completed': true,
        'reference': 'ISBN-1',
        'createdAt': '2026-01-01T00:00:00.000Z',
        'updatedAt': '2026-01-02T00:00:00.000Z',
      },
    ]);
    expect(file.fileName, 'vaniabase-database-2026-12-21.json');
  });

  test('an unknown year is exported as null', () {
    final file = buildCatalogBackup([_item(year: 0)], exportedAt: exportedAt);

    expect((_decode(file.bytes)['items'] as List).single['year'], isNull);
  });

  test('loads every item from the read service, oldest first', () async {
    final file = await loadCatalogBackup(
      _FakeReadService([
        _item(id: 'new', createdAt: DateTime.utc(2026, 5)),
        _item(id: 'old', createdAt: DateTime.utc(2025, 5)),
      ]),
      now: exportedAt,
    );

    final ids = (_decode(file.bytes)['items'] as List).map((i) => i['id']);
    expect(ids, ['old', 'new']);
    expect(file.recordCount, 2);
  });
}
