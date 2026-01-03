import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'app.dart';
import 'core/database/database_helper.dart';
import 'features/tasks/data/repositories/task_repository.dart';
import 'features/wishlist/data/repositories/wishlist_repository.dart';
import 'features/grocery/data/repositories/grocery_repository.dart';
import 'features/tasks/presentation/providers/task_provider.dart';
import 'features/wishlist/presentation/providers/wishlist_provider.dart';
import 'features/grocery/presentation/providers/grocery_provider.dart';
import 'settings/presentation/providers/theme_provider.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // Initialize database
  final database = await DatabaseHelper.instance.database;
  
  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => ThemeProvider()),
        ChangeNotifierProvider(
          create: (_) => TaskProvider(TaskRepository(database)),
        ),
        ChangeNotifierProvider(
          create: (_) => WishlistProvider(WishlistRepository(database)),
        ),
        ChangeNotifierProvider(
          create: (_) => GroceryProvider(GroceryRepository(database)),
        ),
      ],
      child: const ProductivityApp(),
    ),
  );
}
