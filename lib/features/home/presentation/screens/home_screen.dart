import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/routes/app_routes.dart';
import '../../../finance/domain/services/finance_insight_analyzer.dart';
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
import '../../../../shared/widgets/app_animations.dart';
import '../../../../shared/widgets/user_avatar.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _selectedIndex = 0;
  int _previousIndex = 0;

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
    if (index == _selectedIndex) return;
    setState(() {
      _previousIndex = _selectedIndex;
      _selectedIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final movingForward = _selectedIndex >= _previousIndex;

    return Scaffold(
      backgroundColor: isDark ? AppColors.gray950 : AppColors.gray50,
      extendBody: true,
      body: AnimatedSwitcher(
        duration: const Duration(milliseconds: 340),
        reverseDuration: const Duration(milliseconds: 240),
        switchInCurve: Curves.easeOutQuart,
        switchOutCurve: Curves.easeInCubic,
        layoutBuilder: (currentChild, previousChildren) => Stack(
          fit: StackFit.expand,
          children: [
            ...previousChildren,
            ?currentChild,
          ],
        ),
        transitionBuilder: (child, animation) {
          final isIncoming = child.key == ValueKey<int>(_selectedIndex);
          final dx = isIncoming
              ? (movingForward ? 0.08 : -0.08)
              : (movingForward ? -0.05 : 0.05);
          final slideAnim = Tween<Offset>(
            begin: Offset(dx, 0),
            end: Offset.zero,
          ).animate(animation);
          final scaleAnim = Tween<double>(
            begin: isIncoming ? 0.985 : 0.99,
            end: 1.0,
          ).animate(animation);

          return FadeTransition(
            opacity: animation,
            child: SlideTransition(
              position: slideAnim,
              child: ScaleTransition(
                scale: scaleAnim,
                child: child,
              ),
            ),
          );
        },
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
                        StaggeredFadeSlide(
                          index: 0,
                          child: _YourFinanceCard(
                            onTap: () => onNavigateTab(1),
                          ),
                        ),
                        const SizedBox(height: 28),

                        // 2. Overview Section
                        StaggeredFadeSlide(
                          index: 1,
                          child: _SectionHeader(
                            icon: Icons.insert_chart_outlined_rounded,
                            title: 'Overview',
                            textColor:
                                isDark ? AppColors.gray50 : AppColors.gray850,
                          ),
                        ),
                        const SizedBox(height: 16),
                        _OverviewSection(onNavigateTab: onNavigateTab),
                        const SizedBox(height: 28),

                        // 3. Quick Action Section
                        StaggeredFadeSlide(
                          index: 5,
                          child: _SectionHeader(
                            icon: Icons.bolt_rounded,
                            title: 'Quick Action',
                            textColor:
                                isDark ? AppColors.gray50 : AppColors.gray950,
                          ),
                        ),
                        const SizedBox(height: 16),
                        const StaggeredFadeSlide(
                          index: 6,
                          child: _QuickActionRow(),
                        ),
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

class _YourFinanceCard extends StatefulWidget {
  final VoidCallback onTap;

  const _YourFinanceCard({required this.onTap});

  @override
  State<_YourFinanceCard> createState() => _YourFinanceCardState();
}

class _YourFinanceCardState extends State<_YourFinanceCard> {
  int _insightIndex = 0;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Consumer<FinanceProvider>(
      builder: (context, finance, _) {
        final insights = FinanceInsightAnalyzer.analyze(finance.allExpenses);
        final safeIndex = _insightIndex % insights.length;
        final activeInsight = insights[safeIndex];

        return TapScale(
          pressedScale: 0.98,
          onTap: widget.onTap,
          child: Material(
            color: isDark ? const Color(0xFF1D2238) : AppColors.financeCardBg,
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
                          amount: finance.monthlyTotal,
                          currency: 'LKR',
                          isDark: isDark,
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: _FinanceMetric(
                          label: 'To Pay',
                          amount: finance.totalToPay,
                          currency: 'LKR',
                          isDark: isDark,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 18),

                  // Dynamic Multi-Color Insight Banner (tap to cycle if multiple insights)
                  GestureDetector(
                    onTap: insights.length > 1
                        ? () {
                            HapticFeedback.selectionClick();
                            setState(() {
                              _insightIndex =
                                  (_insightIndex + 1) % insights.length;
                            });
                          }
                        : null,
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 320),
                      curve: Curves.easeOutCubic,
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 14,
                      ),
                      decoration: BoxDecoration(
                        color: activeInsight.backgroundColor,
                        borderRadius: BorderRadius.circular(12),
                        boxShadow: [
                          BoxShadow(
                            color: activeInsight.backgroundColor
                                .withValues(alpha: 0.28),
                            blurRadius: 10,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.center,
                            children: [
                              AnimatedSwitcher(
                                duration: const Duration(milliseconds: 260),
                                transitionBuilder: (child, anim) =>
                                    ScaleTransition(
                                  scale: CurvedAnimation(
                                    parent: anim,
                                    curve: Curves.easeOutBack,
                                  ),
                                  child: FadeTransition(
                                    opacity: anim,
                                    child: child,
                                  ),
                                ),
                                child: Icon(
                                  activeInsight.icon,
                                  key: ValueKey(activeInsight.id),
                                  color: AppColors.white,
                                  size: 24,
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: AnimatedSwitcher(
                                  duration: const Duration(milliseconds: 260),
                                  transitionBuilder: (child, anim) =>
                                      FadeTransition(
                                    opacity: anim,
                                    child: SlideTransition(
                                      position: Tween<Offset>(
                                        begin: const Offset(0, 0.15),
                                        end: Offset.zero,
                                      ).animate(anim),
                                      child: child,
                                    ),
                                  ),
                                  child: Text(
                                    activeInsight.message,
                                    key: ValueKey(activeInsight.id),
                                    style: const TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w500,
                                      height: 16 / 12,
                                      color: AppColors.white,
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                          if (insights.length > 1) ...[
                            const SizedBox(height: 10),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: List.generate(insights.length, (i) {
                                final isCurrent = i == safeIndex;
                                return AnimatedContainer(
                                  duration: const Duration(milliseconds: 220),
                                  margin:
                                      const EdgeInsets.symmetric(horizontal: 3),
                                  width: isCurrent ? 16 : 5,
                                  height: 5,
                                  decoration: BoxDecoration(
                                    color: AppColors.white.withValues(
                                        alpha: isCurrent ? 0.95 : 0.4),
                                    borderRadius: BorderRadius.circular(3),
                                  ),
                                );
                              }),
                            ),
                          ],
                        ],
                      ),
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
}

class _FinanceMetric extends StatelessWidget {
  final String label;
  final double amount;
  final String currency;
  final bool isDark;

  const _FinanceMetric({
    required this.label,
    required this.amount,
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
        AnimatedCurrencyText(
          value: amount,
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
        StaggeredFadeSlide(
          index: 2,
          child: Consumer<TaskProvider>(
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
        ),
        const SizedBox(height: 14),

        // Grocery card
        StaggeredFadeSlide(
          index: 3,
          child: Consumer<GroceryProvider>(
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
        ),
        const SizedBox(height: 14),

        // Wishlist card
        StaggeredFadeSlide(
          index: 4,
          child: Consumer<WishlistProvider>(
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

    return TapScale(
      pressedScale: 0.97,
      onTap: onTap,
      child: Material(
        color: cardColor,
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
