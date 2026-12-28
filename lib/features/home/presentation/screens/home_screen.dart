import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/routes/app_routes.dart';
import '../../../finance/presentation/providers/finance_provider.dart';
import '../../../finance/presentation/screens/finance_screen.dart';
import '../../../grocery/presentation/providers/grocery_provider.dart';
import '../../../grocery/presentation/screens/grocery_list_screen.dart';
import '../../../tasks/presentation/providers/task_provider.dart';
import '../../../tasks/presentation/screens/tasks_list_screen.dart';
import '../../../wishlist/presentation/providers/wishlist_provider.dart';
import '../../../wishlist/presentation/screens/wishlist_list_screen.dart';
import '../widgets/fixed_dashboard_header.dart';
import '../widgets/floating_bottom_nav.dart';
import '../../../../shared/widgets/user_avatar.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _selectedIndex = 0;

  @override
  void initState() {
    super.initState();
    _loadAllData();
  }

  void _loadAllData() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      context.read<TaskProvider>().loadTasks();
      context.read<WishlistProvider>().loadItems();
      context.read<GroceryProvider>().loadItems();
      context.read<FinanceProvider>().loadExpenses();
    });
  }

  void _selectTab(int index) {
    setState(() {
      _selectedIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: isDark ? AppColors.gray950 : AppColors.gray50,
      extendBody: true,
      body: AnimatedSwitcher(
        duration: const Duration(milliseconds: 240),
        switchInCurve: Curves.easeOutCubic,
        switchOutCurve: Curves.easeInCubic,
        transitionBuilder: (child, animation) => FadeTransition(
          opacity: animation,
          child: ScaleTransition(
            scale: Tween<double>(begin: 0.985, end: 1.0).animate(animation),
            child: child,
          ),
        ),
        child: KeyedSubtree(
          key: ValueKey<int>(_selectedIndex),
          child: _buildTab(_selectedIndex),
        ),
      ),
      bottomNavigationBar: FloatingBottomNav(
        selectedIndex: _selectedIndex,
        onTap: _selectTab,
      ),
    );
  }

  Widget _buildTab(int index) {
    switch (index) {
      case 0:
        return _OverviewDashboard(onNavigateTab: _selectTab);
      case 1:
        return const FinanceScreen();
      case 2:
        return const TasksListScreen();
      case 3:
        return const GroceryListScreen();
      case 4:
        return const WishlistListScreen();
      default:
        return _OverviewDashboard(onNavigateTab: _selectTab);
    }
  }
}

class _OverviewDashboard extends StatelessWidget {
  final ValueChanged<int> onNavigateTab;

