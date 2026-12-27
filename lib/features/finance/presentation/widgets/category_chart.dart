import 'package:flutter/material.dart';
import '../../domain/entities/expense.dart';

class CategoryChart extends StatelessWidget {
  final Map<ExpenseCategory, double> data;

  const CategoryChart({Key? key, required this.data}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    if (data.isEmpty) {
      return Card(
        child: Padding(
          padding: const EdgeInsets.all(32.0),
          child: Center(
            child: Text(
              'No expenses to display',
              style: TextStyle(color: Colors.grey[600]),
            ),
          ),
        ),
      );
    }

    final total = data.values.fold(0.0, (sum, value) => sum + value);
    final sorted = data.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: sorted.map((entry) {
            final percentage = (entry.value / total * 100);
            return Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        entry.key.displayName,
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      Text(
                        'Rs${entry.value.toStringAsFixed(0)} (${percentage.toStringAsFixed(0)}%)',
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(4),
                    child: LinearProgressIndicator(
                      value: percentage / 100,
                      minHeight: 8,
                      backgroundColor: Colors.grey[200],
                      valueColor: AlwaysStoppedAnimation<Color>(
                        _getCategoryColor(entry.key),
                      ),
                    ),
                  ),
                ],
              ),
            );
          }).toList(),
        ),
      ),
    );
  }

  Color _getCategoryColor(ExpenseCategory category) {
    switch (category) {
      case ExpenseCategory.food:
        return const Color(0xFFFF9800);
      case ExpenseCategory.transport:
        return const Color(0xFF2196F3);
      case ExpenseCategory.shopping:
        return const Color(0xFFE91E63);
      case ExpenseCategory.bills:
        return const Color(0xFFF44336);
      case ExpenseCategory.entertainment:
        return const Color(0xFF9C27B0);
      case ExpenseCategory.health:
        return const Color(0xFF4CAF50);
      case ExpenseCategory.education:
        return const Color(0xFF00BCD4);
      case ExpenseCategory.other:
        return Colors.grey;
    }
  }
}