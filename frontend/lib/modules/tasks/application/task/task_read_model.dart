import 'package:core/modules/tasks/domain/value_objects/task_importance.dart';

class TaskReadModel {
  const TaskReadModel({
    required this.id,
    required this.ownerId,
    required this.name,
    required this.completed,
    required this.createdAt,
    required this.updatedAt,
    this.importance = TaskImportance.low,
  });

  final String id;
  final String ownerId;
  final String name;
  final bool completed;
  final TaskImportance importance;
  final DateTime createdAt;
  final DateTime updatedAt;

  TaskReadModel copyWith({
    String? name,
    bool? completed,
    TaskImportance? importance,
    DateTime? updatedAt,
  }) {
    return TaskReadModel(
      id: id,
      ownerId: ownerId,
      name: name ?? this.name,
      completed: completed ?? this.completed,
      importance: importance ?? this.importance,
      createdAt: createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}
