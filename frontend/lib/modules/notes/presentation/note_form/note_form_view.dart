import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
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
    this.locked = false,
  });

  final String folderId;
  final String title;
  final String body;
  final bool pinned;

  /// Read-only: the fields can't be changed and there's nothing to save.
  final bool locked;
}

/// A note, open for writing: the new-note page and every existing note
/// (`/notes/:id`). The toolbar (back, pin, lock, delete, save) stays at the
/// top while the fields scroll under it, so a long note never hides it.
/// Fills its pane with 16px padding, like the notes list.
///
/// [initial] is the note as last saved: when it changes (after a save),
/// the fields follow it unless something new was typed since.
class NoteFormView extends StatefulWidget {
  const NoteFormView({
    required this.submitLabel,
    required this.folders,
    required this.initial,
    required this.isSubmitting,
    required this.errorMessage,
    required this.onSubmit,
    required this.onBack,
    this.formTitle,
    this.subtitle,
    this.onDelete,
    this.onTogglePin,
    this.onToggleLock,
    super.key,
  });

  /// Shown in the toolbar ("New note"); an open note has none.
  final String? formTitle;

  /// Small line above the title field (e.g. when the note was last edited).
  final String? subtitle;
  final String submitLabel;
  final List<NoteFolderReadModel> folders;
  final NoteFormInitialValues initial;
  final bool isSubmitting;
  final String? errorMessage;
  final NoteFormSubmit onSubmit;
  final VoidCallback onBack;

  /// Shows a delete button when given (existing notes only).
  final VoidCallback? onDelete;

  /// When given, the pin is saved right away by the caller; otherwise it's
  /// part of the form and goes out with [onSubmit].
  final VoidCallback? onTogglePin;

