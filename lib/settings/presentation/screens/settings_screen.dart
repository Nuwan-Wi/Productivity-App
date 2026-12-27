import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../features/grocery/presentation/providers/grocery_provider.dart';
import '../../../features/tasks/presentation/providers/task_provider.dart';
import '../../../features/wishlist/presentation/providers/wishlist_provider.dart';
import '../providers/theme_provider.dart';
import '../../../core/sync/services/sync_manager.dart';
import '../../../features/sync/presentation/screens/sync_setup_screen.dart';
import '../../../features/sync/presentation/widgets/sync_status_widget.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Settings'),
      ),
      body: ListView(
        children: [
          // Sync Status Widget
          const SyncStatusWidget(),
          
          const _SectionHeader(title: 'Cloud Sync'),
          Consumer<SyncManager>(
            builder: (context, syncManager, _) {
              if (!syncManager.isSignedIn) {
                return ListTile(
                  leading: const Icon(Icons.cloud_upload),
                  title: const Text('Enable Google Drive Sync'),
                  subtitle: const Text('Backup your data to Google Drive'),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const SyncSetupScreen(),
                      ),
                    );
                  },
                );
              }

              return Column(
                children: [
                  ListTile(
                    leading: const Icon(Icons.sync),
                    title: const Text('Sync Now'),
                    subtitle: Text(
                      syncManager.isSyncing
                          ? 'Syncing...'
                          : 'Manually sync your data',
                    ),
                    trailing: syncManager.isSyncing
                        ? const SizedBox(
                            width: 24,
                            height: 24,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Icon(Icons.cloud_sync),
                    enabled: !syncManager.isSyncing,
                    onTap: () => syncManager.syncNow(),
                  ),
                  // Add to your SettingsScreen
                  ListTile(
                    leading: const Icon(Icons.delete_forever, color: Colors.red),
                    title: const Text('Clear Cloud Data'),
                    subtitle: const Text('Delete synced data from Google Drive'),
                    onTap: () async {
                      final confirmed = await showDialog<bool>(
                        context: context,
                        builder: (context) => AlertDialog(
                          title: const Text('Clear Cloud Data?'),
                          content: const Text(
                            'This will delete your synced data from Google Drive. '
                            'Local data will remain safe. Next sync will upload fresh data.',
                          ),
                          actions: [
                            TextButton(
                              onPressed: () => Navigator.pop(context, false),
                              child: const Text('Cancel'),
                            ),
                            TextButton(
                              onPressed: () => Navigator.pop(context, true),
                              style: TextButton.styleFrom(foregroundColor: Colors.red),
                              child: const Text('Clear'),
                            ),
                          ],
                        ),
                      );
                      
                      if (confirmed == true && context.mounted) {
                        final syncManager = context.read<SyncManager>();
                        await context.read<SyncManager>().deleteCloudData();

                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('Cloud data cleared. Sync again to upload.')),
                        );
                      }
                    },
                  )
                ],
              );
            },
          ),
          
          const Divider(),
          const _SectionHeader(title: 'Appearance'),
          Consumer<ThemeProvider>(
            builder: (context, themeProvider, _) {
              return SwitchListTile(
                title: const Text('Dark Mode'),
                subtitle: const Text('Toggle dark/light theme'),
                secondary: Icon(
                  themeProvider.isDarkMode
                      ? Icons.dark_mode
                      : Icons.light_mode,
                ),
                value: themeProvider.isDarkMode,
                onChanged: (value) {
                  themeProvider.toggleTheme();
                },
              );
            },
          ),
          Consumer<ThemeProvider>(
            builder: (context, themeProvider, _) {
              return ListTile(
                leading: const Icon(Icons.palette),
                title: const Text('Theme Mode'),
                subtitle: Text(_getThemeModeText(themeProvider.themeMode)),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => _showThemeDialog(context, themeProvider),
              );
            },
          ),
          const Divider(),
          const _SectionHeader(title: 'About'),
          const ListTile(
            leading: Icon(Icons.info),
            title: Text('App Version'),
            subtitle: Text('1.0.0'),
          ),          
          const Divider(),
          const _SectionHeader(title: 'Data'),
          ListTile(
            leading: const Icon(Icons.refresh),
            title: const Text('Refresh All Data'),
            subtitle: const Text('Reload all tasks, wishlist, and grocery items'),
            onTap: () => _refreshAllData(context),
          ),
          const Divider(),
          const SizedBox(height: 16),
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Text(
              'Productivity App\n© 2025 All Rights Reserved',
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: Colors.grey[600],
                  ),
            ),
          ),
        ],
      ),
    );
  }

  String _getThemeModeText(ThemeMode mode) {
    switch (mode) {
      case ThemeMode.light:
        return 'Light';
      case ThemeMode.dark:
        return 'Dark';
      case ThemeMode.system:
        return 'System Default';
    }
  }

  void _showThemeDialog(BuildContext context, ThemeProvider provider) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Choose Theme'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            RadioListTile<ThemeMode>(
              title: const Text('Light'),
              value: ThemeMode.light,
              groupValue: provider.themeMode,
              onChanged: (value) {
                if (value != null) {
                  provider.setThemeMode(value);
                  Navigator.pop(context);
                }
              },
            ),
            RadioListTile<ThemeMode>(
              title: const Text('Dark'),
              value: ThemeMode.dark,
              groupValue: provider.themeMode,
              onChanged: (value) {
                if (value != null) {
                  provider.setThemeMode(value);
                  Navigator.pop(context);
                }
              },
            ),
            RadioListTile<ThemeMode>(
              title: const Text('System Default'),
              value: ThemeMode.system,
              groupValue: provider.themeMode,
              onChanged: (value) {
                if (value != null) {
                  provider.setThemeMode(value);
                  Navigator.pop(context);
                }
              },
            ),
          ],
        ),
      ),
    );
  }

  void _confirmSignOut(BuildContext context, SyncManager syncManager) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Disable Sync?'),
        content: const Text(
          'This will sign you out from Google Drive. Your local data will remain safe, but won\'t sync until you sign in again.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () async {
              await syncManager.signOut();
              if (context.mounted) {
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Sync disabled')),
                );
              }
            },
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text('Sign Out'),
          ),
        ],
      ),
    );
  }

  void _refreshAllData(BuildContext context) async {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Refreshing all data...')),
    );

    await Future.wait([
      context.read<TaskProvider>().loadTasks(),
      context.read<WishlistProvider>().loadItems(),
      context.read<GroceryProvider>().loadItems(),
    ]);

    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('All data refreshed!')),
      );
    }
  }
}

class _SectionHeader extends StatelessWidget {
  final String title;

  const _SectionHeader({required this.title});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
      child: Text(
        title,
        style: Theme.of(context).textTheme.titleMedium?.copyWith(
              color: Theme.of(context).primaryColor,
              fontWeight: FontWeight.bold,
            ),
      ),
    );
  }
}