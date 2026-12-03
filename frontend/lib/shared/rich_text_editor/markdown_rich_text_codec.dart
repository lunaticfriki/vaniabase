import 'package:frontend/shared/rich_text_editor/rich_text_document.dart';

class MarkdownRichTextCodec {
  const MarkdownRichTextCodec();

  static const _inlineOrder = [
    RichTextInlineStyle.bold,
    RichTextInlineStyle.italic,
    RichTextInlineStyle.underline,
    RichTextInlineStyle.strikethrough,
    RichTextInlineStyle.code,
  ];
  static const _indentUnit = '  ';
  static const _fence = '```';

  static final _heading = RegExp(r'^(#{1,6}) (.*)$');
  static final _checklist = RegExp(r'^( *)[-*+] \[([ xX])\](?: (.*))?$');
  static final _bullet = RegExp(r'^( *)[-*+] (.*)$');
  static final _numbered = RegExp(r'^( *)\d+[.)] (.*)$');
  static final _quote = RegExp(r'^> ?(.*)$');
  static final _blockLikeStart = RegExp(r'^( *)(#|[-+] |>|```|(\d+)[.)] )');
  static final _checkboxLikeStart = RegExp(r'^\[[ xX]\]');
  static final _escapable = RegExp(r'''[!-/:-@\[-`{-~]''');
  static final _wordChar = RegExp(r'[A-Za-z0-9]');

  String encode(RichTextDocument document) {
    final out = <String>[];
    final counters = <int>[];
    var inCode = false;
    for (final line in document.lines) {
      final isCode = line.block == RichTextBlockStyle.codeBlock;
      if (isCode != inCode) {
        out.add(_fence);
        inCode = isCode;
      }
      if (isCode) {
        out.add(line.text);
        continue;
      }
      out.add(_encodeLine(line, counters));
    }
    if (inCode) out.add(_fence);
    return out.join('\n');
  }

  RichTextDocument decode(String content) {
    if (content.isEmpty) return RichTextDocument.empty;
    final lines = <RichTextLine>[];
    var inCode = false;
    for (final raw in content.replaceAll('\r\n', '\n').split('\n')) {
      if (raw.trimLeft().startsWith(_fence)) {
        inCode = !inCode;
        continue;
      }
      lines.add(
        inCode
            ? RichTextLine(
                spans: raw.isEmpty ? const [] : [RichTextSpan(raw)],
                block: RichTextBlockStyle.codeBlock,
              )
            : _decodeLine(raw),
      );
    }
    return RichTextDocument(lines);
  }

  String _encodeLine(RichTextLine line, List<int> counters) {
    final indent = line.block.isList ? line.indent : 0;
    _advanceCounters(counters, line, indent);
    final text = _encodeSpans(line.spans);
    final pad = _indentUnit * indent;
    return switch (line.block) {
      RichTextBlockStyle.paragraph => _escapeBlockStart(text),
      RichTextBlockStyle.heading1 => '# $text',
      RichTextBlockStyle.heading2 => '## $text',
      RichTextBlockStyle.heading3 => '### $text',
      RichTextBlockStyle.bulletList => '$pad- ${_escapeCheckboxStart(text)}',
      RichTextBlockStyle.numberedList => '$pad${counters[indent]}. $text',
      RichTextBlockStyle.checklist =>
        '$pad- [${line.checked ? 'x' : ' '}] $text',
      RichTextBlockStyle.quote => '> $text',
      RichTextBlockStyle.codeBlock => line.text,
    };
  }

  void _advanceCounters(List<int> counters, RichTextLine line, int indent) {
    if (!line.block.isList) return counters.clear();
    if (counters.length > indent + 1) {
      counters.removeRange(indent + 1, counters.length);
    }
    while (counters.length <= indent) {
      counters.add(0);
    }
    counters[indent] = line.block == RichTextBlockStyle.numberedList
        ? counters[indent] + 1
        : 0;
  }

