class DatabaseConstants {
  // Table Names
  static const String tasksTable = 'tasks';
  static const String wishlistTable = 'wishlist';
  static const String groceryTable = 'grocery';

  // Common Fields
  static const String id = 'id';
  static const String title = 'title';
  static const String category = 'category';
  static const String createdAt = 'created_at';
  static const String updatedAt = 'updated_at';

  // Task Fields
  static const String description = 'description';
  static const String priority = 'priority';
  static const String dueDate = 'due_date';
  static const String isCompleted = 'is_completed';

  // Wishlist Fields
  static const String price = 'price';
  static const String link = 'link';
  static const String notes = 'notes';
  static const String isPurchased = 'is_purchased';

  // Grocery Fields
  static const String quantity = 'quantity';
  static const String status = 'status';
}