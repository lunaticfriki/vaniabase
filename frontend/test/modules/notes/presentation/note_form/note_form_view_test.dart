import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:frontend/modules/notes/presentation/note_form/note_form_view.dart';

import '../../application/folder/note_folder_read_model_mother.dart';

typedef _Submitted = ({
  String folderId,
  String title,
  String body,
  bool pinned,
});

void main() {
  final folders = [
    NoteFolderReadModelMother.random(id: 'f1', name: 'Inbox'),
    NoteFolderReadModelMother.random(id: 'f2', name: 'Recipes'),
  ];

  Future<List<_Submitted>> pump(
    WidgetTester tester, {
    NoteFormInitialValues initial = const NoteFormInitialValues(folderId: 'f1'),
    VoidCallback? onDelete,
    String? errorMessage,
  }) async {
    final submitted = <_Submitted>[];
    tester.view.physicalSize = const Size(1000, 1400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: NoteFormView(
            formTitle: 'New note',
            submitLabel: 'Create note',
            folders: folders,
            initial: initial,
            isSubmitting: false,
            errorMessage: errorMessage,
            onSubmit:
                ({
                  required folderId,
                  required title,
                  required body,
                  required pinned,
                }) => submitted.add((
                  folderId: folderId,
                  title: title,
                  body: body,
                  pinned: pinned,
                )),
            onCancel: () {},
            onDelete: onDelete,
          ),
        ),
      ),
    );
    return submitted;
  }

  group('NoteFormView', () {
    testWidgets('submits what was typed, in the chosen folder, pinned', (
      tester,
    ) async {
      final submitted = await pump(tester);

      await tester.enterText(
        find.byKey(const ValueKey('note-form-title')),
        'Paella',
      );
      await tester.enterText(
        find.byKey(const ValueKey('note-form-body')),
        'Rice\nSaffron',
      );
      await tester.tap(find.byKey(const ValueKey('note-form-pin')));
      await tester.tap(find.byKey(const ValueKey('note-form-folder')));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Recipes').last);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Create note'));
      await tester.pump();

      expect(submitted, [
        (folderId: 'f2', title: 'Paella', body: 'Rice\nSaffron', pinned: true),
      ]);
    });

    testWidgets('does not submit without a title', (tester) async {
      final submitted = await pump(tester);

      await tester.tap(find.text('Create note'));
      await tester.pump();

      expect(submitted, isEmpty);
      expect(find.text('A note needs a title'), findsOneWidget);
    });

    testWidgets('starts from the initial values', (tester) async {
      await pump(
        tester,
        initial: const NoteFormInitialValues(
          folderId: 'f2',
          title: 'Paella',
          body: 'Rice',
          pinned: true,
        ),
      );

      expect(find.text('Paella'), findsOneWidget);
      expect(find.text('Rice'), findsOneWidget);
      expect(find.text('Recipes'), findsOneWidget);
      expect(find.byTooltip('Unpin'), findsOneWidget);
    });

    testWidgets('delete is only offered when onDelete is given', (
      tester,
    ) async {
      await pump(tester);
      expect(find.text('Delete'), findsNothing);

      var deleted = false;
      await pump(tester, onDelete: () => deleted = true);
      await tester.tap(find.text('Delete'));

      expect(deleted, isTrue);
    });

    testWidgets('shows the submit error', (tester) async {
      await pump(tester, errorMessage: 'permission denied');

      expect(find.text('permission denied'), findsOneWidget);
    });
  });
}
