import 'package:flutter/widgets.dart';
import 'package:flutter_quill/flutter_quill.dart';
import 'package:frontend/shared/rich_text_editor/markdown_rich_text_codec.dart';
import 'package:frontend/shared/rich_text_editor/quill/quill_delta_mapper.dart';
import 'package:frontend/shared/rich_text_editor/rich_text_document.dart';
import 'package:frontend/shared/rich_text_editor/rich_text_editor.dart';

class QuillRichTextEditorController implements RichTextEditorController {
  QuillRichTextEditorController(this._codec, {String content = ''})
    : quill = QuillController(
        document: Document.fromDelta(
          QuillDeltaMapper.toDelta(_codec.decode(content)),
        ),
        selection: const TextSelection.collapsed(offset: 0),
      );

  final MarkdownRichTextCodec _codec;
  final QuillController quill;

  static final _inlineAttributes = <RichTextInlineStyle, Attribute>{
    RichTextInlineStyle.bold: Attribute.bold,
    RichTextInlineStyle.italic: Attribute.italic,
    RichTextInlineStyle.underline: Attribute.underline,
    RichTextInlineStyle.strikethrough: Attribute.strikeThrough,
    RichTextInlineStyle.code: Attribute.inlineCode,
  };

  static const _blockAttributes = <Attribute>[
    Attribute.header,
    Attribute.list,
    Attribute.blockQuote,
    Attribute.codeBlock,
  ];

  Map<String, dynamic> get _selectionAttributes =>
      _valuesOf(quill.getSelectionStyle());

  Map<String, dynamic> get _lineAttributes {
    final selection = quill.selection;
    final length = selection.end - selection.start;
    return _valuesOf(
      quill.document.collectStyle(selection.start, length > 0 ? length : 1),
    );
  }

  static Map<String, dynamic> _valuesOf(Style style) => {
    for (final MapEntry(:key, :value) in style.attributes.entries)
      key: value.value,
  };

  @override
  String get content =>
      _codec.encode(QuillDeltaMapper.toDocument(quill.document.toDelta()));

  @override
  Set<RichTextInlineStyle> get activeInlineStyles =>
      QuillDeltaMapper.inlineStylesOf(_selectionAttributes);

  @override
  RichTextBlockStyle get activeBlockStyle =>
      QuillDeltaMapper.blockStyleOf(_lineAttributes);

  @override
  bool get canUndo => quill.hasUndo;

  @override
  bool get canRedo => quill.hasRedo;

  @override
  void toggleInlineStyle(RichTextInlineStyle style) {
    final attribute = _inlineAttributes[style]!;
    final active = activeInlineStyles.contains(style);
    quill.formatSelection(
      active ? Attribute.clone(attribute, null) : attribute,
    );
  }

  @override
  void toggleBlockStyle(RichTextBlockStyle style) {
    final target = activeBlockStyle == style
        ? RichTextBlockStyle.paragraph
        : style;
    final current = _lineAttributes;
    for (final attribute in _blockAttributes) {
      if (current.containsKey(attribute.key)) {
        quill.formatSelection(Attribute.clone(attribute, null));
      }
    }
    if (!target.isList && current.containsKey(Attribute.indent.key)) {
      quill.formatSelection(Attribute.clone(Attribute.indent, null));
    }
    final attributes = QuillDeltaMapper.toLineAttributes(target);
    for (final MapEntry(:key, :value) in attributes.entries) {
      final attribute = Attribute.fromKeyValue(key, value);
      if (attribute != null) quill.formatSelection(attribute);
    }
  }

  @override
  void indent() => quill.indentSelection(true);

  @override
  void outdent() => quill.indentSelection(false);

  @override
  void undo() => quill.undo();

  @override
  void redo() => quill.redo();

  @override
  void addListener(VoidCallback listener) => quill.addListener(listener);

  @override
  void removeListener(VoidCallback listener) => quill.removeListener(listener);

  @override
  void dispose() => quill.dispose();
}
