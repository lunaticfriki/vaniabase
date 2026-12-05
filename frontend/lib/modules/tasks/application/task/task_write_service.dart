import 'package:core/modules/tasks/domain/value_objects/task_importance.dart';

abstract class TaskWriteService {
  Future<String> create({
    required String name,
    TaskImportance importance = TaskImportance.low,
  });

  Future<void> update({
    required String id,
    String? name,
    bool? completed,
    TaskImportance? importance,
  });

  Future<void> delete({required String id});
}
