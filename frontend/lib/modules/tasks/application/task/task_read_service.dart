import 'package:frontend/modules/tasks/application/task/task_read_model.dart';

abstract class TaskReadService {
  Stream<List<TaskReadModel>> watchAll();

  Future<TaskReadModel> getById({required String id});
}