  String _encodeSpans(List<RichTextSpan> spans) {
    final out = StringBuffer();
    final open = <RichTextInlineStyle>[];
    for (final span in _mergeSpans(spans)) {
      var styles = span.styles;
      if (styles.contains(RichTextInlineStyle.code) &&
          span.text.contains('`')) {
        styles = styles.difference({RichTextInlineStyle.code});
      }
      final target = _inlineOrder.where(styles.contains).toList();
      var keep = 0;
      while (keep < open.length &&
          keep < target.length &&
          open[keep] == target[keep]) {
        keep++;
      }
      while (open.length > keep) {
        out.write(_closingMarker(open.removeLast()));
      }
      for (final style in target.skip(keep)) {
        out.write(_openingMarker(style));
        open.add(style);
      }
      out.write(
        styles.contains(RichTextInlineStyle.code)
            ? span.text
            : _escapeInline(span.text),
      );
    }
    while (open.isNotEmpty) {
      out.write(_closingMarker(open.removeLast()));
    }
    return out.toString();
  }

  static String _openingMarker(RichTextInlineStyle style) => switch (style) {
    RichTextInlineStyle.bold => '**',
    RichTextInlineStyle.italic => '*',
    RichTextInlineStyle.underline => '<u>',
    RichTextInlineStyle.strikethrough => '~~',
    RichTextInlineStyle.code => '`',
  };

  static String _closingMarker(RichTextInlineStyle style) =>
      style == RichTextInlineStyle.underline ? '</u>' : _openingMarker(style);

  static String _escapeInline(String text) {
    final out = StringBuffer();
    for (var i = 0; i < text.length; i++) {
      final char = text[i];
      final needsEscape =
          '\\*_~`'.contains(char) ||
          (char == '<' &&
              (text.startsWith('u>', i + 1) || text.startsWith('/u>', i + 1)));
      if (needsEscape) out.write('\\');
      out.write(char);
    }
    return out.toString();
  }

  static String _escapeBlockStart(String text) {
    final match = _blockLikeStart.firstMatch(text);
    if (match == null) return text;
    final at = match.group(1)!.length + (match.group(3)?.length ?? 0);
    return '${text.substring(0, at)}\\${text.substring(at)}';
  }

  static String _escapeCheckboxStart(String text) =>
      _checkboxLikeStart.hasMatch(text) ? '\\$text' : text;

  RichTextLine _decodeLine(String raw) {
    if (_heading.firstMatch(raw) case final m?) {
      final level = m.group(1)!.length;
      return RichTextLine(
        spans: _decodeSpans(m.group(2)!),
        block: level == 1
            ? RichTextBlockStyle.heading1
            : level == 2
            ? RichTextBlockStyle.heading2
            : RichTextBlockStyle.heading3,
      );
    }
    if (_checklist.firstMatch(raw) case final m?) {
      return RichTextLine(
        spans: _decodeSpans(m.group(3) ?? ''),
        block: RichTextBlockStyle.checklist,
        checked: m.group(2)!.toLowerCase() == 'x',
        indent: _indentOf(m.group(1)!),
      );
    }
    if (_bullet.firstMatch(raw) case final m?) {
      return RichTextLine(
        spans: _decodeSpans(m.group(2)!),
        block: RichTextBlockStyle.bulletList,
        indent: _indentOf(m.group(1)!),
      );
    }
    if (_numbered.firstMatch(raw) case final m?) {
      return RichTextLine(
        spans: _decodeSpans(m.group(2)!),
        block: RichTextBlockStyle.numberedList,
        indent: _indentOf(m.group(1)!),
      );
    }
    if (_quote.firstMatch(raw) case final m?) {
      return RichTextLine(
        spans: _decodeSpans(m.group(1)!),
        block: RichTextBlockStyle.quote,
      );
    }
    return RichTextLine(spans: _decodeSpans(raw));
  }

  static int _indentOf(String leading) => leading.length ~/ _indentUnit.length;

