import 'package:core/modules/tasks/domain/value_objects/task_name.dart';

String validateTaskNameUtil(String name) => TaskName.create(name).value;
