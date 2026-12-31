import '../../domain/entities/expense.dart';
import '../../../../core/database/database_constants.dart';

class ExpenseModel extends Expense {
  ExpenseModel({
    required super.id,
    required super.title,
    required super.amount,
    required super.category,
    super.status,
    required super.date,
    super.dueDate,
    super.notes,
    super.isRecurring,
    required super.createdAt,
    required super.updatedAt,
  });

  factory ExpenseModel.fromEntity(Expense expense) {
    return ExpenseModel(
      id: expense.id,
      title: expense.title,
      amount: expense.amount,
      category: expense.category,
      status: expense.status,
      date: expense.date,
      dueDate: expense.dueDate,
      notes: expense.notes,
      isRecurring: expense.isRecurring,
      createdAt: expense.createdAt,
      updatedAt: expense.updatedAt,
    );
  }

  factory ExpenseModel.fromMap(Map<String, dynamic> map) {
    return ExpenseModel(
      id: map['id'] as String,
      title: map['title'] as String,
      amount: map['amount'] as double,
      category: ExpenseCategory.values.firstWhere(
        (e) => e.name == map['category'],
      ),
      status: PaymentStatus.values.firstWhere(
        (e) => e.name == map['status'],
      ),
      date: DateTime.parse(map['date'] as String),
      dueDate: map['due_date'] != null
          ? DateTime.parse(map['due_date'] as String)
          : null,
      notes: map['notes'] as String?,
      isRecurring: (map['is_recurring'] as int) == 1,
      createdAt: DateTime.parse(map['created_at'] as String),
      updatedAt: DateTime.parse(map['updated_at'] as String),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'amount': amount,
      'category': category.name,
      'status': status.name,
      'date': date.toIso8601String(),
      'due_date': dueDate?.toIso8601String(),
      'notes': notes,
      'is_recurring': isRecurring ? 1 : 0,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
    };
  }
}