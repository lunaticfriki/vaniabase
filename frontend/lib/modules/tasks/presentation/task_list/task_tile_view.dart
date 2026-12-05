import 'package:core/modules/tasks/domain/value_objects/task_importance.dart';
import 'package:flutter/material.dart';
import 'package:frontend/modules/tasks/application/task/task_read_model.dart';
import 'package:frontend/modules/tasks/presentation/task_importance/task_importance_picker_view.dart';

class TaskTileView extends StatelessWidget {
  const TaskTileView({
    required this.task,
    required this.onTap,
    required this.onToggleCompleted,
    required this.onImportanceChanged,
    super.key,
  });

  final TaskReadModel task;
  final VoidCallback onTap;
  final VoidCallback onToggleCompleted;
  final ValueChanged<TaskImportance> onImportanceChanged;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return ListTile(
      contentPadding: const EdgeInsets.only(left: 4, right: 4),
      onTap: onTap,
      leading: Checkbox(
        key: ValueKey('task-completed-${task.id}'),
        value: task.completed,
        onChanged: (_) => onToggleCompleted(),
      ),
      title: Text(
        task.name,
        style: task.completed
            ? theme.textTheme.bodyLarge?.copyWith(
                decoration: TextDecoration.lineThrough,
                color: theme.colorScheme.onSurfaceVariant,
              )
            : theme.textTheme.bodyLarge,
      ),
      trailing: TaskImportancePickerView(
        key: ValueKey('task-importance-${task.id}'),
        selected: task.importance,
        onSelected: onImportanceChanged,
        compact: true,
      ),
    );
  }
}
