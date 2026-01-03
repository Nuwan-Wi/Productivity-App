import 'package:sqflite/sqflite.dart';
import '../models/wishlist_model.dart';
import '../../domain/entities/wishlist_item.dart';
import '../../../../core/database/database_constants.dart';

class WishlistRepository {
  final Database database;

  WishlistRepository(this.database);

  Future<List<WishlistItem>> getAllItems() async {
    final result = await database.query(
      DatabaseConstants.wishlistTable,
      orderBy: '${DatabaseConstants.createdAt} DESC',
    );
    return result.map((map) => WishlistModel.fromMap(map)).toList();
  }

  Future<WishlistItem?> getItemById(String id) async {
    final result = await database.query(
      DatabaseConstants.wishlistTable,
      where: '${DatabaseConstants.id} = ?',
      whereArgs: [id],
    );
    if (result.isEmpty) return null;
    return WishlistModel.fromMap(result.first);
  }

  Future<int> insertItem(WishlistItem item) async {
    final model = WishlistModel.fromEntity(item);
    return await database.insert(
      DatabaseConstants.wishlistTable,
      model.toMap(),
    );
  }

  Future<int> updateItem(WishlistItem item) async {
    final model = WishlistModel.fromEntity(item);
    return await database.update(
      DatabaseConstants.wishlistTable,
      model.toMap(),
      where: '${DatabaseConstants.id} = ?',
      whereArgs: [item.id],
    );
  }

  Future<int> deleteItem(String id) async {
    return await database.delete(
      DatabaseConstants.wishlistTable,
      where: '${DatabaseConstants.id} = ?',
      whereArgs: [id],
    );
  }

  Future<int> togglePurchased(String id, bool isPurchased) async {
    return await database.update(
      DatabaseConstants.wishlistTable,
      {
        DatabaseConstants.isPurchased: isPurchased ? 1 : 0,
        DatabaseConstants.updatedAt: DateTime.now().toIso8601String(),
      },
      where: '${DatabaseConstants.id} = ?',
      whereArgs: [id],
    );
  }
}