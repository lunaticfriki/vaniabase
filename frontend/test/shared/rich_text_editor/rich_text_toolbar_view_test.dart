import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:frontend/shared/rich_text_editor/rich_text_document.dart';
import 'package:frontend/shared/rich_text_editor/rich_text_toolbar_view.dart';

import 'fake_rich_text_editor.dart';

void main() {
  Future<FakeRichTextEditorController> pump(
    WidgetTester tester, {
    bool enabled = true,
    void Function(FakeRichTextEditorController controller)? setUp,
  }) async {
    final controller = FakeRichTextEditorController();
    addTearDown(controller.dispose);
    setUp?.call(controller);
    tester.view.physicalSize = const Size(1200, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: RichTextToolbarView(controller: controller, enabled: enabled),
        ),
      ),
    );
    return controller;
  }

  IconButton button(WidgetTester tester, String name) => tester.widget(
    find.descendant(
      of: find.byKey(ValueKey('rich-text-toolbar-$name')),
      matching: find.byType(IconButton),
    ),
  );

  group('RichTextToolbarView', () {
    testWidgets('toggles inline styles and shows which are on', (tester) async {
      final controller = await pump(tester);

      await tester.tap(find.byTooltip('Bold'));
      await tester.tap(find.byTooltip('Italic'));
      await tester.tap(find.byTooltip('Underline'));
      await tester.tap(find.byTooltip('Strikethrough'));
      await tester.tap(find.byTooltip('Inline code'));
      await tester.tap(find.byTooltip('Italic'));
      await tester.pump();

      expect(controller.calls, [
        'inline:bold',
        'inline:italic',
        'inline:underline',
        'inline:strikethrough',
        'inline:code',
        'inline:italic',
      ]);
      expect(button(tester, 'bold').isSelected, isTrue);
      expect(button(tester, 'italic').isSelected, isFalse);
    });

    testWidgets('toggles block styles', (tester) async {
      final controller = await pump(tester);

      for (final tooltip in [
        'Bulleted list',
        'Numbered list',
        'Checklist',
        'Quote',
        'Code block',
      ]) {
        await tester.tap(find.byTooltip(tooltip));
      }
      await tester.pump();

      expect(controller.calls, [
        'block:bulletList',
        'block:numberedList',
        'block:checklist',
        'block:quote',
        'block:codeBlock',
      ]);
      expect(button(tester, 'codeBlock').isSelected, isTrue);
    });

    testWidgets('picks a text style from the menu', (tester) async {
      final controller = await pump(tester);
      expect(find.text('Normal'), findsOneWidget);

      await tester.tap(find.byTooltip('Text style'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Heading 2').last);
      await tester.pumpAndSettle();

      expect(controller.calls, ['block:heading2']);
      expect(find.text('Heading 2'), findsOneWidget);
    });

    testWidgets('indent only applies to lists', (tester) async {
      final controller = await pump(tester);
      expect(button(tester, 'indent').onPressed, isNull);

      controller.toggleBlockStyle(RichTextBlockStyle.bulletList);
      await tester.pump();
      await tester.tap(find.byTooltip('Increase indent'));
      await tester.tap(find.byTooltip('Decrease indent'));

      expect(controller.calls, ['block:bulletList', 'indent', 'outdent']);
    });

    testWidgets('undo and redo follow the history', (tester) async {
      final controller = await pump(
        tester,
        setUp: (controller) => controller.canUndo = true,
      );
      expect(button(tester, 'redo').onPressed, isNull);

      await tester.tap(find.byTooltip('Undo'));

      expect(controller.calls, ['undo']);
    });

    testWidgets('does nothing while disabled', (tester) async {
      await pump(tester, enabled: false);

      expect(button(tester, 'bold').onPressed, isNull);
      expect(button(tester, 'bulletList').onPressed, isNull);
      expect(
        tester
            .widget<PopupMenuButton<RichTextBlockStyle>>(
              find.byKey(const ValueKey('rich-text-toolbar-text-style')),
            )
            .enabled,
        isFalse,
      );
    });
  });
}
