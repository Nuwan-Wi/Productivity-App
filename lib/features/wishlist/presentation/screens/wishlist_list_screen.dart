import 'package:flutter/material.dart';
import 'package:flutter_slidable/flutter_slidable.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/routes/app_routes.dart';
import '../../../../shared/widgets/app_animations.dart';
import '../../../../shared/widgets/app_screen_background.dart';
import '../../../../shared/widgets/user_avatar.dart';
import '../../../home/presentation/widgets/fixed_dashboard_header.dart';
import '../../domain/entities/wishlist_item.dart';
import '../providers/wishlist_provider.dart';

class WishlistListScreen extends StatefulWidget {
  const WishlistListScreen({super.key});

  @override
  State<WishlistListScreen> createState() => _WishlistListScreenState();
}

class _WishlistListScreenState extends State<WishlistListScreen> {
  final TextEditingController _searchController = TextEditingController();
  int _filterMode = 0; // 0 = All, 1 = Remaining, 2 = Purchased
  bool _showAll = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      context.read<WishlistProvider>().loadItems();
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _navigateToForm(WishlistItem? item) {
    Navigator.pushNamed(
      context,
      AppRoutes.wishlistForm,
      arguments: item != null ? {'item': item} : null,
    );
  }

  void _confirmDelete(String id) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Item'),
        content: const Text('Are you sure you want to delete this item?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              context.read<WishlistProvider>().deleteItem(id);
              Navigator.pop(context);
            },
            style: TextButton.styleFrom(foregroundColor: AppColors.red500),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }

  Future<void> _openLink(String url) async {
    final uri = Uri.tryParse(url);
    if (uri != null && await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    }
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
              const FixedDashboardHeader(
                subtitle: 'Your Command Center,',
                title: 'Wishlist Manager',
              ),

              // Search bar
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
                child: TextField(
                  controller: _searchController,
                  onChanged: (value) {
                    context.read<WishlistProvider>().setSearchQuery(value);
                  },
                  decoration: InputDecoration(
                    hintText: 'Search wishlist...',
                    hintStyle: TextStyle(
                      fontSize: 15,
                      color: isDark ? AppColors.gray400 : AppColors.gray450,
                    ),
                    prefixIcon: Icon(
                      Icons.search_rounded,
                      color: isDark ? AppColors.gray400 : AppColors.gray500,
                      size: 22,
                    ),
                    suffixIcon: _searchController.text.isNotEmpty
                        ? IconButton(
                            icon: const Icon(Icons.clear_rounded, size: 18),
                            onPressed: () {
                              _searchController.clear();
                              context
                                  .read<WishlistProvider>()
                                  .setSearchQuery('');
                              setState(() {});
                            },
                          )
                        : null,
                    filled: true,
                    fillColor:
                        isDark ? AppColors.gray875 : AppColors.indigoLight,
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 14,
                    ),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide(
                        color: isDark ? AppColors.gray700 : AppColors.gray175,
                      ),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide(
                        color: isDark ? AppColors.gray700 : AppColors.gray175,
                      ),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: const BorderSide(
                        color: AppColors.indigo,
                        width: 1.5,
                      ),
                    ),
                  ),
                ),
              ),

              // Scrollable body
              Expanded(
                child: Consumer<WishlistProvider>(
                  builder: (context, provider, _) {
                    if (provider.isLoading) {
                      return const Center(
                        child: CircularProgressIndicator(
                          color: AppColors.indigo,
                        ),
                      );
                    }

                    final filtered = provider.items.where((item) {
                      if (_filterMode == 1) return !item.isPurchased;
                      if (_filterMode == 2) return item.isPurchased;
                      return true;
                    }).toList();

                    final visible =
                        _showAll ? filtered : filtered.take(8).toList();

                    return RefreshIndicator(
                      color: AppColors.indigo,
                      onRefresh: provider.loadItems,
                      child: LayoutBuilder(
                        builder: (context, constraints) {
                          final bottomInset =
                              MediaQuery.of(context).padding.bottom;
                          return SingleChildScrollView(
                            physics: const AlwaysScrollableScrollPhysics(),
                            padding: EdgeInsets.fromLTRB(
                              20,
                              4,
                              20,
                              104 + bottomInset,
                            ),
                            child: ConstrainedBox(
                              constraints: BoxConstraints(
                                minHeight: constraints.maxHeight -
                                    (108 + bottomInset),
                              ),
                              child: IntrinsicHeight(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                            // 3 Stat Cards
                            Row(
                              children: [
                                Expanded(
                                  child: _WishlistStatCard(
                                    label: 'TOTAL',
                                    count: provider.totalItems,
                                    icon: Icons.favorite_border_rounded,
                                    isSelected: _filterMode == 0,
                                    cardBg: isDark
                                        ? const Color(0xFF331B29)
                                        : AppColors.pink50,
                                    iconBg: isDark
                                        ? const Color(0xFF52253E)
                                        : AppColors.pink100,
                                    iconColor: AppColors.pink500,
                                    countColor: AppColors.pink500,
                                    labelColor: AppColors.pink500,
                                    onTap: () =>
                                        setState(() => _filterMode = 0),
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: _WishlistStatCard(
                                    label: 'REMAINING',
                                    count: provider.pendingItems,
                                    icon: Icons.pending_outlined,
                                    isSelected: _filterMode == 1,
                                    cardBg: isDark
                                        ? AppColors.gray875
                                        : AppColors.white,
                                    iconBg: isDark
                                        ? const Color(0xFF3E2D14)
                                        : AppColors.orange75,
                                    iconColor: AppColors.orange600,
                                    countColor: isDark
                                        ? AppColors.gray50
                                        : AppColors.gray850,
                                    labelColor: isDark
                                        ? AppColors.gray400
                                        : AppColors.gray500,
                                    onTap: () =>
                                        setState(() => _filterMode = 1),
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: _WishlistStatCard(
                                    label: 'PURCHASED',
                                    count: provider.purchasedItems,
                                    icon: Icons.check_circle_outline_rounded,
                                    isSelected: _filterMode == 2,
                                    cardBg: isDark
                                        ? AppColors.gray875
                                        : AppColors.white,
                                    iconBg: isDark
                                        ? const Color(0xFF132E24)
                                        : AppColors.green75,
                                    iconColor: AppColors.green700,
                                    countColor: isDark
                                        ? AppColors.gray50
                                        : AppColors.gray850,
                                    labelColor: isDark
                                        ? AppColors.gray400
                                        : AppColors.gray500,
                                    onTap: () =>
                                        setState(() => _filterMode = 2),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 24),

                            // Recent Items header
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
                                      'Recent Items',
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
                                if (filtered.length > 8)
                                  GestureDetector(
                                    onTap: () =>
                                        setState(() => _showAll = !_showAll),
                                    child: Text(
                                      _showAll ? 'Show Less' : 'View All >',
                                      style: const TextStyle(
                                        fontSize: 13,
                                        fontWeight: FontWeight.w600,
                                        color: AppColors.gray400,
                                      ),
                                    ),
                                  ),
                              ],
                            ),
                            const SizedBox(height: 14),

                            ...List.generate(visible.length, (i) {
                              final item = visible[i];
                              return StaggeredFadeSlide(
                                index: i,
                                child: Padding(
                                  padding: const EdgeInsets.only(bottom: 12),
                                  child: _FigmaWishlistCard(
                                    item: item,
                                    onToggle: () =>
                                        provider.togglePurchased(item.id),
                                    onTap: () => _navigateToForm(item),
                                    onDelete: () => _confirmDelete(item.id),
                                    onOpenLink: (item.link != null &&
                                            item.link!.trim().isNotEmpty)
                                        ? () => _openLink(item.link!)
                                        : null,
                                  ),
                                ),
                              );
                            }),

                            const Spacer(),
                            const SizedBox(height: 16),

                            // Add more items prompt card pinned just above bottom navigation
                            TapScale(
                              pressedScale: 0.98,
                              onTap: () => _navigateToForm(null),
                              child: Container(
                                width: double.infinity,
                                padding: const EdgeInsets.symmetric(
                                  vertical: 22,
                                  horizontal: 24,
                                ),
                                decoration: BoxDecoration(
                                  color: isDark
                                      ? AppColors.gray875
                                          .withValues(alpha: 0.65)
                                      : AppColors.white.withValues(alpha: 0.78),
                                  borderRadius: BorderRadius.circular(16),
                                  border: Border.all(
                                    color: isDark
                                        ? AppColors.gray700
                                        : AppColors.gray125,
                                    width: 1.2,
                                  ),
                                ),
                                child: Column(
                                  children: [
                                    Container(
                                      width: 40,
                                      height: 40,
                                      decoration: BoxDecoration(
                                        shape: BoxShape.circle,
                                        border: Border.all(
                                          color: AppColors.gray200,
                                          width: 2.2,
                                        ),
                                      ),
                                      alignment: Alignment.center,
                                      child: const Icon(
                                        Icons.add_rounded,
                                        size: 22,
                                        color: AppColors.gray300,
                                      ),
                                    ),
                                    const SizedBox(height: 10),
                                    Text(
                                      'Add more items to your wishlist to keep\ntrack of your goals.',
                                      textAlign: TextAlign.center,
                                      style: TextStyle(
                                        fontSize: 13,
                                        height: 1.4,
                                        color: isDark
                                            ? AppColors.gray400
                                            : AppColors.gray450,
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
                        },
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

class _WishlistStatCard extends StatelessWidget {
  final String label;
  final int count;
  final IconData icon;
  final bool isSelected;
  final Color cardBg;
  final Color iconBg;
  final Color iconColor;
  final Color countColor;
  final Color labelColor;
  final VoidCallback onTap;

  const _WishlistStatCard({
    required this.label,
    required this.count,
    required this.icon,
    required this.isSelected,
    required this.cardBg,
    required this.iconBg,
    required this.iconColor,
    required this.countColor,
    required this.labelColor,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return TapScale(
      pressedScale: 0.95,
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        curve: Curves.easeOutCubic,
        padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 10),
        decoration: BoxDecoration(
          color: cardBg,
          borderRadius: BorderRadius.circular(16),
          border: isSelected
              ? Border.all(color: AppColors.pink500, width: 1.5)
              : Border.all(color: Colors.transparent, width: 1.5),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: isDark ? 0.2 : 0.05),
              blurRadius: 12,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 38,
              height: 38,
              decoration: BoxDecoration(
                color: iconBg,
                borderRadius: BorderRadius.circular(10),
              ),
              alignment: Alignment.center,
              child: Icon(icon, size: 20, color: iconColor),
            ),
            const SizedBox(height: 10),
            AnimatedIntCount(
              value: count,
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.w800,
                color: countColor,
                height: 1.1,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              label,
              style: TextStyle(
                fontSize: 10,
                fontWeight: FontWeight.w700,
                letterSpacing: 0.4,
                color: labelColor,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _FigmaWishlistCard extends StatelessWidget {
  final WishlistItem item;
  final VoidCallback onToggle;
  final VoidCallback onTap;
  final VoidCallback onDelete;
  final VoidCallback? onOpenLink;

  const _FigmaWishlistCard({
    required this.item,
    required this.onToggle,
    required this.onTap,
    required this.onDelete,
    this.onOpenLink,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final done = item.isPurchased;

    return Slidable(
      endActionPane: ActionPane(
        motion: const StretchMotion(),
        children: [
          if (onOpenLink != null)
            SlidableAction(
              onPressed: (_) => onOpenLink!(),
              backgroundColor: AppColors.blue600,
              foregroundColor: AppColors.white,
              icon: Icons.open_in_new_rounded,
              label: 'Link',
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
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(16),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: isDark ? 0.15 : 0.04),
                  blurRadius: 10,
                  offset: const Offset(0, 3),
                ),
              ],
            ),
            child: Row(
              children: [
                AnimatedCheckBox(
                  checked: done,
                  activeColor: AppColors.pink500,
                  inactiveBorderColor: AppColors.gray400,
                  onTap: onToggle,
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        item.title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                          decoration: done ? TextDecoration.lineThrough : null,
                          color: done
                              ? AppColors.gray450
                              : (isDark
                                  ? AppColors.gray50
                                  : AppColors.gray850),
                        ),
                      ),
                      const SizedBox(height: 6),
                      Wrap(
                        spacing: 6,
                        runSpacing: 4,
                        children: [
                          if (item.category != null &&
                              item.category!.trim().isNotEmpty)
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 3,
                              ),
                              decoration: BoxDecoration(
                                color: _categoryBg(item.category!, isDark),
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(
                                    _categoryIcon(item.category!),
                                    size: 12,
                                    color: _categoryFg(item.category!),
                                  ),
                                  const SizedBox(width: 4),
                                  Text(
                                    item.category!,
                                    style: TextStyle(
                                      fontSize: 11,
                                      fontWeight: FontWeight.w600,
                                      color: _categoryFg(item.category!),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          if (item.price != null)
                            Text(
                              'LKR ${NumberFormat('#,##0').format(item.price!)}',
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                                color: isDark
                                    ? AppColors.gray350
                                    : AppColors.gray500,
                              ),
                            ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 10),
                if (done)
                  const Icon(
                    Icons.check_circle_outline_rounded,
                    color: AppColors.green500,
                    size: 22,
                  )
                else
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 5,
                    ),
                    decoration: BoxDecoration(
                      color: isDark
                          ? const Color(0xFF3E2D14)
                          : AppColors.orange50,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Text(
                      'Remaining',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: AppColors.orange700,
                      ),
                    ),
                  ),
                const SizedBox(width: 10),
                Container(
                  width: 30,
                  height: 30,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: isDark ? AppColors.gray700 : AppColors.gray175,
                    ),
                  ),
                  alignment: Alignment.center,
                  child: Icon(
                    Icons.chevron_right_rounded,
                    size: 18,
                    color: isDark ? AppColors.gray350 : AppColors.gray600,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  IconData _categoryIcon(String category) {
    final lower = category.toLowerCase();
    if (lower.contains('electr')) return Icons.devices_outlined;
    if (lower.contains('wear') || lower.contains('fash')) {
      return Icons.shopping_bag_outlined;
    }
    if (lower.contains('home')) return Icons.home_outlined;
    if (lower.contains('book')) return Icons.menu_book_outlined;
    return Icons.label_outline_rounded;
  }

  Color _categoryBg(String category, bool isDark) {
    if (isDark) return AppColors.gray900;
    final lower = category.toLowerCase();
    if (lower.contains('wear') || lower.contains('fash')) {
      return AppColors.orange50;
    }
    return AppColors.blue75;
  }

  Color _categoryFg(String category) {
    final lower = category.toLowerCase();
    if (lower.contains('wear') || lower.contains('fash')) {
      return AppColors.orange700;
    }
    return AppColors.blue700;
  }
}
