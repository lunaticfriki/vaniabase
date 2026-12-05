import 'package:core/modules/notes/domain/value_objects/note_color.dart';
import 'package:core/modules/notes/domain/value_objects/note_importance.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:frontend/modules/notes/presentation/note_form/note_form_view.dart';
import 'package:pixelarticons/pixel.dart';

import '../../../../shared/rich_text_editor/fake_rich_text_editor.dart';
import '../../application/folder/note_folder_read_model_mother.dart';

typedef _Submitted = ({
  String folderId,
  String title,
  String body,
  bool pinned,
  NoteColor color,
  NoteImportance importance,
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
    VoidCallback? onBack,
    VoidCallback? onTogglePin,
    ValueChanged<NoteColor>? onColorChanged,
    ValueChanged<NoteImportance>? onImportanceChanged,
    NoteFormSubmit? onToggleLock,
    String? errorMessage,
    Size size = const Size(1000, 1400),
  }) async {
    final submitted = <_Submitted>[];
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: NoteFormView(
            formTitle: onToggleLock == null ? 'New note' : null,
            submitLabel: onToggleLock == null ? 'Create note' : 'Save',
            editor: FakeRichTextEditor(),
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
                  required color,
                  required importance,
                }) => submitted.add((
                  folderId: folderId,
                  title: title,
                  body: body,
                  pinned: pinned,
                  color: color,
                  importance: importance,
                )),
            onBack: onBack ?? () {},
            onDelete: onDelete,
            onTogglePin: onTogglePin,
            onColorChanged: onColorChanged,
            onImportanceChanged: onImportanceChanged,
            onToggleLock: onToggleLock,
          ),
        ),
      ),
    );
    return submitted;
  }

  group('NoteFormView', () {
    testWidgets(
      'submits what was typed, in the chosen folder, pinned, colored and with its importance',
      (tester) async {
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
        await tester.tap(find.byKey(const ValueKey('note-form-color')));
        await tester.pumpAndSettle();
        await tester.tap(find.byKey(const ValueKey('note-color-green')));
        await tester.pumpAndSettle();
        await tester.tap(find.byKey(const ValueKey('note-form-importance')));
        await tester.pumpAndSettle();
        await tester.tap(find.byKey(const ValueKey('note-importance-high')));
        await tester.pumpAndSettle();
        await tester.tap(find.byKey(const ValueKey('note-form-folder')));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Recipes').last);
        await tester.pumpAndSettle();
        await tester.tap(find.byTooltip('Create note'));
        await tester.pump();

        expect(submitted, [
          (
            folderId: 'f2',
            title: 'Paella',
            body: 'Rice\nSaffron',
            pinned: true,
            color: NoteColor.green,
            importance: NoteImportance.high,
          ),
        ]);
      },
    );

    testWidgets('does not submit without a title', (tester) async {
      final submitted = await pump(tester);

      await tester.tap(find.byTooltip('Create note'));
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
      expect(find.byTooltip('Delete'), findsNothing);

      var deleted = false;
      await pump(tester, onDelete: () => deleted = true);
      await tester.tap(find.byTooltip('Delete'));

      expect(deleted, isTrue);
    });

    testWidgets('the title is underlined only while typing in it', (
      tester,
    ) async {
      await pump(
        tester,
        initial: const NoteFormInitialValues(folderId: 'f1', title: 'Paella'),
      );
      InputDecorator decorator() => tester.widget(
        find.descendant(
          of: find.byKey(const ValueKey('note-form-title')),
          matching: find.byType(InputDecorator),
        ),
      );

      expect(decorator().isFocused, isFalse);
      expect(decorator().decoration.enabledBorder, InputBorder.none);
      expect(decorator().decoration.focusedBorder, isA<UnderlineInputBorder>());
    });

    testWidgets(
      'header: back on the left; date, folder and icons on the right',
      (tester) async {
        await pump(tester);

        expect(find.byType(DropdownButton<String>), findsNothing);
        final back = tester.getCenter(
          find.byKey(const ValueKey('note-form-back')),
        );
        final folder = tester.getCenter(find.text('Inbox'));
        final date = tester.getCenter(find.text('New note'));
        final pin = tester.getCenter(
          find.byKey(const ValueKey('note-form-pin')),
        );
        expect(folder.dy, closeTo(back.dy, 1));
        expect(date.dx, lessThan(folder.dx));
        expect(date.dx, greaterThan(back.dx));
        expect(pin.dy, greaterThan(back.dy));
        expect(
          tester.getTopRight(find.text('Inbox')).dx,
          closeTo(1000 - 16, 1),
        );
        expect(
          tester.getTopRight(find.byIcon(Pixel.save)).dx,
          closeTo(1000 - 16, 1),
        );
      },
    );

    testWidgets('offers a formatting toolbar over the body', (tester) async {
      await pump(tester);

      final toolbar = find.byKey(const ValueKey('note-form-toolbar'));
      expect(toolbar, findsOneWidget);
      expect(
        tester.getTopLeft(toolbar).dy,
        greaterThan(
          tester
              .getBottomLeft(find.byKey(const ValueKey('note-form-title')))
              .dy,
        ),
      );
      expect(
        tester.getTopLeft(toolbar).dy,
        lessThan(
          tester.getTopLeft(find.byKey(const ValueKey('note-form-body'))).dy,
        ),
      );
      expect(find.byTooltip('Bold'), findsOneWidget);
      expect(find.byTooltip('Text style'), findsOneWidget);
    });

    testWidgets('shows the submit error', (tester) async {
      await pump(tester, errorMessage: 'permission denied');

      expect(find.text('permission denied'), findsOneWidget);
    });

    group('an open note', () {
      const saved = NoteFormInitialValues(
        folderId: 'f1',
        title: 'Paella',
        body: 'Rice',
      );

      testWidgets('is editable right away; Save waits for a change', (
        tester,
      ) async {
        final submitted = await pump(
          tester,
          initial: saved,
          onToggleLock:
              ({
                required folderId,
                required title,
                required body,
                required pinned,
                required color,
                required importance,
              }) {},
        );
        IconButton save() =>
            tester.widget(find.byKey(const ValueKey('note-form-submit')));
        expect(save().onPressed, isNull);

        await tester.enterText(
          find.byKey(const ValueKey('note-form-body')),
          'Rice and saffron',
        );
        await tester.pump();
        expect(save().onPressed, isNotNull);
        await tester.tap(find.byTooltip('Save'));
        await tester.pump();

        expect(submitted.single.body, 'Rice and saffron');
      });

      testWidgets('saves with Ctrl+S / Cmd+S', (tester) async {
        final submitted = await pump(
          tester,
          initial: saved,
          onToggleLock:
              ({
                required folderId,
                required title,
                required body,
                required pinned,
                required color,
                required importance,
              }) {},
        );
        await tester.enterText(
          find.byKey(const ValueKey('note-form-body')),
          'Rice and saffron',
        );

        await tester.sendKeyDownEvent(LogicalKeyboardKey.controlLeft);
        await tester.sendKeyEvent(LogicalKeyboardKey.keyS);
        await tester.sendKeyUpEvent(LogicalKeyboardKey.controlLeft);
        await tester.pump();

        expect(submitted, hasLength(1));
      });

      testWidgets(
        'keeps its toolbar and title on top while a long note scrolls',
        (tester) async {
          await pump(
            tester,
            size: const Size(400, 700),
            initial: NoteFormInitialValues(
              folderId: 'f1',
              title: 'Long',
              body: List.filled(200, 'line').join('\n'),
            ),
            onToggleLock:
                ({
                  required folderId,
                  required title,
                  required body,
                  required pinned,
                  required color,
                  required importance,
                }) {},
          );

          await tester.drag(find.byType(ListView), const Offset(0, -3000));
          await tester.pumpAndSettle();

          final save = find.byKey(const ValueKey('note-form-submit'));
          expect(save, findsOneWidget);
          expect(tester.getTopLeft(save).dy, lessThan(80));
          final title = find.byKey(const ValueKey('note-form-title'));
          expect(title, findsOneWidget);
          expect(tester.getTopLeft(title).dy, lessThan(140));
        },
      );

      testWidgets('locking hands over what is in the form', (tester) async {
        final locked = <String>[];
        await pump(
          tester,
          initial: saved,
          onToggleLock:
              ({
                required folderId,
                required title,
                required body,
                required pinned,
                required color,
                required importance,
              }) => locked.add(body),
        );
        await tester.enterText(
          find.byKey(const ValueKey('note-form-body')),
          'Rice and saffron',
        );

        await tester.tap(find.byTooltip('Lock'));

        expect(locked, ['Rice and saffron']);
      });

      testWidgets(
        'when locked it is read-only, with nothing to save or delete',
        (tester) async {
          var unlocked = false;
          await pump(
            tester,
            initial: const NoteFormInitialValues(
              folderId: 'f1',
              title: 'Paella',
              body: 'Rice',
              locked: true,
            ),
            onDelete: () {},
            onToggleLock:
                ({
                  required folderId,
                  required title,
                  required body,
                  required pinned,
                  required color,
                  required importance,
                }) => unlocked = true,
          );

          TextField field(String key) => tester.widget<TextField>(
            find.descendant(
              of: find.byKey(ValueKey(key)),
              matching: find.byType(TextField),
              matchRoot: true,
            ),
          );
          expect(field('note-form-title').readOnly, isTrue);
          expect(field('note-form-body').readOnly, isTrue);
          expect(find.byKey(const ValueKey('note-form-submit')), findsNothing);
          expect(
            tester
                .widget<IconButton>(
                  find.byKey(const ValueKey('note-form-delete')),
                )
                .onPressed,
            isNull,
          );
          expect(find.textContaining('Locked'), findsOneWidget);
          expect(find.byKey(const ValueKey('note-form-toolbar')), findsNothing);

          await tester.tap(find.byTooltip('Unlock to edit'));
          expect(unlocked, isTrue);
        },
      );

      testWidgets('the pin is handed to onTogglePin when given', (
        tester,
      ) async {
        var toggled = 0;
        await pump(
          tester,
          initial: saved,
          onTogglePin: () => toggled++,
          onToggleLock:
              ({
                required folderId,
                required title,
                required body,
                required pinned,
                required color,
                required importance,
              }) {},
        );

        await tester.tap(find.byKey(const ValueKey('note-form-pin')));

        expect(toggled, 1);
      });

      testWidgets('the color is handed to onColorChanged when given', (
        tester,
      ) async {
        final chosen = <NoteColor>[];
        await pump(
          tester,
          initial: saved,
          onColorChanged: chosen.add,
          onToggleLock:
              ({
                required folderId,
                required title,
                required body,
                required pinned,
                required color,
                required importance,
              }) {},
        );

        await tester.tap(find.byKey(const ValueKey('note-form-color')));
        await tester.pumpAndSettle();
        await tester.tap(find.byKey(const ValueKey('note-color-blue')));
        await tester.pumpAndSettle();

        expect(chosen, [NoteColor.blue]);
        expect(
          tester
              .widget<IconButton>(
                find.byKey(const ValueKey('note-form-submit')),
              )
              .onPressed,
          isNull,
        );
      });

      testWidgets(
        'the importance is handed to onImportanceChanged when given',
        (tester) async {
          final chosen = <NoteImportance>[];
          await pump(
            tester,
            initial: saved,
            onImportanceChanged: chosen.add,
            onToggleLock:
                ({
                  required folderId,
                  required title,
                  required body,
                  required pinned,
                  required color,
                  required importance,
                }) {},
          );

          await tester.tap(find.byKey(const ValueKey('note-form-importance')));
          await tester.pumpAndSettle();
          await tester.tap(find.byKey(const ValueKey('note-importance-mid')));
          await tester.pumpAndSettle();

          expect(chosen, [NoteImportance.mid]);
          expect(
            tester
                .widget<IconButton>(
                  find.byKey(const ValueKey('note-form-submit')),
                )
                .onPressed,
            isNull,
          );
        },
      );

      testWidgets('going back with unsaved changes asks first', (tester) async {
        var wentBack = 0;
        await pump(
          tester,
          initial: saved,
          onBack: () => wentBack++,
          onToggleLock:
              ({
                required folderId,
                required title,
                required body,
                required pinned,
                required color,
                required importance,
              }) {},
        );
        await tester.enterText(
          find.byKey(const ValueKey('note-form-body')),
          'Changed',
        );

        await tester.tap(find.byKey(const ValueKey('note-form-back')));
        await tester.pumpAndSettle();
        expect(find.text('Discard changes?'), findsOneWidget);
        await tester.tap(find.text('Keep editing'));
        await tester.pumpAndSettle();
        expect(wentBack, 0);

        await tester.tap(find.byKey(const ValueKey('note-form-back')));
        await tester.pumpAndSettle();
        await tester.tap(find.byKey(const ValueKey('note-form-discard')));
        await tester.pumpAndSettle();
        expect(wentBack, 1);
      });
    });
  });
}
