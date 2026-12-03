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
/// (`/notes/:id`). The header (back on the left; date and folder on the
/// right) and the row of actions under it (pin, lock, delete, save) stay at
/// the top while the fields scroll under them, so a long note never hides
/// them.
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

  /// Shown in the header ("New note") when there's no [subtitle].
  final String? formTitle;

  /// Shown in the header next to the folder (when the note was last
  /// edited).
  final String? subtitle;

  /// Tooltip of the save icon.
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

  /// Set when saving was refused because no folder is chosen.
  bool _folderMissing = false;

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

  NoteFolderReadModel? get _currentFolder =>
      widget.folders.where((f) => f.id == _folderId).firstOrNull;

  /// Validates the fields and that a folder is chosen.
  bool _validate() {
    final fieldsValid = _formKey.currentState?.validate() ?? false;
    final hasFolder = _currentFolder != null;
    if (!hasFolder) setState(() => _folderMissing = true);
    return fieldsValid && hasFolder;
  }

  void _submit() {
    if (!_canSubmit) return;
    if (!_validate()) return;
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
    if (!_locked && !_validate()) return;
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
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
                child: _header(theme, editable),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
                child: _actions(theme),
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
                    if (_locked) ...[
                      Text(
                        'Locked: unlock to edit',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                      const SizedBox(height: 8),
                    ],
                    TextFormField(
                      key: const ValueKey('note-form-title'),
                      controller: _title,
                      readOnly: !editable,
                      autofocus: widget.initial.title.isEmpty && !_locked,
                      textInputAction: TextInputAction.next,
                      maxLength: _locked ? null : 200,
                      // Underlined only while typing in it.
                      decoration: InputDecoration(
                        hintText: 'Title',
                        counterText: '',
                        border: InputBorder.none,
                        enabledBorder: InputBorder.none,
                        disabledBorder: InputBorder.none,
                        focusedBorder: editable
                            ? const UnderlineInputBorder()
                            : InputBorder.none,
                        errorBorder: UnderlineInputBorder(
                          borderSide: BorderSide(
                            color: theme.colorScheme.error,
                          ),
                        ),
                      ),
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

  /// Back on the left; when it was edited (or "New note") and the folder
  /// on the right. The folder name opens a menu to move the note.
  Widget _header(ThemeData theme, bool editable) {
    final busy = widget.isSubmitting;
    final info = widget.subtitle ?? widget.formTitle;
    final muted = theme.textTheme.bodySmall?.copyWith(
      color: theme.colorScheme.onSurfaceVariant,
    );
    final folder = _currentFolder;
    return Row(
      children: [
        IconButton(
          key: const ValueKey('note-form-back'),
          onPressed: busy ? null : _back,
          icon: const Icon(Pixel.arrowleft),
          tooltip: 'Back',
        ),
        const Spacer(),
        if (info != null)
          Flexible(
            child: Text(
              info,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: muted,
            ),
          ),
        if (info != null) Text(' · ', style: muted),
        Flexible(
          child: PopupMenuButton<String>(
            key: const ValueKey('note-form-folder'),
            enabled: editable,
            tooltip: 'Move to folder',
            initialValue: folder?.id,
            onSelected: (id) => setState(() {
              _folderId = id;
              _folderMissing = false;
            }),
            itemBuilder: (context) => [
              for (final f in widget.folders)
                PopupMenuItem(value: f.id, child: Text(f.name)),
            ],
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 8),
              child: Text(
                folder?.name ?? 'Choose a folder',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: folder == null && _folderMissing
                      ? theme.colorScheme.error
                      : theme.colorScheme.primary,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  /// Pin, lock, delete and save, under the header.
  Widget _actions(ThemeData theme) {
    final busy = widget.isSubmitting;
    return Row(
      children: [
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
        if (!_locked)
          IconButton(
            key: const ValueKey('note-form-submit'),
            // An open note with nothing new to save has nothing to do.
            onPressed: busy || (widget.onToggleLock != null && !_dirty)
                ? null
                : _submit,
            icon: busy
                ? const SizedBox.square(
                    dimension: 18,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Icon(Pixel.save),
            color: theme.colorScheme.primary,
            tooltip: widget.submitLabel,
          ),
      ],
    );
  }
}
