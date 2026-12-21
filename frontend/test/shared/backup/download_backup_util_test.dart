import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:frontend/shared/backup/backup_file.dart';
import 'package:frontend/shared/backup/download_backup_util.dart';

final _file = BackupFile(
  fileName: 'vaniabase-tasks-2026-12-21.json',
  bytes: Uint8List.fromList([1, 2, 3]),
  recordCount: 2,
);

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
  testWidgets('saves the loaded file and reports how much was saved', (
    tester,
  ) async {
    BackupFile? saved;
    await tester.pumpWidget(
      _app(
        (context) => downloadBackupWithFeedback(
          context,
          label: 'tasks',
          load: () async => _file,
          save: (file) async {
            saved = file;
            return true;
          },
        ),
      ),
    );

    await tester.tap(find.text('go'));
    await tester.pumpAndSettle();

    expect(saved, same(_file));
    expect(find.text('Downloaded tasks: 2 records.'), findsOneWidget);
  });

  testWidgets('says nothing when the save dialog is cancelled', (tester) async {
    await tester.pumpWidget(
      _app(
        (context) => downloadBackupWithFeedback(
          context,
          label: 'tasks',
          load: () async => _file,
          save: (_) async => false,
        ),
      ),
    );

    await tester.tap(find.text('go'));
    await tester.pumpAndSettle();

    expect(find.textContaining('Downloaded'), findsNothing);
    expect(find.textContaining('Could not'), findsNothing);
  });

  testWidgets('reports a failure when loading the data fails', (tester) async {
    var saveCalled = false;
    await tester.pumpWidget(
      _app(
        (context) => downloadBackupWithFeedback(
          context,
          label: 'notes',
          load: () async => throw StateError('offline'),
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
    expect(find.text('Could not download notes data.'), findsOneWidget);
  });
}
