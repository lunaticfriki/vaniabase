import 'package:flutter/material.dart';
import 'package:flutter_quill/flutter_quill.dart';
import 'package:frontend/shared/rich_text_editor/markdown_rich_text_codec.dart';
import 'package:frontend/shared/rich_text_editor/quill/quill_rich_text_editor_controller.dart';
import 'package:frontend/shared/rich_text_editor/rich_text_editor.dart';

class QuillRichTextEditor implements RichTextEditor {
  const QuillRichTextEditor(this._codec);

  final MarkdownRichTextCodec _codec;

  @override
  RichTextEditorController createController({String content = ''}) =>
      QuillRichTextEditorController(_codec, content: content);

  @override
  Widget build({
    required RichTextEditorController controller,
    Key? key,
    bool readOnly = false,
    bool autofocus = false,
    String? placeholder,
  }) {
    if (controller is! QuillRichTextEditorController) {
      throw ArgumentError.value(
        controller,
        'controller',
        'QuillRichTextEditor needs a controller it created',
      );
    }
    return _QuillEditorView(
      key: key,
      controller: controller.quill,
      readOnly: readOnly,
      autofocus: autofocus,
      placeholder: placeholder,
    );
  }
}

class _QuillEditorView extends StatefulWidget {
  const _QuillEditorView({
    required this.controller,
    required this.readOnly,
    required this.autofocus,
    required this.placeholder,
    super.key,
  });

  final QuillController controller;
  final bool readOnly;
  final bool autofocus;
  final String? placeholder;

  @override
  State<_QuillEditorView> createState() => _QuillEditorViewState();
}

class _QuillEditorViewState extends State<_QuillEditorView> {
  final _focusNode = FocusNode();
  final _scrollController = ScrollController();

  @override
  void dispose() {
    _focusNode.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    widget.controller.readOnly = widget.readOnly;
    return Localizations.override(
      context: context,
      delegates: const [FlutterQuillLocalizations.delegate],
      child: QuillEditor(
        controller: widget.controller,
        focusNode: _focusNode,
        scrollController: _scrollController,
        config: QuillEditorConfig(
          scrollable: false,
          autoFocus: widget.autofocus,
          placeholder: widget.placeholder,
          padding: const EdgeInsets.symmetric(vertical: 8),
        ),
      ),
    );
  }
}
