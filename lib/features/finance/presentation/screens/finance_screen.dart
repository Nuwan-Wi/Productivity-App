import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter_slidable/flutter_slidable.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/routes/app_routes.dart';
import '../../../../shared/widgets/app_animations.dart';
import '../../../../shared/widgets/app_screen_background.dart';
import '../../../home/presentation/widgets/fixed_dashboard_header.dart';
import '../../domain/entities/expense.dart';
import '../providers/finance_provider.dart';

class FinanceScreen extends StatefulWidget {
  const FinanceScreen({super.key});

  @override
  State<FinanceScreen> createState() => _FinanceScreenState();
}

class _FinanceScreenState extends State<FinanceScreen> {
  int _activeTab = 0; // 0 = Expenses, 1 = To Pay
  bool _showAllTransactions = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      context.read<FinanceProvider>().loadExpenses();
    });
  }

  Future<void> _showMonthPicker() async {
    final provider = context.read<FinanceProvider>();
    final selected = await showDatePicker(
      context: context,
      initialDate: provider.selectedMonth,
      firstDate: DateTime(2020),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );
    if (selected != null) {
      provider.setSelectedMonth(selected);
    }
  }

  void _navigateToForm(Expense? expense) {
    Navigator.pushNamed(
      context,
      AppRoutes.expenseForm,
      arguments: expense != null ? {'expense': expense} : null,
    );
  }

  void _confirmDelete(String id) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Expense'),
        content: const Text('Are you sure you want to delete this expense?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              context.read<FinanceProvider>().deleteExpense(id);
              Navigator.pop(context);
            },
            style: TextButton.styleFrom(foregroundColor: AppColors.red500),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: Colors.transparent,
      floatingActionButton: AppFloatingAddButton(
        onPressed: () => _navigateToForm(null),
      ),
      body: AppScreenBackground(
        child: SafeArea(
          bottom: false,
          child: Column(
            children: [
              // Fixed Header
              FixedDashboardHeader(
                subtitle: 'Your Command Center,',
                title: _activeTab == 0 ? 'Finance' : 'Finance Manager',
              ),

              // Sliding pill segmented toggle (Expenses | To Pay)
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
                child: SlidingSegmentedControl(
                  leftLabel: 'Expenses',
                  rightLabel: 'To Pay',
                  selectedIndex: _activeTab,
                  trackColor:
                      isDark ? AppColors.gray875 : AppColors.indigoLight,
                  borderColor: isDark ? AppColors.gray700 : AppColors.gray100,
                  activeColor: AppColors.indigo,
                  activeTextColor: AppColors.white,
                  inactiveTextColor:
                      isDark ? AppColors.gray300 : AppColors.gray700,
                  onChanged: (idx) => setState(() {
                    _activeTab = idx;
                    _showAllTransactions = false;
                  }),
                ),
              ),

              // Scrollable body
              Expanded(
                child: Consumer<FinanceProvider>(
                  builder: (context, provider, _) {
                    if (provider.isLoading) {
                      return const Center(
                        child: CircularProgressIndicator(
                          color: AppColors.indigo,
                        ),
                      );
                    }

                    final isToPay = _activeTab == 1;
                    final list = isToPay
                        ? provider.pendingPayments
                        : provider.expenses
                            .where((e) => e.status == PaymentStatus.paid)
                            .toList();
                    final visibleList = _showAllTransactions
                        ? list
                        : list.take(5).toList();

                    return RefreshIndicator(
                      color: AppColors.indigo,
                      onRefresh: provider.loadExpenses,
                      child: AnimatedSwitcher(
                        duration: const Duration(milliseconds: 300),
                        switchInCurve: Curves.easeOutQuart,
                        switchOutCurve: Curves.easeInCubic,
                        transitionBuilder: (child, anim) {
                          final isToPayKey = child.key == const ValueKey(1);
                          return FadeTransition(
                            opacity: anim,
                            child: SlideTransition(
                              position: Tween<Offset>(
                                begin: Offset(isToPayKey ? 0.06 : -0.06, 0),
                                end: Offset.zero,
                              ).animate(anim),
                              child: child,
                            ),
                          );
                        },
                        child: SingleChildScrollView(
                          key: ValueKey(_activeTab),
                          physics: const AlwaysScrollableScrollPhysics(),
                          padding: const EdgeInsets.fromLTRB(20, 4, 20, 150),
                          child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // Monthly Summary Hero Card
                            StaggeredFadeSlide(
                              index: 0,
                              child: _FinanceHeroCard(
                                title: isToPay
                                    ? 'Need To Pay This Month'
                                    : 'This Month Expenses',
                                amount: isToPay
                                    ? provider.totalToPay
                                    : provider.monthlyTotal,
                                selectedMonth: provider.selectedMonth,
                                isToPay: isToPay,
                                onPickMonth: _showMonthPicker,
                              ),
                            ),
                            const SizedBox(height: 24),

                            // Transactions Section Header
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Row(
                                  children: [
                                    Icon(
                                      Icons.receipt_long_rounded,
                                      size: 20,
                                      color: isDark
                                          ? AppColors.gray50
                                          : AppColors.gray850,
                                    ),
                                    const SizedBox(width: 8),
                                    Text(
                                      isToPay
                                          ? 'Transactions'
                                          : 'Recent Transactions',
                                      style: TextStyle(
                                        fontSize: 16,
                                        fontWeight: FontWeight.w700,
                                        color: isDark
                                            ? AppColors.gray50
                                            : AppColors.gray850,
                                      ),
                                    ),
                                  ],
                                ),
                                if (list.length > 5)
                                  GestureDetector(
                                    onTap: () => setState(() {
                                      _showAllTransactions =
                                          !_showAllTransactions;
                                    }),
                                    child: Text(
                                      _showAllTransactions
                                          ? 'Show Less'
                                          : 'View All >',
                                      style: TextStyle(
                                        fontSize: 13,
                                        fontWeight: FontWeight.w600,
                                        color: isToPay
                                            ? AppColors.gray400
                                            : AppColors.blue600,
                                      ),
                                    ),
                                  ),
                              ],
                            ),
                            const SizedBox(height: 14),

                            if (visibleList.isEmpty)
                              _EmptyTransactionsCard(isToPay: isToPay)
                            else
                              ...List.generate(visibleList.length, (i) {
                                final expense = visibleList[i];
                                return StaggeredFadeSlide(
                                  index: i + 1,
                                  child: Padding(
                                    padding: const EdgeInsets.only(bottom: 12),
                                    child: _FigmaExpenseCard(
                                      expense: expense,
                                      onTap: () => _navigateToForm(expense),
                                      onDelete: () =>
                                          _confirmDelete(expense.id),
                                      onMarkPaid:
                                          expense.status != PaymentStatus.paid
                                              ? () => provider
                                                  .markAsPaid(expense.id)
                                              : null,
                                    ),
                                  ),
                                );
                              }),

                            const SizedBox(height: 20),

                            // Spending by Category
                            Row(
                              children: [
                                Icon(
                                  Icons.category_outlined,
                                  size: 20,
                                  color: isDark
                                      ? AppColors.gray50
                                      : AppColors.gray850,
                                ),
                                const SizedBox(width: 8),
                                Text(
                                  'Spending by Category',
                                  style: TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.w700,
                                    color: isDark
                                        ? AppColors.gray50
                                        : AppColors.gray850,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 14),

                            _SpendingCategoryDonutCard(
                              breakdown: provider.categoryBreakdown,
                            ),
                          ],
                        ),
                      ),
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _FinanceHeroCard extends StatelessWidget {
  final String title;
  final double amount;
  final DateTime selectedMonth;
  final bool isToPay;
  final VoidCallback onPickMonth;

  const _FinanceHeroCard({
    required this.title,
    required this.amount,
    required this.selectedMonth,
    required this.isToPay,
    required this.onPickMonth,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final stripeColor = isToPay ? AppColors.red700 : AppColors.blue900;
    final iconBg = isToPay
        ? (isDark ? const Color(0xFF3E1C1E) : AppColors.red50)
        : (isDark ? const Color(0xFF1A2540) : AppColors.blue100);
    final iconColor = isToPay ? AppColors.red700 : AppColors.blue700;
    final monthText = DateFormat('MMM yyyy').format(selectedMonth);

    return Container(
      decoration: BoxDecoration(
        color: isDark ? AppColors.gray875 : AppColors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: isDark ? 0.25 : 0.06),
            blurRadius: 16,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(16),
        child: IntrinsicHeight(
          child: Row(
            children: [
              AnimatedContainer(
                duration: const Duration(milliseconds: 260),
                width: 4,
                color: stripeColor,
              ),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(18, 18, 18, 18),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              title,
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w500,
                                color: isDark
                                    ? AppColors.gray350
                                    : AppColors.gray600,
                              ),
                            ),
                            const SizedBox(height: 6),
                            AnimatedCurrencyText(
                              value: amount,
                              pattern: '#,##0',
                              style: TextStyle(
                                fontSize: 28,
                                fontWeight: FontWeight.w800,
                                color: isDark
                                    ? AppColors.gray50
                                    : AppColors.gray850,
                                height: 1.1,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              'LKR',
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w700,
                                color: isDark
                                    ? AppColors.gray350
                                    : AppColors.gray700,
                              ),
                            ),
                          ],
                        ),
                      ),
                      GestureDetector(
                        onTap: onPickMonth,
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Container(
                              width: 40,
                              height: 40,
                              decoration: BoxDecoration(
                                color: iconBg,
                                borderRadius: BorderRadius.circular(10),
                              ),
                              alignment: Alignment.center,
                              child: Icon(
                                Icons.calendar_today_rounded,
                                size: 20,
                                color: iconColor,
                              ),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              monthText,
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w500,
                                color: isDark
                                    ? AppColors.gray350
                                    : AppColors.gray600,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _FigmaExpenseCard extends StatelessWidget {
  final Expense expense;
  final VoidCallback onTap;
  final VoidCallback onDelete;
  final VoidCallback? onMarkPaid;

  const _FigmaExpenseCard({
    required this.expense,
    required this.onTap,
    required this.onDelete,
    this.onMarkPaid,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final isPaid = expense.status == PaymentStatus.paid;
    final isOverdue = expense.status == PaymentStatus.overdue;
    final amountStr = 'Rs ${NumberFormat('#,##0').format(expense.amount)}';
    final dateStr = DateFormat('d/MM/yyyy').format(expense.date);

    return Slidable(
      endActionPane: ActionPane(
        motion: const StretchMotion(),
        children: [
          if (onMarkPaid != null)
            SlidableAction(
              onPressed: (_) => onMarkPaid!(),
              backgroundColor: AppColors.green500,
              foregroundColor: AppColors.white,
              icon: Icons.check_rounded,
              label: 'Paid',
              borderRadius: BorderRadius.circular(12),
            ),
          SlidableAction(
            onPressed: (_) => onDelete(),
            backgroundColor: AppColors.red500,
            foregroundColor: AppColors.white,
            icon: Icons.delete_outline_rounded,
            label: 'Delete',
            borderRadius: BorderRadius.circular(12),
          ),
        ],
      ),
      child: Material(
        color: isDark ? AppColors.gray875 : AppColors.white,
        borderRadius: BorderRadius.circular(16),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(16),
          child: Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(16),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: isDark ? 0.2 : 0.04),
                  blurRadius: 12,
                  offset: const Offset(0, 3),
                ),
              ],
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: _categoryBg(expense.category, isDark),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  alignment: Alignment.center,
                  child: Icon(
                    _categoryIcon(expense.category),
                    size: 22,
                    color: _categoryColor(expense.category),
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                            child: Text(
                              expense.title,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.w700,
                                color: isDark
                                    ? AppColors.gray50
                                    : AppColors.gray850,
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Text(
                            amountStr,
                            style: TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w700,
                              color: isDark
                                  ? AppColors.gray50
                                  : AppColors.gray850,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 3),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            expense.category.displayName,
                            style: TextStyle(
                              fontSize: 12,
                              color: isDark
                                  ? AppColors.gray400
                                  : AppColors.gray500,
                            ),
                          ),
                          Text(
                            dateStr,
                            style: TextStyle(
                              fontSize: 12,
                              color: isDark
                                  ? AppColors.gray400
                                  : AppColors.gray500,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 3,
                            ),
                            decoration: BoxDecoration(
                              color: isPaid
                                  ? AppColors.green75
                                  : isOverdue
                                      ? AppColors.red100
                                      : AppColors.orange75,
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Text(
                              expense.status.displayName,
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w600,
                                color: isPaid
                                    ? AppColors.green600
                                    : isOverdue
                                        ? AppColors.red700
                                        : AppColors.orange700,
                              ),
                            ),
                          ),
                          if (!isPaid && expense.dueDate != null) ...[
                            const SizedBox(width: 10),
                            Text(
                              'Due: ${DateFormat('d/M/yyyy').format(expense.dueDate!)}',
                              style: const TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w600,
                                color: AppColors.red700,
                              ),
                            ),
                          ],
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  IconData _categoryIcon(ExpenseCategory category) {
    switch (category) {
      case ExpenseCategory.bills:
        return Icons.receipt_long_rounded;
      case ExpenseCategory.food:
        return Icons.restaurant_rounded;
      case ExpenseCategory.transport:
        return Icons.directions_car_rounded;
      case ExpenseCategory.shopping:
        return Icons.shopping_bag_rounded;
      case ExpenseCategory.entertainment:
        return Icons.movie_outlined;
      case ExpenseCategory.health:
        return Icons.local_hospital_rounded;
      case ExpenseCategory.education:
        return Icons.school_rounded;
      case ExpenseCategory.other:
        return Icons.home_outlined;
    }
  }

  Color _categoryColor(ExpenseCategory category) {
    switch (category) {
      case ExpenseCategory.bills:
        return AppColors.red700;
      case ExpenseCategory.food:
        return AppColors.orange600;
      case ExpenseCategory.transport:
        return AppColors.blue700;
      case ExpenseCategory.shopping:
        return AppColors.pink500;
      case ExpenseCategory.entertainment:
        return AppColors.indigo;
      case ExpenseCategory.health:
        return AppColors.green700;
      case ExpenseCategory.education:
        return AppColors.blue600;
      case ExpenseCategory.other:
        return AppColors.blue900;
    }
  }

  Color _categoryBg(ExpenseCategory category, bool isDark) {
    if (isDark) return AppColors.gray900;
    switch (category) {
      case ExpenseCategory.bills:
        return AppColors.red50;
      case ExpenseCategory.food:
        return AppColors.orange50;
      case ExpenseCategory.transport:
        return AppColors.blue75;
      case ExpenseCategory.shopping:
        return AppColors.pink50;
      case ExpenseCategory.entertainment:
        return AppColors.indigoLight;
      case ExpenseCategory.health:
        return AppColors.green50;
      case ExpenseCategory.education:
        return AppColors.blue50;
      case ExpenseCategory.other:
        return AppColors.blue50;
    }
  }
}

class _EmptyTransactionsCard extends StatelessWidget {
  final bool isToPay;

  const _EmptyTransactionsCard({required this.isToPay});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 28, horizontal: 20),
      decoration: BoxDecoration(
        color: isDark ? AppColors.gray875 : AppColors.white,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        children: [
          Icon(
            isToPay ? Icons.check_circle_outline_rounded : Icons.receipt_long,
            size: 36,
            color: AppColors.gray400,
          ),
          const SizedBox(height: 8),
          Text(
            isToPay ? 'No pending payments!' : 'No expenses recorded yet',
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: isDark ? AppColors.gray300 : AppColors.gray600,
            ),
          ),
        ],
      ),
    );
  }
}

class _SpendingCategoryDonutCard extends StatelessWidget {
  final Map<ExpenseCategory, double> breakdown;

  const _SpendingCategoryDonutCard({required this.breakdown});

  static const List<Color> _palette = [
    AppColors.indigo,
    AppColors.blue500,
    AppColors.green500,
    AppColors.orange600,
    AppColors.pink500,
    AppColors.red500,
    AppColors.gray400,
    Color(0xFFC49E85),
  ];

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final total = breakdown.values.fold(0.0, (a, b) => a + b);
    final entries = breakdown.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));

    final displayEntries = entries.isNotEmpty
        ? entries
        : [
            const MapEntry(ExpenseCategory.bills, 0.0),
            const MapEntry(ExpenseCategory.food, 0.0),
            const MapEntry(ExpenseCategory.other, 0.0),
          ];

    final totalLabel = total >= 1000
        ? 'Rs ${(total / 1000).toStringAsFixed(total % 1000 == 0 ? 0 : 1)}k'
        : 'Rs ${total.toStringAsFixed(0)}';

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: isDark ? AppColors.gray875 : AppColors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: isDark ? 0.2 : 0.05),
            blurRadius: 14,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          // Animated donut ring
          SizedBox(
            width: 140,
            height: 140,
            child: TweenAnimationBuilder<double>(
              tween: Tween<double>(begin: 0.0, end: 1.0),
              duration: const Duration(milliseconds: 780),
              curve: Curves.easeOutCubic,
              builder: (context, progress, child) => Stack(
                alignment: Alignment.center,
                children: [
                  CustomPaint(
                    size: const Size(140, 140),
                    painter: _DonutRingPainter(
                      values: displayEntries.map((e) => e.value).toList(),
                      colors: _palette,
                      trackColor: isDark ? AppColors.gray700 : AppColors.gray100,
                      progress: progress,
                    ),
                  ),
                  child!,
                ],
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    'TOTAL',
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w500,
                      letterSpacing: 0.6,
                      color: isDark ? AppColors.gray400 : AppColors.gray500,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    totalLabel,
                    style: TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.w800,
                      color: isDark ? AppColors.gray50 : AppColors.gray850,
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 24),

          // Legend rows
          ...List.generate(displayEntries.length, (i) {
            final entry = displayEntries[i];
            final dotColor = _palette[i % _palette.length];
            final isZero = entry.value == 0;
            return Padding(
              padding: const EdgeInsets.symmetric(vertical: 6),
              child: Row(
                children: [
                  Container(
                    width: 10,
                    height: 10,
                    decoration: BoxDecoration(
                      color: dotColor,
                      shape: BoxShape.circle,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      entry.key.displayName,
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                        color: isZero
                            ? AppColors.gray400
                            : (isDark ? AppColors.gray200 : AppColors.gray700),
                      ),
                    ),
                  ),
                  Text(
                    'Rs ${NumberFormat('#,##0').format(entry.value)}',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      color: isZero
                          ? AppColors.gray400
                          : (isDark ? AppColors.gray50 : AppColors.gray850),
                    ),
                  ),
                ],
              ),
            );
          }),
        ],
      ),
    );
  }
}