  /// Shows the lock button when given (existing notes only). Gets what's in
  /// the form, so locking can save it first.
  final NoteFormSubmit? onToggleLock;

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
    _title = TextEditingController(text: widget.initial.title)
      ..addListener(_onTextChanged);
    _body = TextEditingController(text: widget.initial.body)
      ..addListener(_onTextChanged);
    _folderId = widget.initial.folderId;
    _pinned = widget.initial.pinned;
  }

  @override
  void didUpdateWidget(NoteFormView oldWidget) {
    super.didUpdateWidget(oldWidget);
    final saved = widget.initial;
    final old = oldWidget.initial;
    // Saving trims; take the trimmed text unless more was typed meanwhile.
    if (saved.title != old.title) _follow(_title, saved.title);
    if (saved.body != old.body) _follow(_body, saved.body);
    if (saved.folderId != old.folderId) _folderId = saved.folderId;
    if (saved.pinned != old.pinned) _pinned = saved.pinned;
  }

  static void _follow(TextEditingController controller, String saved) {
    if (controller.text != saved && controller.text.trim() == saved.trim()) {
      controller.text = saved;
    }
  }

  @override
  void dispose() {
    _title.dispose();
    _body.dispose();
    super.dispose();
  }

  void _onTextChanged() => setState(() {});

  bool get _locked => widget.initial.locked;

  bool get _dirty =>
      _title.text != widget.initial.title ||
      _body.text != widget.initial.body ||
      _folderId != widget.initial.folderId ||
      (widget.onTogglePin == null && _pinned != widget.initial.pinned);

  bool get _canSubmit => !widget.isSubmitting && !_locked;

  void _submit() {
    if (!_canSubmit) return;
    if (!(_formKey.currentState?.validate() ?? false)) return;
    widget.onSubmit(
      folderId: _folderId,
      title: _title.text,
      body: _body.text,
      pinned: _pinned,
    );
  }

  void _togglePin() {
    final onTogglePin = widget.onTogglePin;
    if (onTogglePin != null) return onTogglePin();
    setState(() => _pinned = !_pinned);
  }

  void _toggleLock() {
    final onToggleLock = widget.onToggleLock!;
    // Locking saves the form, so it has to be valid.
    if (!_locked && !(_formKey.currentState?.validate() ?? false)) return;
    onToggleLock(
      folderId: _folderId,
      title: _title.text,
      body: _body.text,
      pinned: _pinned,
    );
  }

  Future<void> _back() async {
    if (!_dirty || _locked) return widget.onBack();
    final discard = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Discard changes?'),
        content: const Text('What you changed since the last save is lost.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Keep editing'),
          ),
          FilledButton(
            key: const ValueKey('note-form-discard'),
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Discard'),
          ),
        ],
      ),
    );
    if (discard == true && mounted) widget.onBack();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final error = widget.errorMessage;
    final folderExists = widget.folders.any((f) => f.id == _folderId);
    final subtitle = widget.subtitle;
    final editable = !widget.isSubmitting && !_locked;
    // Its own Material, like NoteFolderSidebarView: field highlights and
    // ink are painted here, not on the app shell's Material.
    return Material(
      type: MaterialType.transparency,
      child: CallbackShortcuts(
        bindings: {
          const SingleActivator(LogicalKeyboardKey.keyS, meta: true): _submit,
          const SingleActivator(LogicalKeyboardKey.keyS, control: true):
              _submit,
        },
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
                child: _toolbar(theme),
              ),
              if (error != null)
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
                  child: Text(
                    error,
                    style: TextStyle(color: theme.colorScheme.error),
                  ),
                ),
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
                  children: [
                    if (subtitle != null || _locked) ...[
                      Text(
                        [
                          ?subtitle,
                          if (_locked) 'Locked: unlock to edit',
                        ].join(' · '),
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                      const SizedBox(height: 16),
                    ],
                    DropdownButtonFormField<String>(
                      key: const ValueKey('note-form-folder'),
                      initialValue: folderExists ? _folderId : null,
                      decoration: const InputDecoration(labelText: 'Folder'),
                      items: [
                        for (final folder in widget.folders)
                          DropdownMenuItem(
                            value: folder.id,
                            child: Text(folder.name),
                          ),
                      ],
                      onChanged: editable
                          ? (id) {
                              if (id != null) setState(() => _folderId = id);
                            }
                          : null,
                      validator: (id) => id == null ? 'Choose a folder' : null,
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      key: const ValueKey('note-form-title'),
                      controller: _title,
                      readOnly: !editable,
                      autofocus: widget.initial.title.isEmpty && !_locked,
                      textInputAction: TextInputAction.next,
                      maxLength: _locked ? null : 200,
                      decoration: const InputDecoration(labelText: 'Title'),
                      style: theme.textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                      validator: (value) => (value ?? '').trim().isEmpty
                          ? 'A note needs a title'
                          : null,
                    ),
                    const SizedBox(height: 8),
                    TextFormField(
                      key: const ValueKey('note-form-body'),
                      controller: _body,
                      readOnly: !editable,
                      keyboardType: TextInputType.multiline,
                      minLines: 12,
                      maxLines: null,
                      decoration: const InputDecoration(
                        labelText: 'Note',
                        alignLabelWithHint: true,
                      ),
                      style: theme.textTheme.bodyLarge,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _toolbar(ThemeData theme) {
    final busy = widget.isSubmitting;
    final formTitle = widget.formTitle;
    return Row(
      children: [
        IconButton(
          key: const ValueKey('note-form-back'),
          onPressed: busy ? null : _back,
          icon: const Icon(Pixel.arrowleft),
          tooltip: 'Back',
        ),
        const SizedBox(width: 8),
        Expanded(
          child: formTitle == null
              ? const SizedBox.shrink()
              : Text(
                  formTitle,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.headlineSmall?.copyWith(
                    color: theme.colorScheme.primary,
                  ),
                ),
        ),
        IconButton(
          key: const ValueKey('note-form-pin'),
          onPressed: busy ? null : _togglePin,
          isSelected: _pinned,
          icon: const Icon(Pixel.pin),
          color: _pinned ? theme.colorScheme.primary : null,
          tooltip: _pinned ? 'Unpin' : 'Pin',
        ),
        if (widget.onToggleLock != null)
          IconButton(
            key: const ValueKey('note-form-lock'),
            onPressed: busy ? null : _toggleLock,
            isSelected: _locked,
            icon: Icon(_locked ? Pixel.lock : Pixel.lockopen),
            color: _locked ? theme.colorScheme.primary : null,
            tooltip: _locked ? 'Unlock to edit' : 'Lock',
          ),
        if (widget.onDelete != null)
          IconButton(
            key: const ValueKey('note-form-delete'),
            onPressed: busy || _locked ? null : widget.onDelete,
            icon: const Icon(Pixel.trash),
            color: theme.colorScheme.error,
            tooltip: 'Delete',
          ),
        if (!_locked) ...[
          const SizedBox(width: 8),
          FilledButton(
            key: const ValueKey('note-form-submit'),
            // An open note with nothing new to save has nothing to do.
            onPressed: busy || (widget.onToggleLock != null && !_dirty)
                ? null
                : _submit,
            child: busy
                ? const SizedBox.square(
                    dimension: 18,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : Text(widget.submitLabel),
          ),
        ],
      ],
    );
  }
}
