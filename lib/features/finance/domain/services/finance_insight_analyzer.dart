import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../../../core/constants/app_colors.dart';
import '../entities/expense.dart';

class FinanceInsight {
  final String id;
  final String message;
  final Color backgroundColor;
  final IconData icon;

  const FinanceInsight({
    required this.id,
    required this.message,
    required this.backgroundColor,
    required this.icon,
  });
}

/// Analyzes the user's current and historical expenses to produce prioritized,
/// color-coded, icon-matched financial insights for the Home dashboard.
class FinanceInsightAnalyzer {
  static final NumberFormat _currency = NumberFormat('#,##0');

  static List<FinanceInsight> analyze(List<Expense> allExpenses) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final prevMonthDate = DateTime(now.year, now.month - 1, 1);

    final paidThisMonth = allExpenses
        .where((e) =>
            e.status == PaymentStatus.paid &&
            e.date.year == now.year &&
            e.date.month == now.month)
        .toList();

    final paidLastMonth = allExpenses
        .where((e) =>
            e.status == PaymentStatus.paid &&
            e.date.year == prevMonthDate.year &&
            e.date.month == prevMonthDate.month)
        .toList();

    final unpaid =
        allExpenses.where((e) => e.status != PaymentStatus.paid).toList();

    final thisMonthTotal =
        paidThisMonth.fold<double>(0.0, (sum, e) => sum + e.amount);
    final lastMonthTotal =
        paidLastMonth.fold<double>(0.0, (sum, e) => sum + e.amount);
    final totalToPay = unpaid.fold<double>(0.0, (sum, e) => sum + e.amount);

    final insights = <FinanceInsight>[];

    // 1. Overdue bills alert (Red)
    final overdueBills = unpaid.where((e) {
      if (e.status == PaymentStatus.overdue) return true;
      if (e.dueDate == null) return false;
      final due = DateTime(e.dueDate!.year, e.dueDate!.month, e.dueDate!.day);
      return due.isBefore(today);
    }).toList();

    if (overdueBills.isNotEmpty) {
      final overdueTotal =
          overdueBills.fold<double>(0.0, (sum, e) => sum + e.amount);
      final count = overdueBills.length;
      insights.add(
        FinanceInsight(
          id: 'overdue',
          message:
              'You have $count overdue ${count == 1 ? 'bill' : 'bills'} totaling LKR ${_currency.format(overdueTotal)}. Settle soon to avoid late fees!',
          backgroundColor: const Color(0xFFDC2626),
          icon: Icons.warning_amber_rounded,
        ),
      );
    }

    // 2. Bills due within 5 days (Amber / Orange)
    final dueSoonBills = unpaid.where((e) {
      if (e.dueDate == null) return false;
      final due = DateTime(e.dueDate!.year, e.dueDate!.month, e.dueDate!.day);
      final diff = due.difference(today).inDays;
      return diff >= 0 && diff <= 5;
    }).toList();

    if (dueSoonBills.isNotEmpty) {
      final soonTotal =
          dueSoonBills.fold<double>(0.0, (sum, e) => sum + e.amount);
      final count = dueSoonBills.length;
      insights.add(
        FinanceInsight(
          id: 'due_soon',
          message:
              '$count ${count == 1 ? 'bill' : 'bills'} worth LKR ${_currency.format(soonTotal)} due within 5 days. Plan ahead to stay stress-free.',
          backgroundColor: AppColors.orange600,
          icon: Icons.notifications_active_rounded,
        ),
      );
    }

