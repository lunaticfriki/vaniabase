import 'package:flutter/material.dart';
import 'package:flutter_quill/flutter_quill.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:frontend/shared/rich_text_editor/markdown_rich_text_codec.dart';
import 'package:frontend/shared/rich_text_editor/quill/quill_delta_mapper.dart';
import 'package:frontend/shared/rich_text_editor/quill/quill_rich_text_editor.dart';
import 'package:frontend/shared/rich_text_editor/quill/quill_rich_text_editor_controller.dart';
import 'package:frontend/shared/rich_text_editor/rich_text_document.dart';
import 'package:frontend/shared/rich_text_editor/rich_text_editor.dart';
import 'package:frontend/shared/rich_text_editor/rich_text_toolbar_view.dart';

void main() {
  const codec = MarkdownRichTextCodec();
  const editor = QuillRichTextEditor(codec);

  QuillRichTextEditorController controllerFor(String content) =>
      editor.createController(content: content)
          as QuillRichTextEditorController;

  void select(QuillRichTextEditorController controller, int start, int end) =>
      controller.quill.updateSelection(
        TextSelection(baseOffset: start, extentOffset: end),
        ChangeSource.local,
      );

  group('QuillDeltaMapper', () {
    test('maps every style to Quill and back', () {
      final document = codec.decode(
        [
          '# Paella',
          '**Rice** *and* <u>saffron</u> ~~salt~~ `pan`',
          '- bullet',
          '  - nested',
          '1. step',
          '- [x] done',
          '> quote',
          '```',
          'code',
          '```',
          '',
          'end',
        ].join('\n'),
      );

      expect(
        QuillDeltaMapper.toDocument(QuillDeltaMapper.toDelta(document)),
        document,
      );
    });

    test('an empty document is a single Quill newline', () {
      final delta = QuillDeltaMapper.toDelta(RichTextDocument.empty);

      expect(delta.toJson(), [
        {'insert': '\n'},
      ]);
      expect(QuillDeltaMapper.toDocument(delta), RichTextDocument.empty);
    });
  });

  group('QuillRichTextEditorController', () {
    test('a plain text note comes back unchanged', () {
      final controller = controllerFor('Rice\n\nSaffron');

      expect(controller.content, 'Rice\n\nSaffron');
    });

    test('toggles an inline style on the selection', () {
      final controller = controllerFor('Rice and saffron');
      select(controller, 0, 4);

      controller.toggleInlineStyle(RichTextInlineStyle.bold);

      expect(controller.content, '**Rice** and saffron');
      expect(controller.activeInlineStyles, {RichTextInlineStyle.bold});

      controller.toggleInlineStyle(RichTextInlineStyle.bold);

      expect(controller.content, 'Rice and saffron');
    });

    test('switches a line between block styles', () {
      final controller = controllerFor('Rice\nSaffron');
      select(controller, 0, 0);

      controller.toggleBlockStyle(RichTextBlockStyle.heading2);
      expect(controller.content, '## Rice\nSaffron');
      expect(controller.activeBlockStyle, RichTextBlockStyle.heading2);

      controller.toggleBlockStyle(RichTextBlockStyle.checklist);
      expect(controller.content, '- [ ] Rice\nSaffron');

      controller.toggleBlockStyle(RichTextBlockStyle.checklist);
      expect(controller.content, 'Rice\nSaffron');
      expect(controller.activeBlockStyle, RichTextBlockStyle.paragraph);
    });

    test('indents list items and undoes changes', () {
      final controller = controllerFor('- rice');
      select(controller, 0, 0);

      controller.indent();
      expect(controller.content, '  - rice');
      expect(controller.canUndo, isTrue);

      controller.undo();
      expect(controller.content, '- rice');
      expect(controller.canRedo, isTrue);
    });

    test('notifies listeners on change', () {
      final controller = controllerFor('Rice');
      var notified = 0;
      controller.addListener(() => notified++);
      select(controller, 0, 4);

      controller.toggleInlineStyle(RichTextInlineStyle.italic);

      expect(notified, greaterThan(0));
    });
  });

  group('QuillRichTextEditor', () {
    testWidgets('renders the note with the toolbar driving it', (tester) async {
      final controller = controllerFor('# Paella\nRice');
      addTearDown(controller.dispose);

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Column(
              children: [
                RichTextToolbarView(controller: controller),
                editor.build(
                  key: const ValueKey('editor'),
                  controller: controller,
                  placeholder: 'Note',
                ),
              ],
            ),
          ),
        ),
      );

      expect(find.byType(QuillEditor), findsOneWidget);
      expect(find.text('Heading 1'), findsOneWidget);

      select(controller, 7, 11);
      await tester.tap(find.byTooltip('Bold'));
      await tester.pump();

      expect(controller.content, '# Paella\n**Rice**');
    });

    testWidgets('refuses a controller it did not create', (tester) async {
      expect(
        () => editor.build(controller: _ForeignController()),
        throwsArgumentError,
      );
    });
  });
}

class _ForeignController extends ChangeNotifier
    implements RichTextEditorController {
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}