  List<RichTextSpan> _decodeSpans(String text) {
    final spans = <RichTextSpan>[];
    final active = <RichTextInlineStyle>{};
    final buffer = StringBuffer();

    void flush() {
      if (buffer.isEmpty) return;
      spans.add(RichTextSpan(buffer.toString(), Set.unmodifiable(active)));
      buffer.clear();
    }

    void toggle(RichTextInlineStyle style, bool on) {
      flush();
      on ? active.add(style) : active.remove(style);
    }

    bool closesLater(String marker, int from) =>
        text.indexOf(marker, from) != -1;

    var i = 0;
    while (i < text.length) {
      final char = text[i];
      if (active.contains(RichTextInlineStyle.code)) {
        if (char == '`') {
          toggle(RichTextInlineStyle.code, false);
        } else {
          buffer.write(char);
        }
        i++;
        continue;
      }
      if (char == '\\' &&
          i + 1 < text.length &&
          _escapable.hasMatch(text[i + 1])) {
        buffer.write(text[i + 1]);
        i += 2;
        continue;
      }
      if (char == '`' && closesLater('`', i + 1)) {
        toggle(RichTextInlineStyle.code, true);
        i++;
        continue;
      }
      if (char == '*') {
        var run = 0;
        while (i + run < text.length && text[i + run] == '*') {
          run++;
        }
        final after = i + run;
        var rest = run;
        final bold = active.contains(RichTextInlineStyle.bold);
        if (active.contains(RichTextInlineStyle.italic) &&
            !(bold && rest == 2)) {
          toggle(RichTextInlineStyle.italic, false);
          rest--;
        }
        if (active.contains(RichTextInlineStyle.bold) && rest >= 2) {
          toggle(RichTextInlineStyle.bold, false);
          rest -= 2;
        }
        if (rest >= 2 &&
            !active.contains(RichTextInlineStyle.bold) &&
            closesLater('**', after)) {
          toggle(RichTextInlineStyle.bold, true);
          rest -= 2;
        }
        if (rest >= 1 &&
            !active.contains(RichTextInlineStyle.italic) &&
            closesLater('*', after)) {
          toggle(RichTextInlineStyle.italic, true);
          rest--;
        }
        buffer.write('*' * rest);
        i = after;
        continue;
      }
      if (char == '_') {
        final before = i > 0 && _wordChar.hasMatch(text[i - 1]);
        final next = i + 1 < text.length && _wordChar.hasMatch(text[i + 1]);
        final italic = active.contains(RichTextInlineStyle.italic);
        if (italic && !next) {
          toggle(RichTextInlineStyle.italic, false);
          i++;
          continue;
        }
        if (!italic && !before && closesLater('_', i + 1)) {
          toggle(RichTextInlineStyle.italic, true);
          i++;
          continue;
        }
      }
      if (text.startsWith('~~', i)) {
        final strike = active.contains(RichTextInlineStyle.strikethrough);
        if (strike || closesLater('~~', i + 2)) {
          toggle(RichTextInlineStyle.strikethrough, !strike);
          i += 2;
          continue;
        }
      }
      if (text.startsWith('<u>', i) && closesLater('</u>', i + 3)) {
        toggle(RichTextInlineStyle.underline, true);
        i += 3;
        continue;
      }
      if (text.startsWith('</u>', i) &&
          active.contains(RichTextInlineStyle.underline)) {
        toggle(RichTextInlineStyle.underline, false);
        i += 4;
        continue;
      }
      buffer.write(char);
      i++;
    }
    flush();
    return _mergeSpans(spans);
  }

  static List<RichTextSpan> _mergeSpans(List<RichTextSpan> spans) {
    final merged = <RichTextSpan>[];
    for (final span in spans) {
      if (span.text.isEmpty) continue;
      final last = merged.lastOrNull;
      if (last != null &&
          last.styles.length == span.styles.length &&
          last.styles.containsAll(span.styles)) {
        merged[merged.length - 1] = RichTextSpan(
          last.text + span.text,
          last.styles,
        );
      } else {
        merged.add(span);
      }
    }
    return merged;
  }
}