  const _OverviewDashboard({required this.onNavigateTab});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Stack(
      fit: StackFit.expand,
      children: [
        // Subtle pastel mesh background from Figma
        Positioned.fill(
          child: IgnorePointer(
            child: Opacity(
              opacity: isDark ? 0.05 : 0.10,
              child: Image.asset(
                'assets/images/bg_mesh.png',
                fit: BoxFit.cover,
              ),
            ),
          ),
        ),

        // Fixed header + scrollable content
        SafeArea(
          bottom: false,
          child: Column(
            children: [
              // Fixed Header (pinned at top)
              const FixedDashboardHeader(),

              // Scrollable dashboard content
              Expanded(
                child: RefreshIndicator(
                  color: AppColors.indigo,
                  onRefresh: () async {
                    await Future.wait([
                      context.read<TaskProvider>().loadTasks(),
                      context.read<WishlistProvider>().loadItems(),
                      context.read<GroceryProvider>().loadItems(),
                      context.read<FinanceProvider>().loadExpenses(),
                    ]);
                  },
                  child: SingleChildScrollView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    padding: const EdgeInsets.fromLTRB(20, 4, 20, 112),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // 1. Your Finance Card
                        _YourFinanceCard(
                          onTap: () => onNavigateTab(1),
                        ),
                        const SizedBox(height: 28),

                        // 2. Overview Section
                        _SectionHeader(
                          icon: Icons.insert_chart_outlined_rounded,
                          title: 'Overview',
                          textColor:
                              isDark ? AppColors.gray50 : AppColors.gray850,
                        ),
                        const SizedBox(height: 16),
                        _OverviewSection(onNavigateTab: onNavigateTab),
                        const SizedBox(height: 28),

                        // 3. Quick Action Section
                        _SectionHeader(
                          icon: Icons.bolt_rounded,
                          title: 'Quick Action',
                          textColor:
                              isDark ? AppColors.gray50 : AppColors.gray950,
                        ),
                        const SizedBox(height: 16),
                        const _QuickActionRow(),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _SectionHeader extends StatelessWidget {
  final IconData icon;
  final String title;
  final Color textColor;

  const _SectionHeader({
    required this.icon,
    required this.title,
    required this.textColor,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: 22, color: textColor),
        const SizedBox(width: 10),
        Text(
          title,
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w700,
            color: textColor,
          ),
        ),
      ],
    );
  }
}

// ============================================
// Your Finance Card (Figma node 14:100)
// ============================================

class _YourFinanceCard extends StatelessWidget {
  final VoidCallback onTap;

  const _YourFinanceCard({required this.onTap});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final amountFormat = NumberFormat('#,##0.00');

    return Consumer<FinanceProvider>(
      builder: (context, finance, _) {
        final monthlyExpenses = amountFormat.format(finance.monthlyTotal);
        final toPay = amountFormat.format(finance.totalToPay);
        final insightMessage = _buildInsightMessage(finance);

        return Material(
          color: isDark ? const Color(0xFF1D2238) : AppColors.financeCardBg,
          borderRadius: BorderRadius.circular(16),
          child: InkWell(
            onTap: onTap,
            borderRadius: BorderRadius.circular(16),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 14, 16, 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Card title row
                  const Row(
                    children: [
                      Icon(
                        Icons.account_balance_wallet_rounded,
                        color: AppColors.indigo,
                        size: 24,
                      ),
                      SizedBox(width: 12),
                      Text(
                        'Your Finance',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                          color: AppColors.indigo,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),

                  // Subtle Indigo divider line
                  Container(
                    height: 1.2,
                    width: double.infinity,
                    color: AppColors.indigo.withValues(alpha: 0.45),
                  ),
                  const SizedBox(height: 16),

                  // Monthly Expenses & To Pay columns
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: _FinanceMetric(
                          label: 'Monthly Expenses',
                          value: monthlyExpenses,
                          currency: 'LKR',
                          isDark: isDark,
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: _FinanceMetric(
                          label: 'To Pay',
                          value: toPay,
                          currency: 'LKR',
                          isDark: isDark,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 18),

                  // Inner Indigo Insight Banner (Figma node 14:101)
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 14,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.indigo,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        const Icon(
                          Icons.auto_graph_rounded,
                          color: AppColors.white,
                          size: 24,
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            insightMessage,
                            style: const TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w400,
                              height: 16 / 12,
                              color: AppColors.white,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  String _buildInsightMessage(FinanceProvider finance) {
    final pendingCount = finance.pendingPayments.length;
    if (pendingCount > 0 && finance.totalToPay > 0) {
      final formatted = NumberFormat('#,##0.00').format(finance.totalToPay);
      return 'You have $pendingCount pending ${pendingCount == 1 ? 'payment' : 'payments'} totaling LKR $formatted due soon.';
    }
    if (finance.monthlyTotal > 0) {
      return 'All bills are settled! Keep tracking your expenses to stay on budget.';
    }
    return "You're on track to save 12% more than last month. Keep it up!";
  }
}

class _FinanceMetric extends StatelessWidget {
  final String label;
  final String value;
  final String currency;
  final bool isDark;

  const _FinanceMetric({
    required this.label,
    required this.value,
    required this.currency,
    required this.isDark,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: isDark ? AppColors.gray300 : AppColors.gray700,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          value,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.w600,
            color: isDark ? AppColors.gray50 : AppColors.gray850,
            height: 1.15,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          currency,
          style: TextStyle(
            fontSize: 10,
            fontWeight: FontWeight.w600,
            color: isDark ? AppColors.gray350 : AppColors.gray850,
          ),
        ),
      ],
    );
  }
}

// ============================================
// Overview Section (Task, Grocery, Wishlist)
// ============================================

class _OverviewSection extends StatelessWidget {
  final ValueChanged<int> onNavigateTab;

  const _OverviewSection({required this.onNavigateTab});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Column(
      children: [
        // Task card
        Consumer<TaskProvider>(
          builder: (context, taskProvider, _) {
            return _OverviewTile(
              title: 'Task',
              subtitle: '${taskProvider.totalTasks} Total',
              badgeText: '${taskProvider.pendingTasks} Pending',
              icon: Icons.assignment_outlined,
              cardColor:
                  isDark ? const Color(0xFF1A2540) : AppColors.blue100,
              accentColor:
                  isDark ? const Color(0xFF60A5FA) : AppColors.blue600,
              badgeBgColor:
                  isDark ? const Color(0xFF263B66) : AppColors.blue300,
              onTap: () => onNavigateTab(2),
            );
          },
        ),
        const SizedBox(height: 14),

        // Grocery card
        Consumer<GroceryProvider>(
          builder: (context, groceryProvider, _) {
            final remaining =
                groceryProvider.pendingItems + groceryProvider.inCartItems;
            return _OverviewTile(
              title: 'Grocery',
              subtitle: '${groceryProvider.totalItems} Total',
              badgeText: '$remaining Remaining',
              icon: Icons.shopping_cart_outlined,
              cardColor:
                  isDark ? const Color(0xFF132E24) : AppColors.groceryCardBg,
              accentColor: AppColors.green500,
              badgeBgColor:
                  isDark ? const Color(0xFF1A4735) : AppColors.green200,
              onTap: () => onNavigateTab(3),
            );
          },
        ),
        const SizedBox(height: 14),

        // Wishlist card
        Consumer<WishlistProvider>(
          builder: (context, wishlistProvider, _) {
            return _OverviewTile(
              title: 'Wishlist',
              subtitle: '${wishlistProvider.totalItems} Total',
              badgeText: '${wishlistProvider.pendingItems} Remaining',
              icon: Icons.favorite_border_rounded,
              cardColor:
                  isDark ? const Color(0xFF331B29) : AppColors.pink50,
              accentColor: AppColors.pink500,
              badgeBgColor:
                  isDark ? const Color(0xFF52253E) : AppColors.pink100,
              onTap: () => onNavigateTab(4),
            );
          },
        ),
      ],
    );
  }
}

class _OverviewTile extends StatelessWidget {
  final String title;
  final String subtitle;
  final String badgeText;
  final IconData icon;
  final Color cardColor;
  final Color accentColor;
  final Color badgeBgColor;
  final VoidCallback onTap;

  const _OverviewTile({
    required this.title,
    required this.subtitle,
    required this.badgeText,
    required this.icon,
    required this.cardColor,
    required this.accentColor,
    required this.badgeBgColor,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Material(
      color: cardColor,
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Container(
          height: 64,
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: isDark
                  ? Colors.white.withValues(alpha: 0.08)
                  : AppColors.gray200.withValues(alpha: 0.25),
              width: 1,
            ),
          ),
          child: Row(
            children: [
              // Leading icon container (36x36)
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: badgeBgColor,
                  borderRadius: BorderRadius.circular(8),
                ),
                alignment: Alignment.center,
                child: Icon(icon, size: 20, color: accentColor),
              ),
              const SizedBox(width: 12),

              // Title & Total count
              Expanded(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        color: accentColor,
                        height: 1.2,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      subtitle,
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w400,
                        color: isDark ? AppColors.gray300 : AppColors.gray850,
                      ),
                    ),
                  ],
                ),
              ),

              // Trailing status pill
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                decoration: BoxDecoration(
                  color: badgeBgColor,
                  borderRadius: BorderRadius.circular(4),
                ),
                child: Text(
                  badgeText,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: isDark ? AppColors.gray50 : AppColors.gray850,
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

// ============================================
// Quick Action Row (4 circular indigo buttons)
// ============================================

class _QuickActionRow extends StatelessWidget {
  const _QuickActionRow();

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _QuickActionItem(
          icon: Icons.add_task_rounded,
          label: 'Add Task',
          onTap: () => Navigator.pushNamed(context, AppRoutes.taskForm),
        ),
        _QuickActionItem(
          icon: Icons.add_card_rounded,
          label: 'New Expenses',
          onTap: () => Navigator.pushNamed(context, AppRoutes.expenseForm),
        ),
        _QuickActionItem(
          icon: Icons.add_shopping_cart_rounded,
          label: 'Add Grocery',
          onTap: () => Navigator.pushNamed(context, AppRoutes.groceryForm),
        ),
        _QuickActionItem(
          icon: Icons.favorite_border_rounded,
          label: 'Add to Wishlist',
          onTap: () => Navigator.pushNamed(context, AppRoutes.wishlistForm),
        ),
      ],
    );
  }
}

class _QuickActionItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  const _QuickActionItem({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Expanded(
      child: TapScale(
        pressedScale: 0.90,
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 4),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: AppColors.indigo,
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: const Color(0xFF434CD3).withValues(alpha: 0.35),
                      blurRadius: 8,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                alignment: Alignment.center,
                child: Icon(icon, color: AppColors.white, size: 22),
              ),
              const SizedBox(height: 6),
              Text(
                label,
                textAlign: TextAlign.center,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.w400,
                  color: isDark ? AppColors.gray300 : AppColors.gray700,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
