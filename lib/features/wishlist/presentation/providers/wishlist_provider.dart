import 'package:flutter/foundation.dart';
import '../../data/repositories/wishlist_repository.dart';
import '../../domain/entities/wishlist_item.dart';

class WishlistProvider with ChangeNotifier {
  final WishlistRepository _repository;
  List<WishlistItem> _items = [];
  List<WishlistItem> _filteredItems = [];
  bool _isLoading = false;
  String? _errorMessage;
  String _searchQuery = '';
  String? _selectedCategory;
  bool _showPurchasedOnly = false;

  WishlistProvider(this._repository);

  List<WishlistItem> get items => _filteredItems;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  
  int get totalItems => _items.length;
  int get purchasedItems => _items.where((i) => i.isPurchased).length;
  int get pendingItems => _items.where((i) => !i.isPurchased).length;
  double get totalPrice => _items
      .where((i) => !i.isPurchased && i.price != null)
      .fold(0.0, (sum, item) => sum + item.price!);

  Future<void> loadItems() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _items = await _repository.getAllItems();
      _applyFilters();
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _errorMessage = 'Failed to load wishlist: $e';
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> addItem(WishlistItem item) async {
    try {
      await _repository.insertItem(item);
      await loadItems();
    } catch (e) {
      _errorMessage = 'Failed to add item: $e';
      notifyListeners();
    }
  }

  Future<void> updateItem(WishlistItem item) async {
    try {
      await _repository.updateItem(item);
      await loadItems();
    } catch (e) {
      _errorMessage = 'Failed to update item: $e';
      notifyListeners();
    }
  }

  Future<void> deleteItem(String id) async {
    try {
      await _repository.deleteItem(id);
      await loadItems();
    } catch (e) {
      _errorMessage = 'Failed to delete item: $e';
      notifyListeners();
    }
  }

  Future<void> togglePurchased(String id) async {
    try {
      final item = _items.firstWhere((i) => i.id == id);
      await _repository.togglePurchased(id, !item.isPurchased);
      await loadItems();
    } catch (e) {
      _errorMessage = 'Failed to toggle item: $e';
      notifyListeners();
    }
  }

  void setSearchQuery(String query) {
    _searchQuery = query;
    _applyFilters();
  }

  void setCategory(String? category) {
    _selectedCategory = category;
    _applyFilters();
  }

  void toggleShowPurchased() {
    _showPurchasedOnly = !_showPurchasedOnly;
    _applyFilters();
  }

  void clearFilters() {
    _searchQuery = '';
    _selectedCategory = null;
    _showPurchasedOnly = false;
    _applyFilters();
  }

  void _applyFilters() {
    _filteredItems = _items.where((item) {
      bool matchesSearch = _searchQuery.isEmpty ||
          item.title.toLowerCase().contains(_searchQuery.toLowerCase());
      bool matchesCategory = _selectedCategory == null || item.category == _selectedCategory;
      bool matchesPurchased = !_showPurchasedOnly || item.isPurchased;
      return matchesSearch && matchesCategory && matchesPurchased;
    }).toList();
    notifyListeners();
  }

  List<String> getCategories() {
    final categories = _items
        .where((item) => item.category != null && item.category!.isNotEmpty)
        .map((item) => item.category!)
        .toSet()
        .toList();
    categories.sort();
    return categories;
  }
}
