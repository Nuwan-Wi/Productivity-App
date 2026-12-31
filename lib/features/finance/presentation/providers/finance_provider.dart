import 'package:flutter/foundation.dart';
import '../../data/repositories/expense_repository.dart';
import '../../domain/entities/expense.dart';
import 'package:uuid/uuid.dart';

class FinanceProvider with ChangeNotifier {
  final ExpenseRepository _repository;
  List<Expense> _expenses = [];
  List<Expense> _filteredExpenses = [];
  bool _isLoading = false;
  String? _errorMessage;
  DateTime _selectedMonth = DateTime.now();

  FinanceProvider(this._repository);

  List<Expense> get expenses => _filteredExpenses;
  List<Expense> get allExpenses => List.unmodifiable(_expenses);
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  DateTime get selectedMonth => _selectedMonth;

  double get monthlyTotal => _expenses
      .where((e) => 
          e.status == PaymentStatus.paid &&
          e.date.year == _selectedMonth.year &&
          e.date.month == _selectedMonth.month)
      .fold(0.0, (sum, e) => sum + e.amount);

  double get totalToPay => _expenses
      .where((e) => e.status != PaymentStatus.paid)
      .fold(0.0, (sum, e) => sum + e.amount);

  List<Expense> get pendingPayments => _expenses
      .where((e) => e.status != PaymentStatus.paid)
      .toList()
    ..sort((a, b) => (a.dueDate ?? DateTime.now())
        .compareTo(b.dueDate ?? DateTime.now()));

  Map<ExpenseCategory, double> get categoryBreakdown {
    final Map<ExpenseCategory, double> breakdown = {};
    for (var expense in _expenses.where((e) =>
        e.status == PaymentStatus.paid &&
        e.date.year == _selectedMonth.year &&
        e.date.month == _selectedMonth.month)) {
      breakdown[expense.category] =
          (breakdown[expense.category] ?? 0) + expense.amount;
    }
    return breakdown;
  }

  Future<void> loadExpenses() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _expenses = await _repository.getAllExpenses();
      _filteredExpenses = _expenses;
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _errorMessage = 'Failed to load expenses: $e';
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> addExpense(Expense expense) async {
    try {
      await _repository.insertExpense(expense);
      await loadExpenses();
    } catch (e) {
      _errorMessage = 'Failed to add expense: $e';
      notifyListeners();
    }
  }

  Future<void> updateExpense(Expense expense) async {
    try {
      await _repository.updateExpense(expense);
      await loadExpenses();
    } catch (e) {
      _errorMessage = 'Failed to update expense: $e';
      notifyListeners();
    }
  }

  Future<void> deleteExpense(String id) async {
    try {
      await _repository.deleteExpense(id);
      await loadExpenses();
    } catch (e) {
      _errorMessage = 'Failed to delete expense: $e';
      notifyListeners();
    }
  }

  Future<void> markAsPaid(String id) async {
    try {
      final expense = _expenses.firstWhere((e) => e.id == id);
      await _repository.updateExpense(
        expense.copyWith(
          status: PaymentStatus.paid,
          date: DateTime.now(),
          updatedAt: DateTime.now(),
        ),
      );
      await loadExpenses();
    } catch (e) {
      _errorMessage = 'Failed to mark as paid: $e';
      notifyListeners();
    }
  }

  void setSelectedMonth(DateTime month) {
    _selectedMonth = DateTime(month.year, month.month);
    notifyListeners();
  }

  void filterByCategory(ExpenseCategory? category) {
    if (category == null) {
      _filteredExpenses = _expenses;
    } else {
      _filteredExpenses = _expenses.where((e) => e.category == category).toList();
    }
    notifyListeners();
  }
}