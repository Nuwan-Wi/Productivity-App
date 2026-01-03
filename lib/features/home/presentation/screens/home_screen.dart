import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../tasks/presentation/screens/tasks_list_screen.dart';
import '../../../wishlist/presentation/screens/wishlist_list_screen.dart';
import '../../../grocery/presentation/screens/grocery_list_screen.dart';
import '../../../tasks/presentation/providers/task_provider.dart';
import '../../../wishlist/presentation/providers/wishlist_provider.dart';
import '../../../grocery/presentation/providers/grocery_provider.dart';
import '../../../../core/routes/app_routes.dart';
import '../widgets/dashboard_card.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _selectedIndex = 0;

  final List<Widget> _screens = const [
    _DashboardTab(),
    TasksListScreen(),
    WishlistListScreen(),
    GroceryListScreen(),
  ];

  @override
  void initState() {
    super.initState();
    _loadAllData();
  }

  void _loadAllData() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<TaskProvider>().loadTasks();
      context.read<WishlistProvider>().loadItems();
      context.read<GroceryProvider>().loadItems();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _screens[_selectedIndex],
      bottomNavigationBar: NavigationBar(
        selectedIndex: _selectedIndex,
        onDestinationSelected: (index) {
          setState(() {
            _selectedIndex = index;
          });
        },
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.dashboard_outlined),
            selectedIcon: Icon(Icons.dashboard),
            label: 'Dashboard',
          ),
          NavigationDestination(
            icon: Icon(Icons.task_outlined),
            selectedIcon: Icon(Icons.task),
            label: 'Tasks',
          ),
          NavigationDestination(
            icon: Icon(Icons.favorite_outline),
            selectedIcon: Icon(Icons.favorite),
            label: 'Wishlist',
          ),
          NavigationDestination(
            icon: Icon(Icons.shopping_cart_outlined),
            selectedIcon: Icon(Icons.shopping_cart),
            label: 'Grocery',
          ),
        ],
      ),
    );
  }
}

class _DashboardTab extends StatelessWidget {
  const _DashboardTab();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Productivity Dashboard'),
        actions: [
          IconButton(
            icon: const Icon(Icons.settings),
            onPressed: () {
              Navigator.pushNamed(context, AppRoutes.mySettings);
            },
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () async {
          await Future.wait([
            context.read<TaskProvider>().loadTasks(),
            context.read<WishlistProvider>().loadItems(),
            context.read<GroceryProvider>().loadItems(),
          ]);
        },
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Welcome back!',
                style: Theme.of(context).textTheme.headlineSmall,
              ),
              const SizedBox(height: 8),
              Text(
                'Here\'s an overview of your productivity',
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: Colors.grey[600],
                    ),
              ),
              const SizedBox(height: 24),
              Consumer3<TaskProvider, WishlistProvider, GroceryProvider>(
                builder: (context, taskProvider, wishlistProvider,
                    groceryProvider, _) {
                  return Column(
                    children: [
                      DashboardCard(
                        title: 'Tasks',
                        icon: Icons.task_alt,
                        color: Colors.blue,
                        totalCount: taskProvider.totalTasks,
                        completedCount: taskProvider.completedTasks,
                        pendingCount: taskProvider.pendingTasks,
                        onTap: () {
                          // Switch to tasks tab
                          final homeState =
                              context.findAncestorStateOfType<_HomeScreenState>();
                          homeState?.setState(() {
                            homeState._selectedIndex = 1;
                          });
                        },
                      ),
                      const SizedBox(height: 16),
                      DashboardCard(
                        title: 'Wishlist',
                        icon: Icons.favorite,
                        color: Colors.pink,
                        totalCount: wishlistProvider.totalItems,
                        completedCount: wishlistProvider.purchasedItems,
                        pendingCount: wishlistProvider.pendingItems,
                        subtitle: wishlistProvider.totalPrice > 0
                            ? 'Total: \$${wishlistProvider.totalPrice.toStringAsFixed(2)}'
                            : null,
                        onTap: () {
                          final homeState =
                              context.findAncestorStateOfType<_HomeScreenState>();
                          homeState?.setState(() {
                            homeState._selectedIndex = 2;
                          });
                        },
                      ),
                      const SizedBox(height: 16),
                      DashboardCard(
                        title: 'Grocery',
                        icon: Icons.shopping_cart,
                        color: Colors.green,
                        totalCount: groceryProvider.totalItems,
                        completedCount: groceryProvider.purchasedItems,
                        pendingCount: groceryProvider.pendingItems,
                        subtitle: groceryProvider.inCartItems > 0
                            ? '${groceryProvider.inCartItems} in cart'
                            : null,
                        onTap: () {
                          final homeState =
                              context.findAncestorStateOfType<_HomeScreenState>();
                          homeState?.setState(() {
                            homeState._selectedIndex = 3;
                          });
                        },
                      ),
                    ],
                  );
                },
              ),
              const SizedBox(height: 24),
              Text(
                'Quick Actions',
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: _QuickActionCard(
                      icon: Icons.add_task,
                      label: 'Add Task',
                      color: Colors.blue,
                      onTap: () {
                        Navigator.pushNamed(context, AppRoutes.taskForm);
                      },
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _QuickActionCard(
                      icon: Icons.add_shopping_cart,
                      label: 'Add Grocery',
                      color: Colors.green,
                      onTap: () {
                        Navigator.pushNamed(context, AppRoutes.groceryForm);
                      },
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _QuickActionCard extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;

  const _QuickActionCard({
    required this.icon,
    required this.label,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            children: [
              Icon(icon, size: 32, color: color),
              const SizedBox(height: 8),
              Text(
                label,
                textAlign: TextAlign.center,
                style: const TextStyle(fontWeight: FontWeight.w600),
              ),
            ],
          ),
        ),
      ),
    );
  }
}