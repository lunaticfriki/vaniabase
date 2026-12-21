import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:frontend/shared/backup/backup_file_util.dart';

void main() {
  group('buildBackupFileName', () {
    test('prefixes the app, names the module and stamps the day', () {
      expect(
        buildBackupFileName('notes', DateTime(2026, 3, 7, 23, 59)),
        'vaniabase-notes-2026-03-07.json',
      );
    });
  });

  group('backupTimestamp', () {
    test('serialises in UTC ISO-8601', () {
      expect(
        backupTimestamp(DateTime.utc(2026, 12, 21, 10, 30)),
        '2026-12-21T10:30:00.000Z',
      );
    });
  });

  group('buildBackupFile', () {
    final exportedAt = DateTime.utc(2026, 12, 21, 9);

    test('wraps the collections in a versioned envelope with counts', () {
      final file = buildBackupFile(
        module: 'kakebo',
        fileSlug: 'kakebo',
        collections: {
          'accounts': [
            {'id': 'a'},
          ],
          'movements': [
            {'id': 'm1'},
            {'id': 'm2'},
          ],
        },
        exportedAt: exportedAt,
      );

      final json = jsonDecode(utf8.decode(file.bytes)) as Map<String, dynamic>;
      expect(json['app'], 'vaniabase');
      expect(json['module'], 'kakebo');
      expect(json['version'], backupFormatVersion);
      expect(json['exportedAt'], '2026-12-21T09:00:00.000Z');
      expect(json['counts'], {'accounts': 1, 'movements': 2});
      expect(json['movements'], [
        {'id': 'm1'},
        {'id': 'm2'},
      ]);
      expect(file.recordCount, 3);
      expect(file.fileName, 'vaniabase-kakebo-2026-12-21.json');
    });

    test('an empty module still produces a valid file', () {
      final file = buildBackupFile(
        module: 'tasks',
        fileSlug: 'tasks',
        collections: {'tasks': []},
        exportedAt: exportedAt,
      );

      final json = jsonDecode(utf8.decode(file.bytes)) as Map<String, dynamic>;
      expect(json['tasks'], isEmpty);
      expect(json['counts'], {'tasks': 0});
      expect(file.recordCount, 0);
    });
  });
}
