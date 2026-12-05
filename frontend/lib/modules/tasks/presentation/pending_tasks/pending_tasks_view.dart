import 'package:core/modules/tasks/domain/value_objects/task_importance.dart';
import 'package:flutter/material.dart';
import 'package:frontend/modules/tasks/application/task/task_read_model.dart';
import 'package:frontend/modules/tasks/presentation/task_list/task_tile_view.dart';

const pendingTasksTitle = 'Tasks to do';

class PendingTasksView extends StatelessWidget {
  const PendingTasksView({
    required this.tasks,
    required this.total,
    required this.onTaskTap,
    required this.onComplete,
    required this.onImportanceChanged,
    required this.onSeeAll,
    this.loading = false,
    this.errorMessage,
    super.key,
  });

  final List<TaskReadModel> tasks;
  final int total;
  final void Function(TaskReadModel task) onTaskTap;
  final void Function(TaskReadModel task) onComplete;
  final void Function(TaskReadModel task, TaskImportance importance)
  onImportanceChanged;
  final VoidCallback onSeeAll;
  final bool loading;
  final String? errorMessage;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final more = total - tasks.length;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                pendingTasksTitle,
                style: theme.textTheme.headlineSmall?.copyWith(
                  color: theme.colorScheme.primary,
                ),
              ),
            ),
            TextButton(onPressed: onSeeAll, child: const Text('See all')),
          ],
        ),
        const SizedBox(height: 8),
        ..._body(theme),
        if (more > 0)
          Padding(
            padding: const EdgeInsets.only(left: 16, top: 4),
            child: Text(
              '+$more more',
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ),
      ],
    );
  }

  List<Widget> _body(ThemeData theme) {
    if (loading) {
      return const [
        Padding(
          padding: EdgeInsets.symmetric(vertical: 16),
          child: Center(child: CircularProgressIndicator()),
        ),
      ];
    }
    final error = errorMessage;
    if (error != null) {
      return [
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 16),
          child: Text(
            error,
            textAlign: TextAlign.center,
            style: TextStyle(color: theme.colorScheme.error),
          ),
        ),
      ];
    }
    if (tasks.isEmpty) {
      return const [
        Padding(
          padding: EdgeInsets.symmetric(vertical: 16),
          child: Center(child: Text('Nothing to do.')),
        ),
      ];
    }
    return [
      for (final task in tasks)
        TaskTileView(
          key: ValueKey(task.id),
          task: task,
          onTap: () => onTaskTap(task),
          onToggleCompleted: () => onComplete(task),
          onImportanceChanged: (importance) =>
              onImportanceChanged(task, importance),
        ),
    ];
  }
}
