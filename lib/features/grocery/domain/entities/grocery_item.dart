enum GroceryStatus {
  pending,
  inCart,
  purchased;

  String get displayName {
    switch (this) {
      case GroceryStatus.pending:
        return 'Pending';
      case GroceryStatus.inCart:
        return 'In Cart';
      case GroceryStatus.purchased:
        return 'Purchased';
    }
  }
}

class GroceryItem {
  final String id;
  final String title;
  final String quantity;
  final String? category;
  final GroceryStatus status;
  final DateTime createdAt;
  final DateTime updatedAt;

  GroceryItem({
    required this.id,
    required this.title,
    required this.quantity,
    this.category,
    this.status = GroceryStatus.pending,
    required this.createdAt,
    required this.updatedAt,
  });

  GroceryItem copyWith({
    String? id,
    String? title,
    String? quantity,
    String? category,
    GroceryStatus? status,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return GroceryItem(
      id: id ?? this.id,
      title: title ?? this.title,
      quantity: quantity ?? this.quantity,
      category: category ?? this.category,
      status: status ?? this.status,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}