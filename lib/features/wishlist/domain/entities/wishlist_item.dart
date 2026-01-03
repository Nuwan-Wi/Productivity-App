class WishlistItem {
  final String id;
  final String title;
  final double? price;
  final String? link;
  final String? notes;
  final String? category;
  final bool isPurchased;
  final DateTime createdAt;
  final DateTime updatedAt;

  WishlistItem({
    required this.id,
    required this.title,
    this.price,
    this.link,
    this.notes,
    this.category,
    this.isPurchased = false,
    required this.createdAt,
    required this.updatedAt,
  });

  WishlistItem copyWith({
    String? id,
    String? title,
    double? price,
    String? link,
    String? notes,
    String? category,
    bool? isPurchased,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return WishlistItem(
      id: id ?? this.id,
      title: title ?? this.title,
      price: price ?? this.price,
      link: link ?? this.link,
      notes: notes ?? this.notes,
      category: category ?? this.category,
      isPurchased: isPurchased ?? this.isPurchased,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}