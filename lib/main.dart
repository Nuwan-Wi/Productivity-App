import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'app.dart';
import 'core/database/database_helper.dart';
import 'core/sync/services/google_drive_service.dart';
import 'core/sync/services/sync_manager.dart';
import 'features/tasks/data/repositories/task_repository.dart';
import 'features/wishlist/data/repositories/wishlist_repository.dart';
import 'features/grocery/data/repositories/grocery_repository.dart';
import 'features/tasks/presentation/providers/task_provider.dart';
import 'features/wishlist/presentation/providers/wishlist_provider.dart';
import 'features/grocery/presentation/providers/grocery_provider.dart';
import 'settings/presentation/providers/theme_provider.dart';
import 'settings/presentation/providers/profile_provider.dart';
import 'features/finance/data/repositories/expense_repository.dart';
import 'features/finance/presentation/providers/finance_provider.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // Initialize database
  final database = await DatabaseHelper.instance.database;
  
  // Initialize Google Drive Service
  final driveService = GoogleDriveService();
  
  // Initialize Sync Manager
  final syncManager = SyncManager(driveService, database);
  
  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => ThemeProvider()),
        ChangeNotifierProvider(create: (_) => ProfileProvider()),
        ChangeNotifierProvider(create: (_) => syncManager),
        ChangeNotifierProvider(
          create: (_) => TaskProvider(TaskRepository(database)),
        ),
        ChangeNotifierProvider(
          create: (_) => WishlistProvider(WishlistRepository(database)),
        ),
        ChangeNotifierProvider(
          create: (_) => GroceryProvider(GroceryRepository(database)),
        ),
        ChangeNotifierProvider(
          create: (_) => FinanceProvider(ExpenseRepository(database)),
        ),
      ],
      child: Builder(
        builder: (context) {
          // Set up sync callback to reload all providers after sync
          syncManager.onSyncCompleted = () {
            context.read<TaskProvider>().loadTasks();
            context.read<WishlistProvider>().loadItems();
            context.read<GroceryProvider>().loadItems();
            context.read<FinanceProvider>().loadExpenses();
          };

          // Save Google account details into ProfileProvider whenever Google Sign-In succeeds
          syncManager.onGoogleSignedIn = ({displayName, email, photoUrl}) {
            context.read<ProfileProvider>().saveFromGoogleAccount(
                  displayName: displayName,
                  email: email,
                  photoUrl: photoUrl,
                );
          };
          
          return const ProductivityApp();
        },
      ),
    ),
  );
}