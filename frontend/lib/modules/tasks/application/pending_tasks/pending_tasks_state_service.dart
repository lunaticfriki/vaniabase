import 'dart:async';

import 'package:core/modules/tasks/domain/value_objects/task_importance.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:frontend/modules/tasks/application/task/sort_tasks_util.dart';
import 'package:frontend/modules/tasks/application/task/task_read_model.dart';
import 'package:frontend/modules/tasks/application/task/task_read_service.dart';
import 'package:frontend/modules/tasks/application/task/task_write_service.dart';

const pendingTasksCount = 8;

sealed class PendingTasksState {
  const PendingTasksState();
}

class PendingTasksLoading extends PendingTasksState {
  const PendingTasksLoading();
}

class PendingTasksLoaded extends PendingTasksState {
  const PendingTasksLoaded(this.tasks, {required this.total});

  final List<TaskReadModel> tasks;
  final int total;
}

class PendingTasksError extends PendingTasksState {
  const PendingTasksError(this.message);

  final String message;
}

class PendingTasksStateService extends Cubit<PendingTasksState> {
  PendingTasksStateService(this._readService, this._writeService)
    : super(const PendingTasksLoading()) {
    _subscription = _readService.watchAll().listen((tasks) {
      final pending = sortTasksUtil(tasks).pending;
      emit(
        PendingTasksLoaded(
          pending.take(pendingTasksCount).toList(),
          total: pending.length,
        ),
      );
    }, onError: (Object error) => emit(PendingTasksError(error.toString())));
  }

  final TaskReadService _readService;
  final TaskWriteService _writeService;
  late final StreamSubscription<List<TaskReadModel>> _subscription;

  Future<void> complete(TaskReadModel task) =>
      _writeService.update(id: task.id, completed: true);

  Future<void> changeImportance(
    TaskReadModel task,
    TaskImportance importance,
  ) => _writeService.update(id: task.id, importance: importance);

  @override
  Future<void> close() {
    _subscription.cancel();
    return super.close();
  }
}
