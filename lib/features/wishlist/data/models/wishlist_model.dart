import '../../../../core/database/database_constants.dart';
import '../../domain/entities/wishlist_item.dart';

class WishlistModel extends WishlistItem {
  WishlistModel({
    required super.id,
    required super.title,
    super.price,
    super.link,
    super.notes,
    super.category,
    super.isPurchased,
    required super.createdAt,
    required super.updatedAt,
  });

  factory WishlistModel.fromEntity(WishlistItem item) {
    return WishlistModel(
      id: item.id,
      title: item.title,
      price: item.price,
      link: item.link,
      notes: item.notes,
      category: item.category,
      isPurchased: item.isPurchased,
      createdAt: item.createdAt,
      updatedAt: item.updatedAt,
    );
  }

  factory WishlistModel.fromMap(Map<String, dynamic> map) {
    return WishlistModel(
      id: map[DatabaseConstants.id] as String,
      title: map[DatabaseConstants.title] as String,
      price: map[DatabaseConstants.price] as double?,
      link: map[DatabaseConstants.link] as String?,
      notes: map[DatabaseConstants.notes] as String?,
      category: map[DatabaseConstants.category] as String?,
      isPurchased: (map[DatabaseConstants.isPurchased] as int) == 1,
      createdAt: DateTime.parse(map[DatabaseConstants.createdAt] as String),
      updatedAt: DateTime.parse(map[DatabaseConstants.updatedAt] as String),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      DatabaseConstants.id: id,
      DatabaseConstants.title: title,
      DatabaseConstants.price: price,
      DatabaseConstants.link: link,
      DatabaseConstants.notes: notes,
      DatabaseConstants.category: category,
      DatabaseConstants.isPurchased: isPurchased ? 1 : 0,
      DatabaseConstants.createdAt: createdAt.toIso8601String(),
      DatabaseConstants.updatedAt: updatedAt.toIso8601String(),
    };
  }
}