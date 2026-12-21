import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:frontend/shared/backup/backup_file.dart';
import 'package:frontend/shared/backup/download_all_backups_util.dart';

BackupFile _file(String slug, int count) => BackupFile(
  fileName: 'vaniabase-$slug-2026-12-21.json',
  bytes: Uint8List.fromList([1, 2, 3]),
  recordCount: count,
);

final _database = _file('database', 3);
final _notes = _file('notes', 2);
final _tasks = _file('tasks', 1);

Widget _app(void Function(BuildContext context) onPressed) {
  return MaterialApp(
    home: Scaffold(
      body: Builder(
        builder: (context) => TextButton(
          onPressed: () => onPressed(context),
          child: const Text('go'),
        ),
      ),
    ),
  );
}

void main() {
  testWidgets('saves every module as its own file, in order', (tester) async {
    final saved = <BackupFile>[];
    await tester.pumpWidget(
      _app(
        (context) => downloadAllBackupsWithFeedback(
          context,
          loads: [
            () async => _database,
            () async => _notes,
            () async => _tasks,
          ],
          save: (file) async {
            saved.add(file);
            return true;
          },
        ),
      ),
    );

    await tester.tap(find.text('go'));
    await tester.pumpAndSettle();

    expect(saved, [_database, _notes, _tasks]);
    expect(
      find.text('Downloaded all data: 3 files, 6 records.'),
      findsOneWidget,
    );
  });

  testWidgets('only counts the files whose save dialog was confirmed', (
    tester,
  ) async {
    await tester.pumpWidget(
      _app(
        (context) => downloadAllBackupsWithFeedback(
          context,
          loads: [() async => _database, () async => _notes],
          save: (file) async => file == _notes,
        ),
      ),
    );

    await tester.tap(find.text('go'));
    await tester.pumpAndSettle();

    expect(
      find.text('Downloaded all data: 1 file, 2 records.'),
      findsOneWidget,
    );
  });

  testWidgets('says nothing when every save dialog is cancelled', (
    tester,
  ) async {
    await tester.pumpWidget(
      _app(
        (context) => downloadAllBackupsWithFeedback(
          context,
          loads: [() async => _database, () async => _notes],
          save: (_) async => false,
        ),
      ),
    );

    await tester.tap(find.text('go'));
    await tester.pumpAndSettle();

    expect(find.textContaining('Downloaded'), findsNothing);
    expect(find.textContaining('Could not'), findsNothing);
  });

  testWidgets('saves nothing when any module fails to load', (tester) async {
    var saveCalled = false;
    await tester.pumpWidget(
      _app(
        (context) => downloadAllBackupsWithFeedback(
          context,
          loads: [
            () async => _database,
            () async => throw StateError('offline'),
          ],
          save: (_) async {
            saveCalled = true;
            return true;
          },
        ),
      ),
    );

    await tester.tap(find.text('go'));
    await tester.pumpAndSettle();

    expect(saveCalled, isFalse);
    expect(find.text('Could not download all data.'), findsOneWidget);
  });

  testWidgets('keeps saving the rest when one file fails to save', (
    tester,
  ) async {
    final saved = <BackupFile>[];
    await tester.pumpWidget(
      _app(
        (context) => downloadAllBackupsWithFeedback(
          context,
          loads: [
            () async => _database,
            () async => _notes,
            () async => _tasks,
          ],
          save: (file) async {
            if (file == _notes) throw StateError('disk full');
            saved.add(file);
            return true;
          },
        ),
      ),
    );

    await tester.tap(find.text('go'));
    await tester.pumpAndSettle();

    expect(saved, [_database, _tasks]);
    expect(
      find.text('Downloaded 2 of 3 files; some could not be saved.'),
      findsOneWidget,
    );
  });
}