class _DonutRingPainter extends CustomPainter {
  final List<double> values;
  final List<Color> colors;
  final Color trackColor;
  final double progress;

  _DonutRingPainter({
    required this.values,
    required this.colors,
    required this.trackColor,
    required this.progress,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final strokeWidth = 14.0;
    final rect = Offset(strokeWidth / 2, strokeWidth / 2) &
        Size(size.width - strokeWidth, size.height - strokeWidth);

    final trackPaint = Paint()
      ..color = trackColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth;
    canvas.drawOval(rect, trackPaint);

    final total = values.fold(0.0, (a, b) => a + b);
    if (total <= 0) return;

    double startAngle = -math.pi / 2;
    for (int i = 0; i < values.length; i++) {
      final val = values[i];
      if (val <= 0) continue;
      final sweep = (val / total) * 2 * math.pi * progress;
      final paint = Paint()
        ..color = colors[i % colors.length]
        ..style = PaintingStyle.stroke
        ..strokeWidth = strokeWidth
        ..strokeCap = StrokeCap.butt;
      canvas.drawArc(rect, startAngle, sweep, false, paint);
      startAngle += sweep;
    }
  }

  @override
  bool shouldRepaint(covariant _DonutRingPainter oldDelegate) =>
      oldDelegate.values != values ||
      oldDelegate.trackColor != trackColor ||
      oldDelegate.progress != progress;
}
