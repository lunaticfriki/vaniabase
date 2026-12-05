import 'package:core/modules/tasks/domain/value_objects/task_importance.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:frontend/modules/tasks/application/task/task_write_service.dart';
import 'package:frontend/modules/tasks/application/task/validate_task_name_util.dart';

sealed class AddTaskState {
  const AddTaskState();
}

class AddTaskIdle extends AddTaskState {
  const AddTaskIdle();
}

class AddTaskInProgress extends AddTaskState {
  const AddTaskInProgress();
}

class AddTaskSuccess extends AddTaskState {
  const AddTaskSuccess(this.taskId);

  final String taskId;
}

class AddTaskFailure extends AddTaskState {
  const AddTaskFailure(this.message);

  final String message;
}

class AddTaskStateService extends Cubit<AddTaskState> {
  AddTaskStateService(this._writeService) : super(const AddTaskIdle());

  final TaskWriteService _writeService;

  Future<void> submit({
    required String name,
    TaskImportance importance = TaskImportance.low,
  }) async {
    emit(const AddTaskInProgress());
    try {
      final id = await _writeService.create(
        name: validateTaskNameUtil(name),
        importance: importance,
      );
      emit(AddTaskSuccess(id));
    } catch (error) {
      emit(AddTaskFailure(error.toString()));
    }
  }
}
