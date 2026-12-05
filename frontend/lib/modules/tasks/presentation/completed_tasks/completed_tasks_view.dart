import 'package:flutter/material.dart';
import 'package:frontend/modules/tasks/application/task/task_read_model.dart';
import 'package:pixelarticons/pixel.dart';

const completedTasksTitle = 'Completed tasks';

class CompletedTasksView extends StatelessWidget {
  const CompletedTasksView({
    required this.tasks,
    required this.onTaskTap,
    required this.onReopen,
    required this.onDelete,
    super.key,
  });

  final List<TaskReadModel> tasks;
  final void Function(TaskReadModel task) onTaskTap;
  final void Function(TaskReadModel task) onReopen;
  final void Function(TaskReadModel task) onDelete;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Text(
          completedTasksTitle,
          style: theme.textTheme.headlineSmall?.copyWith(
            color: theme.colorScheme.primary,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          '${tasks.length} ${tasks.length == 1 ? 'task' : 'tasks'} done',
          style: theme.textTheme.bodySmall?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 12),
        if (tasks.isEmpty)
          const Padding(
            padding: EdgeInsets.all(24),
            child: Center(child: Text('No completed tasks.')),
          ),
        for (final task in tasks)
          ListTile(
            key: ValueKey(task.id),
            contentPadding: const EdgeInsets.only(left: 4, right: 4),
            onTap: () => onTaskTap(task),
            leading: Icon(Pixel.check, color: theme.colorScheme.primary),
            title: Text(
              task.name,
              style: theme.textTheme.bodyLarge?.copyWith(
                decoration: TextDecoration.lineThrough,
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                IconButton(
                  key: ValueKey('task-reopen-${task.id}'),
                  onPressed: () => onReopen(task),
                  icon: const Icon(Pixel.undo),
                  tooltip: 'Mark as not done',
                ),
                IconButton(
                  key: ValueKey('task-delete-${task.id}'),
                  onPressed: () => onDelete(task),
                  icon: Icon(Pixel.trash, color: theme.colorScheme.error),
                  tooltip: 'Delete forever',
                ),
              ],
            ),
          ),
      ],
    );
  }
}
