import '../../domain/entities/grocery_item.dart';
import '../../../../core/database/database_constants.dart';

class GroceryModel extends GroceryItem {
  GroceryModel({
    required super.id,
    required super.title,
    required super.quantity,
    super.category,
    super.status,
    required super.createdAt,
    required super.updatedAt,
  });

  factory GroceryModel.fromEntity(GroceryItem item) {
    return GroceryModel(
      id: item.id,
      title: item.title,
      quantity: item.quantity,
      category: item.category,
      status: item.status,
      createdAt: item.createdAt,
      updatedAt: item.updatedAt,
    );
  }

  factory GroceryModel.fromMap(Map<String, dynamic> map) {
    return GroceryModel(
      id: map[DatabaseConstants.id] as String,
      title: map[DatabaseConstants.title] as String,
      quantity: map[DatabaseConstants.quantity] as String,
      category: map[DatabaseConstants.category] as String?,
      status: GroceryStatus.values.firstWhere(
        (e) => e.name == map[DatabaseConstants.status],
      ),
      createdAt: DateTime.parse(map[DatabaseConstants.createdAt] as String),
      updatedAt: DateTime.parse(map[DatabaseConstants.updatedAt] as String),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      DatabaseConstants.id: id,
      DatabaseConstants.title: title,
      DatabaseConstants.quantity: quantity,
      DatabaseConstants.category: category,
      DatabaseConstants.status: status.name,
      DatabaseConstants.createdAt: createdAt.toIso8601String(),
      DatabaseConstants.updatedAt: updatedAt.toIso8601String(),
    };
  }
}