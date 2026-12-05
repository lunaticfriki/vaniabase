import 'package:core/modules/notes/domain/value_objects/note_color.dart';
import 'package:core/modules/notes/domain/value_objects/note_importance.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:frontend/modules/notes/application/folder/note_folder_read_model.dart';
import 'package:frontend/modules/notes/presentation/note_color/note_color_background_util.dart';
import 'package:frontend/modules/notes/presentation/note_color/note_color_picker_view.dart';
import 'package:frontend/modules/notes/presentation/note_importance/note_importance_picker_view.dart';
import 'package:frontend/shared/rich_text_editor/rich_text_editor.dart';
import 'package:frontend/shared/rich_text_editor/rich_text_toolbar_view.dart';
import 'package:pixelarticons/pixel.dart';

typedef NoteFormSubmit =
    void Function({
      required String folderId,
      required String title,
      required String body,
      required bool pinned,
      required NoteColor color,
      required NoteImportance importance,
    });

class NoteFormInitialValues {
  const NoteFormInitialValues({
    required this.folderId,
    this.title = '',
    this.body = '',
    this.pinned = false,
    this.locked = false,
    this.color = NoteColor.none,
    this.importance = NoteImportance.low,
  });

  final String folderId;
  final String title;
  final String body;
  final bool pinned;

  final bool locked;

  final NoteColor color;

  final NoteImportance importance;
}

class NoteFormView extends StatefulWidget {
  const NoteFormView({
    required this.submitLabel,
    required this.editor,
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
    this.onColorChanged,
    this.onImportanceChanged,
    super.key,
  });

  final String? formTitle;

  final String? subtitle;

  final String submitLabel;
  final RichTextEditor editor;
  final List<NoteFolderReadModel> folders;
  final NoteFormInitialValues initial;
  final bool isSubmitting;
  final String? errorMessage;
  final NoteFormSubmit onSubmit;
  final VoidCallback onBack;

  final VoidCallback? onDelete;

  final VoidCallback? onTogglePin;

  final NoteFormSubmit? onToggleLock;

  final ValueChanged<NoteColor>? onColorChanged;

  final ValueChanged<NoteImportance>? onImportanceChanged;

  @override
  State<NoteFormView> createState() => _NoteFormViewState();
}

class _NoteFormViewState extends State<NoteFormView> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _title;
  late final RichTextEditorController _body;
  late String _bodyBaseline;
  bool _bodyDirty = false;
  late String _folderId;
  late bool _pinned;
  late NoteColor _color;
  late NoteImportance _importance;

  bool _folderMissing = false;

  @override
  void initState() {
    super.initState();
    _title = TextEditingController(text: widget.initial.title)
      ..addListener(_onTextChanged);
    _body = widget.editor.createController(content: widget.initial.body)
      ..addListener(_onBodyChanged);
    _bodyBaseline = _body.content;
    _folderId = widget.initial.folderId;
    _pinned = widget.initial.pinned;
    _color = widget.initial.color;
    _importance = widget.initial.importance;
  }

  @override
  void didUpdateWidget(NoteFormView oldWidget) {
    super.didUpdateWidget(oldWidget);
    final saved = widget.initial;
    final old = oldWidget.initial;
    if (saved.title != old.title) _follow(_title, saved.title);
    if (saved.body != old.body) _followBody(saved.body);
    if (saved.folderId != old.folderId) _folderId = saved.folderId;
    if (saved.pinned != old.pinned) _pinned = saved.pinned;
    if (saved.color != old.color) _color = saved.color;
    if (saved.importance != old.importance) _importance = saved.importance;
  }

  static void _follow(TextEditingController controller, String saved) {
    if (controller.text != saved && controller.text.trim() == saved.trim()) {
      controller.text = saved;
    }
  }

  void _followBody(String saved) {
    final current = _body.content;
    _bodyBaseline = current.trim() == saved.trim() ? current : saved;
    _bodyDirty = current != _bodyBaseline;
  }

  @override
  void dispose() {
    _title.dispose();
    _body.dispose();
    super.dispose();
  }

  void _onTextChanged() => setState(() {});

  void _onBodyChanged() {
    final dirty = _body.content != _bodyBaseline;
    if (dirty != _bodyDirty) setState(() => _bodyDirty = dirty);
  }

  bool get _locked => widget.initial.locked;

  bool get _dirty =>
      _title.text != widget.initial.title ||
      _bodyDirty ||
      _folderId != widget.initial.folderId ||
      (widget.onTogglePin == null && _pinned != widget.initial.pinned) ||
      (widget.onColorChanged == null && _color != widget.initial.color) ||
      (widget.onImportanceChanged == null &&
          _importance != widget.initial.importance);

  bool get _canSubmit => !widget.isSubmitting && !_locked;

  NoteFolderReadModel? get _currentFolder =>
      widget.folders.where((f) => f.id == _folderId).firstOrNull;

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
      body: _body.content,
      pinned: _pinned,
      color: _color,
      importance: _importance,
    );
  }

  void _selectColor(NoteColor color) {
    final onColorChanged = widget.onColorChanged;
    if (onColorChanged != null) return onColorChanged(color);
    setState(() => _color = color);
  }

  void _selectImportance(NoteImportance importance) {
    final onImportanceChanged = widget.onImportanceChanged;
    if (onImportanceChanged != null) return onImportanceChanged(importance);
    setState(() => _importance = importance);
  }

  void _togglePin() {
    final onTogglePin = widget.onTogglePin;
    if (onTogglePin != null) return onTogglePin();
    setState(() => _pinned = !_pinned);
  }

  void _toggleLock() {
    final onToggleLock = widget.onToggleLock!;
    if (!_locked && !_validate()) return;
    onToggleLock(
      folderId: _folderId,
      title: _title.text,
      body: _body.content,
      pinned: _pinned,
      color: _color,
      importance: _importance,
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
    final background = noteColorBackgroundUtil(_color, theme);
    return Material(
      type: background == null
          ? MaterialType.transparency
          : MaterialType.canvas,
      color: background,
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
                padding: const EdgeInsets.fromLTRB(16, 0, 4, 8),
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
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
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
                      style: theme.textTheme.headlineMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                      validator: (value) => (value ?? '').trim().isEmpty
                          ? 'A note needs a title'
                          : null,
                    ),
                    if (!_locked) ...[
                      const SizedBox(height: 4),
                      RichTextToolbarView(
                        key: const ValueKey('note-form-toolbar'),
                        controller: _body,
                        enabled: editable,
                      ),
                      const Divider(height: 1),
                    ],
                  ],
                ),
              ),
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
                  children: [
                    widget.editor.build(
                      key: const ValueKey('note-form-body'),
                      controller: _body,
                      readOnly: !editable,
                      placeholder: 'Note',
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
        const SizedBox(width: 16),
        Expanded(
          child: Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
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
          ),
        ),
      ],
    );
  }

  Widget _actions(ThemeData theme) {
    final busy = widget.isSubmitting;
    return Row(
      mainAxisAlignment: MainAxisAlignment.end,
      children: [
        NoteImportancePickerView(
          key: const ValueKey('note-form-importance'),
          selected: _importance,
          enabled: !busy,
          onSelected: _selectImportance,
        ),
        NoteColorPickerView(
          key: const ValueKey('note-form-color'),
          selected: _color,
          enabled: !busy,
          onSelected: _selectColor,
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
        if (!_locked)
          IconButton(
            key: const ValueKey('note-form-submit'),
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