    // 3. Month-over-month comparison (Savings vs Spike vs Steady)
    if (lastMonthTotal > 0 && thisMonthTotal > 0) {
      final diffPct =
          (((thisMonthTotal - lastMonthTotal) / lastMonthTotal) * 100).round();

      if (diffPct <= -5) {
        // Saving more than last month (Emerald Green)
        insights.add(
          FinanceInsight(
            id: 'saving_streak',
            message:
                "You're on track to save ${diffPct.abs()}% more than last month. Keep it up!",
            backgroundColor: AppColors.green700,
            icon: Icons.savings_rounded,
          ),
        );
      } else if (diffPct >= 20) {
        // Spending spike (Crimson Rose)
        insights.add(
          FinanceInsight(
            id: 'spending_spike',
            message:
                'Spending is up $diffPct% compared to last month. Review non-essential purchases to stay on budget.',
            backgroundColor: const Color(0xFFE11D48),
            icon: Icons.trending_up_rounded,
          ),
        );
      } else {
        // Steady spending (Indigo)
        insights.add(
          FinanceInsight(
            id: 'steady_pace',
            message:
                'Steady habits! Your spending is right in line with last month (LKR ${_currency.format(lastMonthTotal)}).',
            backgroundColor: AppColors.indigo,
            icon: Icons.auto_graph_rounded,
          ),
        );
      }
    }

    // 4. Top spending category concentration (Pink / Magenta)
    if (paidThisMonth.length >= 2 && thisMonthTotal > 0) {
      final byCategory = <ExpenseCategory, double>{};
      for (final e in paidThisMonth) {
        byCategory[e.category] = (byCategory[e.category] ?? 0) + e.amount;
      }
      final topEntry = byCategory.entries.reduce(
        (a, b) => a.value >= b.value ? a : b,
      );
      final sharePct = ((topEntry.value / thisMonthTotal) * 100).round();
      if (sharePct >= 45) {
        insights.add(
          FinanceInsight(
            id: 'top_category',
            message:
                '${topEntry.key.displayName} makes up $sharePct% of this month\'s spending (LKR ${_currency.format(topEntry.value)}).',
            backgroundColor: AppColors.pink500,
            icon: Icons.pie_chart_rounded,
          ),
        );
      }
    }

    // 5. High pending bills ratio (Deep Orange)
    if (unpaid.isNotEmpty && totalToPay > thisMonthTotal && totalToPay > 0) {
      insights.add(
        FinanceInsight(
          id: 'high_pending',
          message:
              'LKR ${_currency.format(totalToPay)} in ${unpaid.length} pending ${unpaid.length == 1 ? 'bill' : 'bills'} ahead. Prioritize upcoming payments.',
          backgroundColor: const Color(0xFFEA580C),
          icon: Icons.schedule_rounded,
        ),
      );
    }

    // 6. Recurring expenses insight (Purple / Violet)
    final recurring = allExpenses.where((e) => e.isRecurring).toList();
    if (recurring.isNotEmpty) {
      final recurringSum =
          recurring.fold<double>(0.0, (sum, e) => sum + e.amount);
      insights.add(
        FinanceInsight(
          id: 'recurring',
          message:
              'You have ${recurring.length} recurring ${recurring.length == 1 ? 'expense' : 'expenses'} totaling LKR ${_currency.format(recurringSum)}/mo.',
          backgroundColor: const Color(0xFF7C3AED),
          icon: Icons.repeat_rounded,
        ),
      );
    }

    // 7. All bills settled & positive progress (Teal)
    if (unpaid.isEmpty && thisMonthTotal > 0) {
      insights.add(
        const FinanceInsight(
          id: 'all_settled',
          message:
              'All bills are settled for this month! Great job staying on top of your finances.',
          backgroundColor: Color(0xFF0D9488),
          icon: Icons.verified_rounded,
        ),
      );
    }

    // 8. Empty state / getting started (Royal Blue)
    if (insights.isEmpty) {
      insights.add(
        const FinanceInsight(
          id: 'getting_started',
          message:
              'Log your expenses and bills to unlock smart monthly savings and spending insights.',
          backgroundColor: AppColors.blue600,
          icon: Icons.lightbulb_outline_rounded,
        ),
      );
    }

    return insights;
  }
}
