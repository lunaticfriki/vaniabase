import 'package:flutter/material.dart';

/// Name field for creating or renaming a folder. Enter submits.
class NoteFolderDialogView extends StatefulWidget {
  const NoteFolderDialogView({
    required this.title,
    required this.submitLabel,
    required this.isSubmitting,
    required this.errorMessage,
    required this.onSubmit,
    required this.onCancel,
    this.initialName = '',
    super.key,
  });

  final String title;
  final String submitLabel;
  final String initialName;
  final bool isSubmitting;
  final String? errorMessage;
  final ValueChanged<String> onSubmit;
  final VoidCallback onCancel;

  @override
  State<NoteFolderDialogView> createState() => _NoteFolderDialogViewState();
}

class _NoteFolderDialogViewState extends State<NoteFolderDialogView> {
  late final TextEditingController _name = TextEditingController(
    text: widget.initialName,
  );

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  void _submit() {
    if (widget.isSubmitting) return;
    widget.onSubmit(_name.text);
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(widget.title),
      content: SizedBox(
        width: 360,
        child: TextField(
          key: const ValueKey('note-folder-name'),
          controller: _name,
          autofocus: true,
          enabled: !widget.isSubmitting,
          maxLength: 100,
          textInputAction: TextInputAction.done,
          onSubmitted: (_) => _submit(),
          decoration: InputDecoration(
            labelText: 'Folder name',
            errorText: widget.errorMessage,
            errorMaxLines: 3,
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: widget.isSubmitting ? null : widget.onCancel,
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: widget.isSubmitting ? null : _submit,
          child: Text(widget.submitLabel),
        ),
      ],
    );
  }
}
