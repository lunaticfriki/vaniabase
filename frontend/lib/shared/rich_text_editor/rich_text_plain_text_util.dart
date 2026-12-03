import 'package:frontend/shared/rich_text_editor/markdown_rich_text_codec.dart';

String richTextPlainTextUtil(String content) =>
    const MarkdownRichTextCodec().decode(content).plainText;
