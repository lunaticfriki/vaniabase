import 'package:core/modules/tasks/domain/value_objects/task_importance.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:frontend/modules/tasks/application/task/task_read_model.dart';
import 'package:frontend/modules/tasks/application/task/task_read_service.dart';
import 'package:frontend/modules/tasks/application/task/task_write_service.dart';
import 'package:frontend/modules/tasks/application/task/validate_task_name_util.dart';

sealed class EditTaskState {
  const EditTaskState();
}

class EditTaskLoading extends EditTaskState {
  const EditTaskLoading();
}

class EditTaskLoadFailure extends EditTaskState {
  const EditTaskLoadFailure(this.message);

  final String message;
}

class EditTaskReady extends EditTaskState {
  const EditTaskReady(
    this.task, {
    this.isSubmitting = false,
    this.submitError,
    this.justSaved = false,
  });

  final TaskReadModel task;
  final bool isSubmitting;
  final String? submitError;
  final bool justSaved;
}

class EditTaskDeleted extends EditTaskState {
  const EditTaskDeleted();
}

class EditTaskStateService extends Cubit<EditTaskState> {
  EditTaskStateService(this._readService, this._writeService, this._taskId)
    : super(const EditTaskLoading()) {
    _load();
  }

  final TaskReadService _readService;
  final TaskWriteService _writeService;
  final String _taskId;

  Future<void> _load() async {
    try {
      final task = await _readService.getById(id: _taskId);
      emit(EditTaskReady(task));
    } catch (error) {
      emit(EditTaskLoadFailure(error.toString()));
    }
  }

  Future<void> save({required String name}) async {
    final current = state;
    if (current is! EditTaskReady || current.isSubmitting) return;
    final String validName;
    try {
      validName = validateTaskNameUtil(name);
    } catch (error) {
      emit(EditTaskReady(current.task, submitError: error.toString()));
      return;
    }
    await _write(
      (task) => task.copyWith(name: validName, updatedAt: DateTime.now()),
      (_) => _writeService.update(id: _taskId, name: validName),
      announce: true,
    );
  }

  Future<void> toggleCompleted() => _write(
    (task) => task.copyWith(completed: !task.completed),
    (task) => _writeService.update(id: _taskId, completed: !task.completed),
  );

  Future<void> changeImportance(TaskImportance importance) => _write(
    (task) => task.copyWith(importance: importance),
    (_) => _writeService.update(id: _taskId, importance: importance),
  );

  Future<void> delete() async {
    final current = state;
    if (current is! EditTaskReady || current.isSubmitting) return;
    emit(EditTaskReady(current.task, isSubmitting: true));
    try {
      await _writeService.delete(id: _taskId);
      emit(const EditTaskDeleted());
    } catch (error) {
      emit(EditTaskReady(current.task, submitError: error.toString()));
    }
  }

  Future<void> _write(
    TaskReadModel Function(TaskReadModel task) next,
    Future<void> Function(TaskReadModel task) write, {
    bool announce = false,
  }) async {
    final current = state;
    if (current is! EditTaskReady || current.isSubmitting) return;
    emit(EditTaskReady(current.task, isSubmitting: true));
    try {
      await write(current.task);
      emit(EditTaskReady(next(current.task), justSaved: announce));
    } catch (error) {
      emit(EditTaskReady(current.task, submitError: error.toString()));
    }
  }
}
