import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:frontend/modules/notes/presentation/notes_shell/note_folder_sidebar_view.dart';

import '../../application/folder/note_folder_read_model_mother.dart';

void main() {
  final folders = [
    NoteFolderReadModelMother.random(id: 'f1', name: 'test folder'),
    NoteFolderReadModelMother.random(id: 'f2', name: 'Recipes'),
  ];

  Future<void> pump(
    WidgetTester tester, {
    ValueChanged<String>? onSelected,
    VoidCallback? onNewFolder,
  }) {
    return tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SizedBox(
            width: noteFolderSidebarWidth,
            child: NoteFolderSidebarView(
              folders: folders,
              selectedFolderId: 'f1',
              onFolderSelected: onSelected ?? (_) {},
              onNewFolder: onNewFolder ?? () {},
            ),
          ),
        ),
      ),
    );
  }

  group('NoteFolderSidebarView', () {
    testWidgets('shows its label and every folder name', (tester) async {
      await pump(tester);

      expect(find.text('Folders'), findsOneWidget);
      final name = find.descendant(
        of: find.byKey(const ValueKey('folder-f1')),
        matching: find.text('test folder'),
      );
      expect(name, findsOneWidget);
      expect(tester.getSize(name).width, greaterThan(0));
      expect(find.text('Recipes'), findsOneWidget);
    });

    testWidgets('tapping a folder reports its id', (tester) async {
      String? selected;
      await pump(tester, onSelected: (id) => selected = id);

      await tester.tap(find.text('Recipes'));

      expect(selected, 'f2');
    });

    testWidgets('the new-folder button calls onNewFolder', (tester) async {
      var tapped = false;
      await pump(tester, onNewFolder: () => tapped = true);

      await tester.tap(find.byKey(const ValueKey('new-folder')));

      expect(tapped, isTrue);
    });
  });
}
