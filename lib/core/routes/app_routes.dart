import 'package:flutter/material.dart';
import '../../features/grocery/presentation/screens/grocery_form_screen.dart';
import '../../features/home/presentation/screens/home_screen.dart';
import '../../features/splash/presentation/screens/splash_screen.dart';
import '../../features/tasks/presentation/screens/tasks_list_screen.dart';
import '../../features/tasks/presentation/screens/task_form_screen.dart';
import '../../features/wishlist/presentation/screens/wishlist_list_screen.dart';
import '../../features/wishlist/presentation/screens/wishlist_form_screen.dart';
import '../../settings/presentation/screens/settings_screen.dart';
import '../../features/sync/presentation/screens/sync_setup_screen.dart';
import '../../features/finance/presentation/screens/finance_screen.dart';
import '../../features/finance/presentation/screens/expense_form_screen.dart';

class AppRoutes {
  static const String splash = '/splash';
  static const String home = '/';
  static const String tasks = '/tasks';
  static const String taskForm = '/tasks/form';
  static const String wishlist = '/wishlist';
  static const String wishlistForm = '/wishlist/form';
  static const String grocery = '/grocery';
  static const String groceryForm = '/grocery/form';
  static const String mySettings = '/settings';
  static const String syncSetup = '/sync-setup';
  static const String finance = '/finance';
  static const String expenseForm = '/finance/form';

  static Route generateRoute(RouteSettings settings) {
    switch (settings.name) {
      case splash:
        return MaterialPageRoute(builder: (_) => const SplashScreen());
      case home:
        return MaterialPageRoute(builder: (_) => const HomeScreen());
      case tasks:
        return MaterialPageRoute(builder: (_) => const TasksListScreen());
      case taskForm:
        final args = settings.arguments as Map?;
        return MaterialPageRoute(
          builder: (_) => TaskFormScreen(task: args?['task']),
        );
      case wishlist:
        return MaterialPageRoute(builder: (_) => const WishlistListScreen());
      case wishlistForm:
        final args = settings.arguments as Map?;
        return MaterialPageRoute(
          builder: (_) => WishlistFormScreen(item: args?['item']),
        );
      case grocery:
        return MaterialPageRoute(builder: (_) => const GroceryFormScreen());
      case groceryForm:
        final args = settings.arguments as Map?;
        return MaterialPageRoute(
          builder: (_) => GroceryFormScreen(item: args?['item']),
        );
      case mySettings:
        return MaterialPageRoute(builder: (_) => const SettingsScreen());
      case syncSetup:
        return MaterialPageRoute(builder: (_) => const SyncSetupScreen());
      case finance:
        return MaterialPageRoute(builder: (_) => const FinanceScreen());
      
      case expenseForm:
        final args = settings.arguments as Map<String, dynamic>?;
        return MaterialPageRoute(
          builder: (_) => ExpenseFormScreen(expense: args?['expense']),
        );
      default:
        return MaterialPageRoute(
          builder: (_) => Scaffold(
            body: Center(
              child: Text('No route defined for ${settings.name}'),
            ),
          ),
        );
    }
  }
}