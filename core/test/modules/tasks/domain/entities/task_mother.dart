import 'package:core/modules/tasks/domain/entities/task.dart';
import 'package:core/modules/tasks/domain/value_objects/task_importance.dart';
import 'package:core/modules/tasks/domain/value_objects/task_name.dart';

import '../../../identity/domain/entities/user_mother.dart';

class TaskMother {
  static Task random() => buyMilk();

  static Task empty() => Task.empty();

  static Task buyMilk({TaskImportance importance = TaskImportance.low}) =>
      Task.create(
        ownerId: UserMother.random().id,
        name: TaskName.create('Buy milk'),
        importance: importance,
      );
}
