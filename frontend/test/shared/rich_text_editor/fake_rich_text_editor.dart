import 'package:flutter/material.dart';
import 'package:frontend/shared/rich_text_editor/rich_text_document.dart';
import 'package:frontend/shared/rich_text_editor/rich_text_editor.dart';

class FakeRichTextEditor implements RichTextEditor {
  final controllers = <FakeRichTextEditorController>[];

  @override
  FakeRichTextEditorController createController({String content = ''}) {
    final controller = FakeRichTextEditorController(content: content);
    controllers.add(controller);
    return controller;
  }

  @override
  Widget build({
    required RichTextEditorController controller,
    Key? key,
    bool readOnly = false,
    bool autofocus = false,
    String? placeholder,
  }) => TextField(
    key: key,
    controller: (controller as FakeRichTextEditorController).text,
    readOnly: readOnly,
    autofocus: autofocus,
    maxLines: null,
    decoration: InputDecoration(hintText: placeholder),
  );
}

class FakeRichTextEditorController extends ChangeNotifier
    implements RichTextEditorController {
  FakeRichTextEditorController({String content = ''})
    : text = TextEditingController(text: content) {
    text.addListener(notifyListeners);
  }

  final TextEditingController text;
  final calls = <String>[];

  @override
  Set<RichTextInlineStyle> activeInlineStyles = {};

  @override
  RichTextBlockStyle activeBlockStyle = RichTextBlockStyle.paragraph;

  @override
  bool canUndo = false;

  @override
  bool canRedo = false;

  @override
  String get content => text.text;

  @override
  void toggleInlineStyle(RichTextInlineStyle style) {
    calls.add('inline:${style.name}');
    activeInlineStyles = activeInlineStyles.contains(style)
        ? activeInlineStyles.difference({style})
        : {...activeInlineStyles, style};
    notifyListeners();
  }

  @override
  void toggleBlockStyle(RichTextBlockStyle style) {
    calls.add('block:${style.name}');
    activeBlockStyle = activeBlockStyle == style
        ? RichTextBlockStyle.paragraph
        : style;
    notifyListeners();
  }

  @override
  void indent() => calls.add('indent');

  @override
  void outdent() => calls.add('outdent');

  @override
  void undo() => calls.add('undo');

  @override
  void redo() => calls.add('redo');

  @override
  void dispose() {
    text.dispose();
    super.dispose();
  }
}
