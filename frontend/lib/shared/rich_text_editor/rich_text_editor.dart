import 'package:flutter/widgets.dart';
import 'package:frontend/shared/rich_text_editor/rich_text_document.dart';

abstract class RichTextEditorController implements Listenable {
  String get content;

  Set<RichTextInlineStyle> get activeInlineStyles;

  RichTextBlockStyle get activeBlockStyle;

  bool get canUndo;

  bool get canRedo;

  void toggleInlineStyle(RichTextInlineStyle style);

  void toggleBlockStyle(RichTextBlockStyle style);

  void indent();

  void outdent();

  void undo();

  void redo();

  void dispose();
}

abstract class RichTextEditor {
  RichTextEditorController createController({String content = ''});

  Widget build({
    required RichTextEditorController controller,
    Key? key,
    bool readOnly = false,
    bool autofocus = false,
    String? placeholder,
  });
}
