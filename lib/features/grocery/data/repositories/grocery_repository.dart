import 'package:sqflite/sqflite.dart';
import '../models/grocery_model.dart';
import '../../domain/entities/grocery_item.dart';
import '../../../../core/database/database_constants.dart';

class GroceryRepository {
  final Database database;

  GroceryRepository(this.database);

  Future<List<GroceryItem>> getAllItems() async {
    final result = await database.query(
      DatabaseConstants.groceryTable,
      orderBy: '${DatabaseConstants.createdAt} DESC',
    );
    return result.map((map) => GroceryModel.fromMap(map)).toList();
  }

  Future<GroceryItem?> getItemById(String id) async {
    final result = await database.query(
      DatabaseConstants.groceryTable,
      where: '${DatabaseConstants.id} = ?',
      whereArgs: [id],
    );
    if (result.isEmpty) return null;
    return GroceryModel.fromMap(result.first);
  }

  Future<int> insertItem(GroceryItem item) async {
    final model = GroceryModel.fromEntity(item);
    return await database.insert(
      DatabaseConstants.groceryTable,
      model.toMap(),
    );
  }

  Future<int> updateItem(GroceryItem item) async {
    final model = GroceryModel.fromEntity(item);
    return await database.update(
      DatabaseConstants.groceryTable,
      model.toMap(),
      where: '${DatabaseConstants.id} = ?',
      whereArgs: [item.id],
    );
  }

  Future<int> deleteItem(String id) async {
    return await database.delete(
      DatabaseConstants.groceryTable,
      where: '${DatabaseConstants.id} = ?',
      whereArgs: [id],
    );
  }

  Future<int> updateStatus(String id, GroceryStatus status) async {
    return await database.update(
      DatabaseConstants.groceryTable,
      {
        DatabaseConstants.status: status.name,
        DatabaseConstants.updatedAt: DateTime.now().toIso8601String(),
      },
      where: '${DatabaseConstants.id} = ?',
      whereArgs: [id],
    );
  }
}