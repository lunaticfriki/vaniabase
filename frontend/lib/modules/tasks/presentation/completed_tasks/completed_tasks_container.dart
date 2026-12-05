import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:frontend/composition_root.dart';
import 'package:frontend/modules/tasks/application/task/task_read_model.dart';
import 'package:frontend/modules/tasks/application/task/task_read_service.dart';
import 'package:frontend/modules/tasks/application/task/task_write_service.dart';
import 'package:frontend/modules/tasks/application/task_list/task_list_state_service.dart';
import 'package:frontend/modules/tasks/presentation/completed_tasks/completed_tasks_view.dart';
import 'package:frontend/modules/tasks/presentation/run_task_change_util.dart';
import 'package:go_router/go_router.dart';

class CompletedTasksContainer extends StatefulWidget {
  const CompletedTasksContainer({super.key});

  @override
  State<CompletedTasksContainer> createState() =>
      _CompletedTasksContainerState();
}

class _CompletedTasksContainerState extends State<CompletedTasksContainer> {
  late final TaskListStateService _stateService;

  @override
  void initState() {
    super.initState();
    _stateService = TaskListStateService(
      getIt<TaskReadService>(),
      getIt<TaskWriteService>(),
    );
  }

  @override
  void dispose() {
    _stateService.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider.value(
      value: _stateService,
      child: BlocBuilder<TaskListStateService, TaskListState>(
        builder: (context, state) => switch (state) {
          TaskListLoading() => const Center(child: CircularProgressIndicator()),
          TaskListError(:final message) => Center(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Text(message, textAlign: TextAlign.center),
            ),
          ),
          TaskListLoaded(:final completed) => CompletedTasksView(
            tasks: completed,
            onTaskTap: (task) => context.push('/tasks/${task.id}'),
            onReopen: (task) => runTaskChangeUtil(
              context,
              () => _stateService.toggleCompleted(task),
            ),
            onDelete: (task) => _confirmAndDelete(context, task),
          ),
        },
      ),
    );
  }

  Future<void> _confirmAndDelete(
    BuildContext context,
    TaskReadModel task,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete task forever'),
        content: Text(
          '"${task.name}" will be permanently deleted. This cannot be undone.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            key: const ValueKey('task-delete-confirm'),
            style: FilledButton.styleFrom(
              backgroundColor: Theme.of(context).colorScheme.error,
            ),
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (confirmed == true && context.mounted) {
      await runTaskChangeUtil(context, () => _stateService.delete(task));
    }
  }
}
