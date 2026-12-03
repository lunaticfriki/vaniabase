import 'package:flutter_quill/flutter_quill.dart';
import 'package:flutter_quill/quill_delta.dart';
import 'package:frontend/shared/rich_text_editor/rich_text_document.dart';

class QuillDeltaMapper {
  const QuillDeltaMapper._();

  static final _inlineKeys = <RichTextInlineStyle, String>{
    RichTextInlineStyle.bold: Attribute.bold.key,
    RichTextInlineStyle.italic: Attribute.italic.key,
    RichTextInlineStyle.underline: Attribute.underline.key,
    RichTextInlineStyle.strikethrough: Attribute.strikeThrough.key,
    RichTextInlineStyle.code: Attribute.inlineCode.key,
  };

  static Delta toDelta(RichTextDocument document) {
    final delta = Delta();
    for (final line in document.lines) {
      for (final span in line.spans) {
        if (span.text.isEmpty) continue;
        final attributes = {
          for (final style in span.styles) _inlineKeys[style]!: true,
        };
        delta.insert(span.text, attributes.isEmpty ? null : attributes);
      }
      final lineAttributes = toLineAttributes(
        line.block,
        checked: line.checked,
      );
      if (line.indent > 0 && line.block.isList) {
        lineAttributes[Attribute.indent.key] = line.indent;
      }
      delta.insert('\n', lineAttributes.isEmpty ? null : lineAttributes);
    }
    if (delta.isEmpty) delta.insert('\n');
    return delta;
  }

  static RichTextDocument toDocument(Delta delta) {
    final lines = <RichTextLine>[];
    var spans = <RichTextSpan>[];
    for (final operation in delta.toList()) {
      final data = operation.data;
      if (data is! String) continue;
      final attributes = operation.attributes ?? const <String, dynamic>{};
      final parts = data.split('\n');
      for (var i = 0; i < parts.length; i++) {
        if (parts[i].isNotEmpty) {
          spans.add(RichTextSpan(parts[i], inlineStylesOf(attributes)));
        }
        if (i < parts.length - 1) {
          lines.add(_lineOf(spans, attributes));
          spans = [];
        }
      }
    }
    if (spans.isNotEmpty) lines.add(_lineOf(spans, const {}));
    final isBlank =
        lines.length == 1 &&
        lines.single.spans.isEmpty &&
        lines.single.block == RichTextBlockStyle.paragraph;
    return isBlank ? RichTextDocument.empty : RichTextDocument(lines);
  }

  static Map<String, dynamic> toLineAttributes(
    RichTextBlockStyle block, {
    bool checked = false,
  }) => switch (block) {
    RichTextBlockStyle.paragraph => {},
    RichTextBlockStyle.heading1 => {Attribute.header.key: 1},
    RichTextBlockStyle.heading2 => {Attribute.header.key: 2},
    RichTextBlockStyle.heading3 => {Attribute.header.key: 3},
    RichTextBlockStyle.bulletList => {Attribute.list.key: Attribute.ul.value},
    RichTextBlockStyle.numberedList => {Attribute.list.key: Attribute.ol.value},
    RichTextBlockStyle.checklist => {
      Attribute.list.key: checked
          ? Attribute.checked.value
          : Attribute.unchecked.value,
    },
    RichTextBlockStyle.quote => {Attribute.blockQuote.key: true},
    RichTextBlockStyle.codeBlock => {Attribute.codeBlock.key: true},
  };

  static RichTextBlockStyle blockStyleOf(Map<String, dynamic> attributes) {
    final header = attributes[Attribute.header.key];
    if (header == 1) return RichTextBlockStyle.heading1;
    if (header == 2) return RichTextBlockStyle.heading2;
    if (header is int) return RichTextBlockStyle.heading3;
    final list = attributes[Attribute.list.key];
    if (list == Attribute.ul.value) return RichTextBlockStyle.bulletList;
    if (list == Attribute.ol.value) return RichTextBlockStyle.numberedList;
    if (list == Attribute.checked.value || list == Attribute.unchecked.value) {
      return RichTextBlockStyle.checklist;
    }
    if (attributes[Attribute.blockQuote.key] == true) {
      return RichTextBlockStyle.quote;
    }
    if (attributes[Attribute.codeBlock.key] == true) {
      return RichTextBlockStyle.codeBlock;
    }
    return RichTextBlockStyle.paragraph;
  }

  static Set<RichTextInlineStyle> inlineStylesOf(
    Map<String, dynamic> attributes,
  ) => {
    for (final MapEntry(:key, :value) in _inlineKeys.entries)
      if (attributes[value] == true) key,
  };

  static RichTextLine _lineOf(
    List<RichTextSpan> spans,
    Map<String, dynamic> attributes,
  ) {
    final block = blockStyleOf(attributes);
    final indent = attributes[Attribute.indent.key];
    return RichTextLine(
      spans: spans,
      block: block,
      checked: attributes[Attribute.list.key] == Attribute.checked.value,
      indent: block.isList && indent is int ? indent : 0,
    );
  }
}
