import 'package:sqflite/sqflite.dart';
import '../models/task_model.dart';
import '../../domain/entities/task.dart';
import '../../../../core/database/database_constants.dart';

class TaskRepository {
  final Database database;

  TaskRepository(this.database);

  Future<List<Task>> getAllTasks() async {
    final result = await database.query(
      DatabaseConstants.tasksTable,
      orderBy: '${DatabaseConstants.createdAt} DESC',
    );
    return result.map((map) => TaskModel.fromMap(map)).toList();
  }

  Future<Task?> getTaskById(String id) async {
    final result = await database.query(
      DatabaseConstants.tasksTable,
      where: '${DatabaseConstants.id} = ?',
      whereArgs: [id],
    );
    if (result.isEmpty) return null;
    return TaskModel.fromMap(result.first);
  }

  Future<List<Task>> getTasksByCategory(String category) async {
    final result = await database.query(
      DatabaseConstants.tasksTable,
      where: '${DatabaseConstants.category} = ?',
      whereArgs: [category],
      orderBy: '${DatabaseConstants.createdAt} DESC',
    );
    return result.map((map) => TaskModel.fromMap(map)).toList();
  }

  Future<List<Task>> searchTasks(String query) async {
    final result = await database.query(
      DatabaseConstants.tasksTable,
      where: '${DatabaseConstants.title} LIKE ? OR ${DatabaseConstants.description} LIKE ?',
      whereArgs: ['%$query%', '%$query%'],
      orderBy: '${DatabaseConstants.createdAt} DESC',
    );
    return result.map((map) => TaskModel.fromMap(map)).toList();
  }

  Future<int> insertTask(Task task) async {
    final model = TaskModel.fromEntity(task);
    return await database.insert(
      DatabaseConstants.tasksTable,
      model.toMap(),
    );
  }

  Future<int> updateTask(Task task) async {
    final model = TaskModel.fromEntity(task);
    return await database.update(
      DatabaseConstants.tasksTable,
      model.toMap(),
      where: '${DatabaseConstants.id} = ?',
      whereArgs: [task.id],
    );
  }

  Future<int> deleteTask(String id) async {
    return await database.delete(
      DatabaseConstants.tasksTable,
      where: '${DatabaseConstants.id} = ?',
      whereArgs: [id],
    );
  }

  Future<int> toggleTaskCompletion(String id, bool isCompleted) async {
    return await database.update(
      DatabaseConstants.tasksTable,
      {
        DatabaseConstants.isCompleted: isCompleted ? 1 : 0,
        DatabaseConstants.updatedAt: DateTime.now().toIso8601String(),
      },
      where: '${DatabaseConstants.id} = ?',
      whereArgs: [id],
    );
  }
}