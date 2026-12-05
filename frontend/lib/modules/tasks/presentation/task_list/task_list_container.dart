import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:frontend/composition_root.dart';
import 'package:frontend/modules/tasks/application/task/task_read_service.dart';
import 'package:frontend/modules/tasks/application/task/task_write_service.dart';
import 'package:frontend/modules/tasks/application/task_list/task_list_state_service.dart';
import 'package:frontend/modules/tasks/presentation/run_task_change_util.dart';
import 'package:frontend/modules/tasks/presentation/task_list/task_list_view.dart';
import 'package:go_router/go_router.dart';

class TaskListContainer extends StatefulWidget {
  const TaskListContainer({super.key});

  @override
  State<TaskListContainer> createState() => _TaskListContainerState();
}

class _TaskListContainerState extends State<TaskListContainer> {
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
          TaskListLoaded(:final pending, :final completed) => TaskListView(
            pending: pending,
            completed: completed,
            onTaskTap: (task) => context.push('/tasks/${task.id}'),
            onToggleCompleted: (task) => runTaskChangeUtil(
              context,
              () => _stateService.toggleCompleted(task),
            ),
            onImportanceChanged: (task, importance) => runTaskChangeUtil(
              context,
              () => _stateService.changeImportance(task, importance),
            ),
            onNewTask: () => context.push('/tasks/new'),
            onShowCompleted: () => context.go('/tasks/completed'),
          ),
        },
      ),
    );
  }
}
