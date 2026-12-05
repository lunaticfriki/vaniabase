import 'package:core/modules/tasks/domain/value_objects/task_importance.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:frontend/composition_root.dart';
import 'package:frontend/modules/tasks/application/pending_tasks/pending_tasks_state_service.dart';
import 'package:frontend/modules/tasks/application/task/task_read_model.dart';
import 'package:frontend/modules/tasks/application/task/task_read_service.dart';
import 'package:frontend/modules/tasks/application/task/task_write_service.dart';
import 'package:frontend/modules/tasks/presentation/pending_tasks/pending_tasks_view.dart';
import 'package:frontend/modules/tasks/presentation/run_task_change_util.dart';
import 'package:go_router/go_router.dart';

class PendingTasksContainer extends StatefulWidget {
  const PendingTasksContainer({super.key});

  @override
  State<PendingTasksContainer> createState() => _PendingTasksContainerState();
}

class _PendingTasksContainerState extends State<PendingTasksContainer> {
  late final PendingTasksStateService _stateService;

  @override
  void initState() {
    super.initState();
    _stateService = PendingTasksStateService(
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
    void onTaskTap(TaskReadModel task) => context.push('/tasks/${task.id}');
    void onSeeAll() => context.go('/tasks');
    void onComplete(TaskReadModel task) =>
        runTaskChangeUtil(context, () => _stateService.complete(task));
    void onImportanceChanged(TaskReadModel task, TaskImportance importance) =>
        runTaskChangeUtil(
          context,
          () => _stateService.changeImportance(task, importance),
        );

    return BlocProvider.value(
      value: _stateService,
      child: BlocBuilder<PendingTasksStateService, PendingTasksState>(
        builder: (context, state) => PendingTasksView(
          tasks: state is PendingTasksLoaded ? state.tasks : const [],
          total: state is PendingTasksLoaded ? state.total : 0,
          loading: state is PendingTasksLoading,
          errorMessage: state is PendingTasksError ? state.message : null,
          onTaskTap: onTaskTap,
          onComplete: onComplete,
          onImportanceChanged: onImportanceChanged,
          onSeeAll: onSeeAll,
        ),
      ),
    );
  }
}
