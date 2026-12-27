import 'package:sqflite/sqflite.dart';
import '../models/expense_model.dart';
import '../../domain/entities/expense.dart';

class ExpenseRepository {
  final Database database;

  ExpenseRepository(this.database);

  Future<List<Expense>> getAllExpenses() async {
    final result = await database.query(
      'expenses',
      orderBy: 'date DESC',
    );
    return result.map((map) => ExpenseModel.fromMap(map)).toList();
  }

  Future<List<Expense>> getExpensesByMonth(DateTime month) async {
    final startOfMonth = DateTime(month.year, month.month, 1);
    final endOfMonth = DateTime(month.year, month.month + 1, 0, 23, 59, 59);

    final result = await database.query(
      'expenses',
      where: 'date >= ? AND date <= ?',
      whereArgs: [
        startOfMonth.toIso8601String(),
        endOfMonth.toIso8601String(),
      ],
      orderBy: 'date DESC',
    );
    return result.map((map) => ExpenseModel.fromMap(map)).toList();
  }

  Future<List<Expense>> getPendingPayments() async {
    final result = await database.query(
      'expenses',
      where: 'status != ?',
      whereArgs: [PaymentStatus.paid.name],
      orderBy: 'due_date ASC',
    );
    return result.map((map) => ExpenseModel.fromMap(map)).toList();
  }

  Future<int> insertExpense(Expense expense) async {
    final model = ExpenseModel.fromEntity(expense);
    return await database.insert('expenses', model.toMap());
  }

  Future<int> updateExpense(Expense expense) async {
    final model = ExpenseModel.fromEntity(expense);
    return await database.update(
      'expenses',
      model.toMap(),
      where: 'id = ?',
      whereArgs: [expense.id],
    );
  }

  Future<int> deleteExpense(String id) async {
    return await database.delete(
      'expenses',
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<double> getTotalExpensesForMonth(DateTime month) async {
    final expenses = await getExpensesByMonth(month);
    return expenses
        .where((e) => e.status == PaymentStatus.paid)
        .fold<double>(0.0, (sum, expense) => sum + (expense.amount as double));
  }

  Future<double> getTotalToPay() async {
    final pending = await getPendingPayments();
    return pending.fold<double>(0.0, (sum, expense) => sum + (expense.amount as double));
  }
}