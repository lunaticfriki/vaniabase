import 'package:flutter_test/flutter_test.dart';
import 'package:frontend/shared/rich_text_editor/markdown_rich_text_codec.dart';
import 'package:frontend/shared/rich_text_editor/rich_text_document.dart';

void main() {
  const codec = MarkdownRichTextCodec();
  const bold = RichTextInlineStyle.bold;
  const italic = RichTextInlineStyle.italic;
  const underline = RichTextInlineStyle.underline;
  const strike = RichTextInlineStyle.strikethrough;
  const code = RichTextInlineStyle.code;

  RichTextLine line(
    List<RichTextSpan> spans, {
    RichTextBlockStyle block = RichTextBlockStyle.paragraph,
    bool checked = false,
    int indent = 0,
  }) => RichTextLine(
    spans: spans,
    block: block,
    checked: checked,
    indent: indent,
  );

  RichTextLine plain(String text) =>
      line([if (text.isNotEmpty) RichTextSpan(text)]);

  group('MarkdownRichTextCodec', () {
    group('plain text notes', () {
      for (final text in [
        '',
        'Rice',
        'Rice\nSaffron',
        'Rice\n\n\n\nSaffron',
        'trailing newline\n',
        '  indented paragraph',
      ]) {
        test('keep every line as it was: ${text.replaceAll('\n', r'\n')}', () {
          expect(codec.encode(codec.decode(text)), text);
        });
      }

      test('a newline is a new line, blank lines included', () {
        expect(
          codec.decode('Rice\n\nSaffron'),
          RichTextDocument([plain('Rice'), plain(''), plain('Saffron')]),
        );
      });

      test('stray markers stay literal', () {
        expect(
          codec.decode('5*3 snake_case a_b ~x').plainText,
          '5*3 snake_case a_b ~x',
        );
      });

      test('Windows line endings are lines too', () {
        expect(codec.decode('a\r\nb').lines, hasLength(2));
      });
    });

    group('inline styles', () {
      test('decode each marker', () {
        expect(
          codec.decode('**b** *i* _i_ <u>u</u> ~~s~~ `c`').lines.single.spans,
          [
            const RichTextSpan('b', {bold}),
            const RichTextSpan(' '),
            const RichTextSpan('i', {italic}),
            const RichTextSpan(' '),
            const RichTextSpan('i', {italic}),
            const RichTextSpan(' '),
            const RichTextSpan('u', {underline}),
            const RichTextSpan(' '),
            const RichTextSpan('s', {strike}),
            const RichTextSpan(' '),
            const RichTextSpan('c', {code}),
          ],
        );
      });

      test('nested and adjacent styles round-trip', () {
        final document = RichTextDocument([
          line([
            const RichTextSpan('a', {bold, italic}),
            const RichTextSpan('b', {bold}),
            const RichTextSpan('c', {italic}),
            const RichTextSpan('d', {bold, underline, strike}),
            const RichTextSpan('e', {code, bold}),
            const RichTextSpan('f'),
          ]),
        ]);

        expect(codec.decode(codec.encode(document)), document);
      });

      test('encodes bold and italic as Markdown', () {
        expect(
          codec.encode(
            RichTextDocument([
              line([
                const RichTextSpan('Rice', {bold}),
                const RichTextSpan(' and '),
                const RichTextSpan('saffron', {italic}),
              ]),
            ]),
          ),
          '**Rice** and *saffron*',
        );
      });

      test('characters that look like markers are escaped and come back', () {
        final document = RichTextDocument([
          plain(r'5*3 a_b `x` ~~y~~ <u>z</u> back\slash'),
        ]);

        final encoded = codec.encode(document);

        expect(encoded, r'5\*3 a\_b \`x\` \~\~y\~\~ \<u>z\</u> back\\slash');
        expect(codec.decode(encoded), document);
      });

      test('inline code keeps its text verbatim', () {
        expect(codec.decode('`**not bold**`').lines.single.spans, [
          const RichTextSpan('**not bold**', {code}),
        ]);
      });
    });

    group('blocks', () {
      test('decode headings, lists, quotes and code', () {
        final document = codec.decode(
          [
            '# One',
            '## Two',
            '### Three',
            '- bullet',
            '  - nested',
            '1. first',
            '2. second',
            '- [ ] todo',
            '- [x] done',
            '> quoted',
            '```',
            '  code *raw*',
            '```',
          ].join('\n'),
        );

        expect(
          document.lines.map((l) => (l.block, l.text, l.indent, l.checked)),
          [
            (RichTextBlockStyle.heading1, 'One', 0, false),
            (RichTextBlockStyle.heading2, 'Two', 0, false),
            (RichTextBlockStyle.heading3, 'Three', 0, false),
            (RichTextBlockStyle.bulletList, 'bullet', 0, false),
            (RichTextBlockStyle.bulletList, 'nested', 1, false),
            (RichTextBlockStyle.numberedList, 'first', 0, false),
            (RichTextBlockStyle.numberedList, 'second', 0, false),
            (RichTextBlockStyle.checklist, 'todo', 0, false),
            (RichTextBlockStyle.checklist, 'done', 0, true),
            (RichTextBlockStyle.quote, 'quoted', 0, false),
            (RichTextBlockStyle.codeBlock, '  code *raw*', 0, false),
          ],
        );
      });

      test('round-trip and number lists per level', () {
        final document = RichTextDocument([
          line([
            const RichTextSpan('Title'),
          ], block: RichTextBlockStyle.heading1),
          line([
            const RichTextSpan('one'),
          ], block: RichTextBlockStyle.numberedList),
          line(
            [const RichTextSpan('inner')],
            block: RichTextBlockStyle.numberedList,
            indent: 1,
          ),
          line([
            const RichTextSpan('two'),
          ], block: RichTextBlockStyle.numberedList),
          plain(''),
          line([
            const RichTextSpan('restart'),
          ], block: RichTextBlockStyle.numberedList),
          line(
            [const RichTextSpan('buy rice')],
            block: RichTextBlockStyle.checklist,
            checked: true,
          ),
          line([
            const RichTextSpan('x = 1'),
          ], block: RichTextBlockStyle.codeBlock),
          line([], block: RichTextBlockStyle.codeBlock),
          line([const RichTextSpan('said')], block: RichTextBlockStyle.quote),
        ]);

        final encoded = codec.encode(document);

        expect(
          encoded,
          [
            '# Title',
            '1. one',
            '  1. inner',
            '2. two',
            '',
            '1. restart',
            '- [x] buy rice',
            '```',
            'x = 1',
            '',
            '```',
            '> said',
          ].join('\n'),
        );
        expect(codec.decode(encoded), document);
      });

      test('plain lines that look like blocks stay plain', () {
        final document = RichTextDocument([
          plain('# not a heading'),
          plain('- not a bullet'),
          plain('1. not a list'),
          plain('> not a quote'),
          plain('```'),
        ]);

        expect(codec.decode(codec.encode(document)), document);
      });

      test('a bullet that looks like a checkbox stays a bullet', () {
        final document = RichTextDocument([
          line([
            const RichTextSpan('[x] maybe'),
          ], block: RichTextBlockStyle.bulletList),
        ]);

        expect(codec.decode(codec.encode(document)), document);
      });
    });

    test('plain text drops the markup', () {
      expect(
        codec.decode('# Paella\n- **rice**\n- [x] saffron').plainText,
        'Paella\nrice\nsaffron',
      );
    });
  });
}
