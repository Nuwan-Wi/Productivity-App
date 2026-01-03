import 'package:flutter/foundation.dart';
import '../../data/repositories/task_repository.dart';
import '../../domain/entities/task.dart';

class TaskProvider with ChangeNotifier {
  final TaskRepository _repository;
  List<Task> _tasks = [];
  List<Task> _filteredTasks = [];
  bool _isLoading = false;
  String? _errorMessage;
  String _searchQuery = '';
  String? _selectedCategory;
  TaskPriority? _selectedPriority;
  bool _showCompletedOnly = false;

  TaskProvider(this._repository);

  List<Task> get tasks => _filteredTasks;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  String get searchQuery => _searchQuery;
  String? get selectedCategory => _selectedCategory;
  TaskPriority? get selectedPriority => _selectedPriority;
  bool get showCompletedOnly => _showCompletedOnly;

  int get totalTasks => _tasks.length;
  int get completedTasks => _tasks.where((t) => t.isCompleted).length;
  int get pendingTasks => _tasks.where((t) => !t.isCompleted).length;

  Future<void> loadTasks() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _tasks = await _repository.getAllTasks();
      _applyFilters();
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _errorMessage = 'Failed to load tasks: $e';
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> addTask(Task task) async {
    try {
      await _repository.insertTask(task);
      await loadTasks();
    } catch (e) {
      _errorMessage = 'Failed to add task: $e';
      notifyListeners();
    }
  }

  Future<void> updateTask(Task task) async {
    try {
      await _repository.updateTask(task);
      await loadTasks();
    } catch (e) {
      _errorMessage = 'Failed to update task: $e';
      notifyListeners();
    }
  }

  Future<void> deleteTask(String id) async {
    try {
      await _repository.deleteTask(id);
      await loadTasks();
    } catch (e) {
      _errorMessage = 'Failed to delete task: $e';
      notifyListeners();
    }
  }

  Future<void> toggleTaskCompletion(String id) async {
    try {
      final task = _tasks.firstWhere((t) => t.id == id);
      await _repository.toggleTaskCompletion(id, !task.isCompleted);
      await loadTasks();
    } catch (e) {
      _errorMessage = 'Failed to toggle task: $e';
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

  void setPriority(TaskPriority? priority) {
    _selectedPriority = priority;
    _applyFilters();
  }

  void toggleShowCompleted() {
    _showCompletedOnly = !_showCompletedOnly;
    _applyFilters();
  }

  void clearFilters() {
    _searchQuery = '';
    _selectedCategory = null;
    _selectedPriority = null;
    _showCompletedOnly = false;
    _applyFilters();
  }

  void _applyFilters() {
    _filteredTasks = _tasks.where((task) {
      bool matchesSearch = _searchQuery.isEmpty ||
          task.title.toLowerCase().contains(_searchQuery.toLowerCase()) ||
          (task.description?.toLowerCase().contains(_searchQuery.toLowerCase()) ?? false);

      bool matchesCategory = _selectedCategory == null || task.category == _selectedCategory;
      bool matchesPriority = _selectedPriority == null || task.priority == _selectedPriority;
      bool matchesCompletion = !_showCompletedOnly || task.isCompleted;

      return matchesSearch && matchesCategory && matchesPriority && matchesCompletion;
    }).toList();

    notifyListeners();
  }

  List<String> getCategories() {
    final categories = _tasks
        .where((task) => task.category != null && task.category!.isNotEmpty)
        .map((task) => task.category!)
        .toSet()
        .toList();
    categories.sort();
    return categories;
  }
}