import 'package:flutter/material.dart';
import '../../features/finance/presentation/screens/expense_form_screen.dart';
import '../../features/finance/presentation/screens/finance_screen.dart';
import '../../features/grocery/presentation/screens/grocery_form_screen.dart';
import '../../features/home/presentation/screens/home_screen.dart';
import '../../features/splash/presentation/screens/splash_screen.dart';
import '../../features/sync/presentation/screens/sync_setup_screen.dart';
import '../../features/tasks/presentation/screens/task_form_screen.dart';
import '../../features/tasks/presentation/screens/tasks_list_screen.dart';
import '../../features/wishlist/presentation/screens/wishlist_form_screen.dart';
import '../../features/wishlist/presentation/screens/wishlist_list_screen.dart';
import '../../settings/presentation/screens/edit_profile_screen.dart';
import '../../settings/presentation/screens/settings_screen.dart';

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
  static const String editProfile = '/settings/edit-profile';
  static const String syncSetup = '/sync-setup';
  static const String finance = '/finance';
  static const String expenseForm = '/finance/form';

  static Route<dynamic> _animatedRoute(
    Widget page,
    RouteSettings settings, {
    bool slideUp = false,
  }) {
    return PageRouteBuilder(
      settings: settings,
      transitionDuration: Duration(milliseconds: slideUp ? 350 : 320),
      reverseTransitionDuration: const Duration(milliseconds: 260),
      pageBuilder: (context, animation, secondaryAnimation) => page,
      transitionsBuilder: (context, animation, secondaryAnimation, child) {
        final primaryCurved = CurvedAnimation(
          parent: animation,
          curve: Curves.easeOutQuart,
          reverseCurve: Curves.easeInCubic,
        );
        final secondaryCurved = CurvedAnimation(
          parent: secondaryAnimation,
          curve: Curves.easeOutQuart,
          reverseCurve: Curves.easeInCubic,
        );

        final enterOffset =
            slideUp ? const Offset(0, 0.14) : const Offset(0.18, 0);
        final exitParallax = Tween<Offset>(
          begin: Offset.zero,
          end: slideUp ? Offset.zero : const Offset(-0.06, 0),
        ).animate(secondaryCurved);

        return SlideTransition(
          position: exitParallax,
          child: FadeTransition(
            opacity: Tween<double>(begin: 0.0, end: 1.0).animate(
              CurvedAnimation(
                parent: animation,
                curve: const Interval(0.0, 0.75, curve: Curves.easeOut),
              ),
            ),
            child: SlideTransition(
              position: Tween<Offset>(
                begin: enterOffset,
                end: Offset.zero,
              ).animate(primaryCurved),
              child: ScaleTransition(
                scale: Tween<double>(
                  begin: slideUp ? 0.96 : 0.985,
                  end: 1.0,
                ).animate(primaryCurved),
                child: child,
              ),
            ),
          ),
        );
      },
    );
  }

  static Route generateRoute(RouteSettings settings) {
    switch (settings.name) {
      case splash:
        return _animatedRoute(const SplashScreen(), settings);
      case home:
        return _animatedRoute(const HomeScreen(), settings);
      case tasks:
        return _animatedRoute(const TasksListScreen(), settings);
      case taskForm:
        final args = settings.arguments as Map?;
        return _animatedRoute(
          TaskFormScreen(task: args?['task']),
          settings,
          slideUp: true,
        );
      case wishlist:
        return _animatedRoute(const WishlistListScreen(), settings);
      case wishlistForm:
        final args = settings.arguments as Map?;
        return _animatedRoute(
          WishlistFormScreen(item: args?['item']),
          settings,
          slideUp: true,
        );
      case grocery:
        return _animatedRoute(const GroceryFormScreen(), settings,
            slideUp: true);
      case groceryForm:
        final args = settings.arguments as Map?;
        return _animatedRoute(
          GroceryFormScreen(item: args?['item']),
          settings,
          slideUp: true,
        );
      case mySettings:
        return _animatedRoute(const SettingsScreen(), settings);
      case editProfile:
        return _animatedRoute(const EditProfileScreen(), settings);
      case syncSetup:
        return _animatedRoute(const SyncSetupScreen(), settings);
      case finance:
        return _animatedRoute(const FinanceScreen(), settings);
      case expenseForm:
        final args = settings.arguments as Map<String, dynamic>?;
        return _animatedRoute(
          ExpenseFormScreen(expense: args?['expense']),
          settings,
          slideUp: true,
        );
      default:
        return _animatedRoute(
          Scaffold(
            body: Center(
              child: Text('No route defined for ${settings.name}'),
            ),
          ),
          settings,
        );
    }
  }
}
