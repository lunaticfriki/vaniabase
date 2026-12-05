import 'package:core/modules/tasks/domain/value_objects/task_importance.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:frontend/modules/tasks/presentation/task_importance/task_importance_picker_view.dart';
import 'package:pixelarticons/pixel.dart';

typedef TaskFormSubmit =
    void Function({required String name, required TaskImportance importance});

class TaskFormInitialValues {
  const TaskFormInitialValues({
    this.name = '',
    this.completed = false,
    this.importance = TaskImportance.low,
  });

  final String name;
  final bool completed;
  final TaskImportance importance;
}

class TaskFormView extends StatefulWidget {
  const TaskFormView({
    required this.formTitle,
    required this.submitLabel,
    required this.initial,
    required this.isSubmitting,
    required this.errorMessage,
    required this.onSubmit,
    required this.onBack,
    this.onToggleCompleted,
    this.onImportanceChanged,
    this.onDelete,
    super.key,
  });

  final String formTitle;
  final String submitLabel;
  final TaskFormInitialValues initial;
  final bool isSubmitting;
  final String? errorMessage;
  final TaskFormSubmit onSubmit;
  final VoidCallback onBack;
  final VoidCallback? onToggleCompleted;
  final ValueChanged<TaskImportance>? onImportanceChanged;
  final VoidCallback? onDelete;

  @override
  State<TaskFormView> createState() => _TaskFormViewState();
}

class _TaskFormViewState extends State<TaskFormView> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _name;
  late TaskImportance _importance;

  @override
  void initState() {
    super.initState();
    _name = TextEditingController(text: widget.initial.name);
    _importance = widget.initial.importance;
  }

  @override
  void didUpdateWidget(TaskFormView oldWidget) {
    super.didUpdateWidget(oldWidget);
    final saved = widget.initial;
    if (saved.importance != oldWidget.initial.importance) {
      _importance = saved.importance;
    }
    if (saved.name != oldWidget.initial.name &&
        _name.text != saved.name &&
        _name.text.trim() == saved.name.trim()) {
      _name.text = saved.name;
    }
  }

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  void _submit() {
    if (widget.isSubmitting) return;
    if (!(_formKey.currentState?.validate() ?? false)) return;
    widget.onSubmit(name: _name.text, importance: _importance);
  }

  void _selectImportance(TaskImportance importance) {
    final onImportanceChanged = widget.onImportanceChanged;
    if (onImportanceChanged != null) return onImportanceChanged(importance);
    setState(() => _importance = importance);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final busy = widget.isSubmitting;
    final error = widget.errorMessage;
    final onToggleCompleted = widget.onToggleCompleted;
    final onDelete = widget.onDelete;
    return CallbackShortcuts(
      bindings: {
        const SingleActivator(LogicalKeyboardKey.keyS, meta: true): _submit,
        const SingleActivator(LogicalKeyboardKey.keyS, control: true): _submit,
      },
      child: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Row(
              children: [
                IconButton(
                  key: const ValueKey('task-form-back'),
                  onPressed: busy ? null : widget.onBack,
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
                if (onDelete != null)
                  IconButton(
                    key: const ValueKey('task-form-delete'),
                    onPressed: busy ? null : onDelete,
                    icon: Icon(Pixel.trash, color: theme.colorScheme.error),
                    tooltip: 'Delete task',
                  ),
              ],
            ),
            const SizedBox(height: 16),
            TextFormField(
              key: const ValueKey('task-form-name'),
              controller: _name,
              enabled: !busy,
              autofocus: widget.initial.name.isEmpty,
              maxLength: 200,
              textInputAction: TextInputAction.done,
              onFieldSubmitted: (_) => _submit(),
              decoration: const InputDecoration(
                labelText: 'Task',
                border: OutlineInputBorder(),
              ),
              validator: (value) =>
                  (value ?? '').trim().isEmpty ? 'A task needs a name' : null,
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Text('Importance', style: theme.textTheme.bodyMedium),
                const SizedBox(width: 8),
                TaskImportancePickerView(
                  key: const ValueKey('task-form-importance'),
                  selected: _importance,
                  onSelected: _selectImportance,
                  enabled: !busy,
                ),
                Text(
                  TaskImportancePickerView.labelOf(_importance),
                  style: theme.textTheme.bodyMedium,
                ),
              ],
            ),
            if (onToggleCompleted != null)
              CheckboxListTile(
                key: const ValueKey('task-form-completed'),
                contentPadding: EdgeInsets.zero,
                controlAffinity: ListTileControlAffinity.leading,
                title: const Text('Completed'),
                value: widget.initial.completed,
                onChanged: busy ? null : (_) => onToggleCompleted(),
              ),
            if (error != null) ...[
              const SizedBox(height: 8),
              Text(error, style: TextStyle(color: theme.colorScheme.error)),
            ],
            const SizedBox(height: 16),
            Align(
              alignment: Alignment.centerRight,
              child: FilledButton(
                key: const ValueKey('task-form-submit'),
                onPressed: busy ? null : _submit,
                child: Text(widget.submitLabel),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
