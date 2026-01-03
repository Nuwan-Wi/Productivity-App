import 'package:flutter/foundation.dart';
import '../../data/repositories/grocery_repository.dart';
import '../../domain/entities/grocery_item.dart';

class GroceryProvider with ChangeNotifier {
  final GroceryRepository _repository;
  List<GroceryItem> _items = [];
  List<GroceryItem> _filteredItems = [];
  bool _isLoading = false;
  String? _errorMessage;
  String _searchQuery = '';
  String? _selectedCategory;
  GroceryStatus? _selectedStatus;

  GroceryProvider(this._repository);

  List<GroceryItem> get items => _filteredItems;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  
  int get totalItems => _items.length;
  int get pendingItems => _items.where((i) => i.status == GroceryStatus.pending).length;
  int get inCartItems => _items.where((i) => i.status == GroceryStatus.inCart).length;
  int get purchasedItems => _items.where((i) => i.status == GroceryStatus.purchased).length;

  Null get selectedStatus => null;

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
      _errorMessage = 'Failed to load grocery items: $e';
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> addItem(GroceryItem item) async {
    try {
      await _repository.insertItem(item);
      await loadItems();
    } catch (e) {
      _errorMessage = 'Failed to add item: $e';
      notifyListeners();
    }
  }

  Future<void> updateItem(GroceryItem item) async {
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

  Future<void> updateStatus(String id, GroceryStatus status) async {
    try {
      await _repository.updateStatus(id, status);
      await loadItems();
    } catch (e) {
      _errorMessage = 'Failed to update status: $e';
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

  void setStatus(GroceryStatus? status) {
    _selectedStatus = status;
    _applyFilters();
  }

  void clearFilters() {
    _searchQuery = '';
    _selectedCategory = null;
    _selectedStatus = null;
    _applyFilters();
  }

  void _applyFilters() {
    _filteredItems = _items.where((item) {
      bool matchesSearch = _searchQuery.isEmpty ||
          item.title.toLowerCase().contains(_searchQuery.toLowerCase());
      bool matchesCategory = _selectedCategory == null || item.category == _selectedCategory;
      bool matchesStatus = _selectedStatus == null || item.status == _selectedStatus;
      return matchesSearch && matchesCategory && matchesStatus;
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