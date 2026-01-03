import '../../domain/entities/task.dart';
import '../../../../core/database/database_constants.dart';

class TaskModel extends Task {
  TaskModel({
    required super.id,
    required super.title,
    super.description,
    super.category,
    required super.priority,
    super.dueDate,
    super.isCompleted,
    required super.createdAt,
    required super.updatedAt,
  });

  factory TaskModel.fromEntity(Task task) {
    return TaskModel(
      id: task.id,
      title: task.title,
      description: task.description,
      category: task.category,
      priority: task.priority,
      dueDate: task.dueDate,
      isCompleted: task.isCompleted,
      createdAt: task.createdAt,
      updatedAt: task.updatedAt,
    );
  }

  factory TaskModel.fromMap(Map<String, dynamic> map) {
    return TaskModel(
      id: map[DatabaseConstants.id] as String,
      title: map[DatabaseConstants.title] as String,
      description: map[DatabaseConstants.description] as String?,
      category: map[DatabaseConstants.category] as String?,
      priority: TaskPriority.values.firstWhere(
        (e) => e.name == map[DatabaseConstants.priority],
      ),
      dueDate: map[DatabaseConstants.dueDate] != null
          ? DateTime.parse(map[DatabaseConstants.dueDate] as String)
          : null,
      isCompleted: (map[DatabaseConstants.isCompleted] as int) == 1,
      createdAt: DateTime.parse(map[DatabaseConstants.createdAt] as String),
      updatedAt: DateTime.parse(map[DatabaseConstants.updatedAt] as String),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      DatabaseConstants.id: id,
      DatabaseConstants.title: title,
      DatabaseConstants.description: description,
      DatabaseConstants.category: category,
      DatabaseConstants.priority: priority.name,
      DatabaseConstants.dueDate: dueDate?.toIso8601String(),
      DatabaseConstants.isCompleted: isCompleted ? 1 : 0,
      DatabaseConstants.createdAt: createdAt.toIso8601String(),
      DatabaseConstants.updatedAt: updatedAt.toIso8601String(),
    };
  }
}