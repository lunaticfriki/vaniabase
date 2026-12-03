enum RichTextInlineStyle { bold, italic, underline, strikethrough, code }

enum RichTextBlockStyle {
  paragraph,
  heading1,
  heading2,
  heading3,
  bulletList,
  numberedList,
  checklist,
  quote,
  codeBlock;

  bool get isList =>
      this == bulletList || this == numberedList || this == checklist;
}

class RichTextSpan {
  const RichTextSpan(this.text, [this.styles = const {}]);

  final String text;
  final Set<RichTextInlineStyle> styles;

  @override
  bool operator ==(Object other) =>
      other is RichTextSpan &&
      other.text == text &&
      other.styles.length == styles.length &&
      other.styles.containsAll(styles);

  @override
  int get hashCode => Object.hash(text, Object.hashAllUnordered(styles));

  @override
  String toString() => 'RichTextSpan($text, $styles)';
}

class RichTextLine {
  const RichTextLine({
    this.spans = const [],
    this.block = RichTextBlockStyle.paragraph,
    this.checked = false,
    this.indent = 0,
  });

  final List<RichTextSpan> spans;
  final RichTextBlockStyle block;
  final bool checked;
  final int indent;

  String get text => spans.map((span) => span.text).join();

  @override
  bool operator ==(Object other) =>
      other is RichTextLine &&
      other.block == block &&
      other.checked == checked &&
      other.indent == indent &&
      _listEquals(other.spans, spans);

  @override
  int get hashCode =>
      Object.hash(block, checked, indent, Object.hashAll(spans));

  @override
  String toString() =>
      'RichTextLine($block, checked: $checked, indent: $indent, $spans)';
}

class RichTextDocument {
  const RichTextDocument(this.lines);

  static const empty = RichTextDocument([]);

  final List<RichTextLine> lines;

  String get plainText => lines.map((line) => line.text).join('\n');

  @override
  bool operator ==(Object other) =>
      other is RichTextDocument && _listEquals(other.lines, lines);

  @override
  int get hashCode => Object.hashAll(lines);

  @override
  String toString() => 'RichTextDocument($lines)';
}

bool _listEquals<T>(List<T> a, List<T> b) {
  if (a.length != b.length) return false;
  for (var i = 0; i < a.length; i++) {
    if (a[i] != b[i]) return false;
  }
  return true;
}
