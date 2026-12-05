import 'dart:async';

import 'package:core/modules/tasks/domain/value_objects/task_importance.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:frontend/modules/tasks/application/task/sort_tasks_util.dart';
import 'package:frontend/modules/tasks/application/task/task_read_model.dart';
import 'package:frontend/modules/tasks/application/task/task_read_service.dart';
import 'package:frontend/modules/tasks/application/task/task_write_service.dart';

sealed class TaskListState {
  const TaskListState();
}

class TaskListLoading extends TaskListState {
  const TaskListLoading();
}

class TaskListLoaded extends TaskListState {
  const TaskListLoaded({required this.pending, required this.completed});

  final List<TaskReadModel> pending;
  final List<TaskReadModel> completed;
}

class TaskListError extends TaskListState {
  const TaskListError(this.message);

  final String message;
}

class TaskListStateService extends Cubit<TaskListState> {
  TaskListStateService(this._readService, this._writeService)
    : super(const TaskListLoading()) {
    _subscription = _readService.watchAll().listen((tasks) {
      final sorted = sortTasksUtil(tasks);
      emit(
        TaskListLoaded(pending: sorted.pending, completed: sorted.completed),
      );
    }, onError: (Object error) => emit(TaskListError(error.toString())));
  }

  final TaskReadService _readService;
  final TaskWriteService _writeService;
  late final StreamSubscription<List<TaskReadModel>> _subscription;

  Future<void> toggleCompleted(TaskReadModel task) =>
      _writeService.update(id: task.id, completed: !task.completed);

  Future<void> changeImportance(
    TaskReadModel task,
    TaskImportance importance,
  ) => _writeService.update(id: task.id, importance: importance);

  Future<void> delete(TaskReadModel task) => _writeService.delete(id: task.id);

  @override
  Future<void> close() {
    _subscription.cancel();
    return super.close();
  }
}
