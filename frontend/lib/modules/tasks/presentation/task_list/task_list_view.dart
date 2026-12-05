import 'package:core/modules/tasks/domain/value_objects/task_importance.dart';
import 'package:flutter/material.dart';
import 'package:frontend/modules/tasks/application/task/task_read_model.dart';
import 'package:frontend/modules/tasks/presentation/task_list/task_tile_view.dart';
import 'package:pixelarticons/pixel.dart';

const tasksTitle = 'Tasks';

class TaskListView extends StatelessWidget {
  const TaskListView({
    required this.pending,
    required this.completed,
    required this.onTaskTap,
    required this.onToggleCompleted,
    required this.onImportanceChanged,
    required this.onNewTask,
    required this.onShowCompleted,
    super.key,
  });

  final List<TaskReadModel> pending;
  final List<TaskReadModel> completed;
  final void Function(TaskReadModel task) onTaskTap;
  final void Function(TaskReadModel task) onToggleCompleted;
  final void Function(TaskReadModel task, TaskImportance importance)
  onImportanceChanged;
  final VoidCallback onNewTask;
  final VoidCallback onShowCompleted;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final muted = theme.textTheme.bodySmall?.copyWith(
      color: theme.colorScheme.onSurfaceVariant,
    );
    return Scaffold(
      backgroundColor: Colors.transparent,
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 96),
        children: [
          Text(
            tasksTitle,
            style: theme.textTheme.headlineSmall?.copyWith(
              color: theme.colorScheme.primary,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            '${pending.length} to do · ${completed.length} done',
            style: muted,
          ),
          const SizedBox(height: 12),
          if (pending.isEmpty && completed.isEmpty)
            const Padding(
              padding: EdgeInsets.all(24),
              child: Center(child: Text('No tasks yet.')),
            ),
          if (pending.isEmpty && completed.isNotEmpty)
            const Padding(
              padding: EdgeInsets.all(24),
              child: Center(child: Text('All done.')),
            ),
          for (final task in pending) _tile(task),
          if (completed.isNotEmpty) ...[
            const SizedBox(height: 8),
            Align(
              alignment: Alignment.centerLeft,
              child: TextButton.icon(
                key: const ValueKey('tasks-show-completed'),
                onPressed: onShowCompleted,
                icon: const Icon(Pixel.check),
                label: Text('Completed (${completed.length})'),
              ),
            ),
          ],
        ],
      ),
      floatingActionButton: FloatingActionButton(
        key: const ValueKey('new-task'),
        heroTag: 'new-task-fab',
        onPressed: onNewTask,
        tooltip: 'New task',
        child: const Icon(Pixel.plus),
      ),
    );
  }

  Widget _tile(TaskReadModel task) => TaskTileView(
    key: ValueKey(task.id),
    task: task,
    onTap: () => onTaskTap(task),
    onToggleCompleted: () => onToggleCompleted(task),
    onImportanceChanged: (importance) => onImportanceChanged(task, importance),
  );
}
