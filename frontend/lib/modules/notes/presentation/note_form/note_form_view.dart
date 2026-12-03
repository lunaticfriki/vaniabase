import 'package:flutter/material.dart';
import 'package:frontend/modules/notes/application/folder/note_folder_read_model.dart';
import 'package:pixelarticons/pixel.dart';

typedef NoteFormSubmit =
    void Function({
      required String folderId,
      required String title,
      required String body,
      required bool pinned,
    });

class NoteFormInitialValues {
  const NoteFormInitialValues({
    required this.folderId,
    this.title = '',
    this.body = '',
    this.pinned = false,
  });

  final String folderId;
  final String title;
  final String body;
  final bool pinned;
}

/// Add/edit form for a note. Laid out like NoteDetailView (fills its pane,
/// 16px padding) so switching between reading and editing doesn't jump.
class NoteFormView extends StatefulWidget {
  const NoteFormView({
    required this.formTitle,
    required this.submitLabel,
    required this.folders,
    required this.initial,
    required this.isSubmitting,
    required this.errorMessage,
    required this.onSubmit,
    required this.onCancel,
    this.onDelete,
    super.key,
  });

  final String formTitle;
  final String submitLabel;
  final List<NoteFolderReadModel> folders;
  final NoteFormInitialValues initial;
  final bool isSubmitting;
  final String? errorMessage;
  final NoteFormSubmit onSubmit;
  final VoidCallback onCancel;

  /// Shows a delete button when given (edit only).
  final VoidCallback? onDelete;

  @override
  State<NoteFormView> createState() => _NoteFormViewState();
}

class _NoteFormViewState extends State<NoteFormView> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _title;
  late final TextEditingController _body;
  late String _folderId;
  late bool _pinned;

  @override
  void initState() {
    super.initState();
    _title = TextEditingController(text: widget.initial.title);
    _body = TextEditingController(text: widget.initial.body);
    _folderId = widget.initial.folderId;
    _pinned = widget.initial.pinned;
  }

  @override
  void dispose() {
    _title.dispose();
    _body.dispose();
    super.dispose();
  }

  void _submit() {
    if (widget.isSubmitting) return;
    if (!(_formKey.currentState?.validate() ?? false)) return;
    widget.onSubmit(
      folderId: _folderId,
      title: _title.text,
      body: _body.text,
      pinned: _pinned,
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final error = widget.errorMessage;
    final folderExists = widget.folders.any((f) => f.id == _folderId);
    // Its own Material, like NoteFolderSidebarView: field highlights and
    // ink are painted here, not on the app shell's Material.
    return Material(
      type: MaterialType.transparency,
      child: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Row(
              children: [
                IconButton(
                  onPressed: widget.isSubmitting ? null : widget.onCancel,
                  icon: const Icon(Pixel.arrowleft),
                  tooltip: 'Back',
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    widget.formTitle,
                    style: theme.textTheme.headlineSmall?.copyWith(
                      color: theme.colorScheme.primary,
                    ),
                  ),
                ),
                IconButton(
                  key: const ValueKey('note-form-pin'),
                  onPressed: widget.isSubmitting
                      ? null
                      : () => setState(() => _pinned = !_pinned),
                  isSelected: _pinned,
                  icon: const Icon(Pixel.pin),
                  color: _pinned ? theme.colorScheme.primary : null,
                  tooltip: _pinned ? 'Unpin' : 'Pin',
                ),
              ],
            ),
            const SizedBox(height: 16),
            DropdownButtonFormField<String>(
              key: const ValueKey('note-form-folder'),
              initialValue: folderExists ? _folderId : null,
              decoration: const InputDecoration(labelText: 'Folder'),
              items: [
                for (final folder in widget.folders)
                  DropdownMenuItem(value: folder.id, child: Text(folder.name)),
              ],
              onChanged: widget.isSubmitting
                  ? null
                  : (id) {
                      if (id != null) setState(() => _folderId = id);
                    },
              validator: (id) => id == null ? 'Choose a folder' : null,
            ),
            const SizedBox(height: 16),
            TextFormField(
              key: const ValueKey('note-form-title'),
              controller: _title,
              enabled: !widget.isSubmitting,
              autofocus: widget.initial.title.isEmpty,
              textInputAction: TextInputAction.next,
              maxLength: 200,
              decoration: const InputDecoration(labelText: 'Title'),
              style: theme.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
              ),
              validator: (value) =>
                  (value ?? '').trim().isEmpty ? 'A note needs a title' : null,
            ),
            const SizedBox(height: 8),
            TextFormField(
              key: const ValueKey('note-form-body'),
              controller: _body,
              enabled: !widget.isSubmitting,
              keyboardType: TextInputType.multiline,
              minLines: 12,
              maxLines: null,
              decoration: const InputDecoration(
                labelText: 'Note',
                alignLabelWithHint: true,
              ),
              style: theme.textTheme.bodyLarge,
            ),
            if (error != null) ...[
              const SizedBox(height: 16),
              Text(error, style: TextStyle(color: theme.colorScheme.error)),
            ],
            const SizedBox(height: 24),
            Wrap(
              spacing: 12,
              runSpacing: 12,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                FilledButton(
                  onPressed: widget.isSubmitting ? null : _submit,
                  child: widget.isSubmitting
                      ? const SizedBox.square(
                          dimension: 18,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : Text(widget.submitLabel),
                ),
                TextButton(
                  onPressed: widget.isSubmitting ? null : widget.onCancel,
                  child: const Text('Cancel'),
                ),
                if (widget.onDelete != null)
                  OutlinedButton.icon(
                    onPressed: widget.isSubmitting ? null : widget.onDelete,
                    icon: Icon(Pixel.trash, color: theme.colorScheme.error),
                    label: Text(
                      'Delete',
                      style: TextStyle(color: theme.colorScheme.error),
                    ),
                    style: OutlinedButton.styleFrom(
                      side: BorderSide(color: theme.colorScheme.error),
                    ),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
