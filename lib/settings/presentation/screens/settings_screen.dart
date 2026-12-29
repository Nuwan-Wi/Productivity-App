import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/routes/app_routes.dart';
import '../../../core/sync/services/sync_manager.dart';
import '../../../features/finance/presentation/providers/finance_provider.dart';
import '../../../features/grocery/presentation/providers/grocery_provider.dart';
import '../../../features/sync/presentation/screens/sync_setup_screen.dart';
import '../../../features/tasks/presentation/providers/task_provider.dart';
import '../../../features/wishlist/presentation/providers/wishlist_provider.dart';
import '../../../shared/widgets/app_animations.dart';
import '../../../shared/widgets/app_screen_background.dart';
import '../../../shared/widgets/form_widgets.dart';
import '../../../shared/widgets/user_avatar.dart';
import '../providers/theme_provider.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  static const String appVersion = '2.0.0';

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: AppScreenBackground(
        child: SafeArea(
          child: Column(
            children: [
              const FormTopHeader(title: 'Settings'),
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(20, 4, 20, 32),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Sync Status Hero Card
                      const StaggeredFadeSlide(
                        index: 0,
                        child: _SyncHeroCard(),
                      ),
                      const SizedBox(height: 24),

                      // Your Profile
                      const StaggeredFadeSlide(
                        index: 1,
                        child: _SettingsSectionLabel('Your Profile'),
                      ),
                      StaggeredFadeSlide(
                        index: 1,
                        child: _SettingsCard(
                          child: _SettingsRow(
                            leading: const Hero(
                              tag: 'settings-profile-avatar',
                              child: UserAvatar(size: 40, borderWidth: 1.2),
                            ),
                            title: 'Edit Profile',
                            subtitle: 'Edit your personal data',
                            onTap: () => Navigator.pushNamed(
                              context,
                              AppRoutes.editProfile,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 20),

                      // Cloud Sync
                      const _SettingsSectionLabel('Cloud Sync'),
                      Consumer<SyncManager>(
                        builder: (context, syncManager, _) {
                          if (!syncManager.isSignedIn) {
                            return _SettingsCard(
                              child: _SettingsRow(
                                leading: Icon(
                                  Icons.cloud_upload_outlined,
                                  size: 24,
                                  color: isDark
                                      ? AppColors.gray300
                                      : AppColors.gray700,
                                ),
                                title: 'Enable Google Drive Sync',
                                subtitle: 'Backup your data to Google Drive',
                                onTap: () => _openSyncSetup(context),
                              ),
                            );
                          }

                          return _SettingsCard(
                            child: Column(
                              children: [
                                _SettingsRow(
                                  leading: syncManager.isSyncing
                                      ? const SizedBox(
                                          width: 22,
                                          height: 22,
                                          child: CircularProgressIndicator(
                                            strokeWidth: 2,
                                            color: AppColors.indigo,
                                          ),
                                        )
                                      : const Icon(
                                          Icons.sync_rounded,
                                          size: 24,
                                          color: AppColors.indigo,
                                        ),
                                  title: 'Sync Now',
                                  subtitle: syncManager.isSyncing
                                      ? 'Syncing...'
                                      : 'Manually sync your data',
                                  onTap: syncManager.isSyncing
                                      ? null
                                      : () => syncManager.syncNow(),
                                ),
                                Divider(
                                  height: 1,
                                  color: isDark
                                      ? AppColors.gray700
                                      : AppColors.gray100,
                                ),
                                _SettingsRow(
                                  leading: const Icon(
                                    Icons.delete_outline_rounded,
                                    size: 24,
                                    color: AppColors.red500,
                                  ),
                                  title: 'Clear Cloud Data',
                                  subtitle:
                                      'Delete synced data from Google Drive',
                                  onTap: () => _confirmClearCloudData(context),
                                ),
                                Divider(
                                  height: 1,
                                  color: isDark
                                      ? AppColors.gray700
                                      : AppColors.gray100,
                                ),
                                _SettingsRow(
                                  leading: const Icon(
                                    Icons.logout_rounded,
                                    size: 24,
                                    color: AppColors.red500,
                                  ),
                                  title: 'Sign Out',
                                  subtitle: 'Disconnect Google Drive sync',
                                  onTap: () => syncManager.signOut(),
                                ),
                              ],
                            ),
                          );
                        },
                      ),
                      const SizedBox(height: 20),

                      // Appearance
                      const _SettingsSectionLabel('Appearance'),
                      Consumer<ThemeProvider>(
                        builder: (context, themeProvider, _) {
                          return _SettingsCard(
                            child: Column(
                              children: [
                                Padding(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 16,
                                    vertical: 12,
                                  ),
                                  child: Row(
                                    children: [
                                      AnimatedSwitcher(
                                        duration:
                                            const Duration(milliseconds: 220),
                                        transitionBuilder: (child, anim) =>
                                            RotationTransition(
                                          turns: Tween<double>(
                                                  begin: 0.75, end: 1.0)
                                              .animate(anim),
                                          child: FadeTransition(
                                              opacity: anim, child: child),
                                        ),
                                        child: Icon(
                                          themeProvider.isDarkMode
                                              ? Icons.dark_mode_outlined
                                              : Icons.light_mode_outlined,
                                          key: ValueKey(
                                              themeProvider.isDarkMode),
                                          size: 24,
                                          color: isDark
                                              ? AppColors.gray300
                                              : AppColors.gray700,
                                        ),
                                      ),
                                      const SizedBox(width: 14),
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              'Dark Mode',
                                              style: TextStyle(
                                                fontSize: 15,
                                                fontWeight: FontWeight.w700,
                                                color: isDark
                                                    ? AppColors.gray50
                                                    : AppColors.gray850,
                                              ),
                                            ),
                                            const SizedBox(height: 2),
                                            Text(
                                              'Toggle dark/light theme',
                                              style: TextStyle(
                                                fontSize: 12,
                                                color: isDark
                                                    ? AppColors.gray400
                                                    : AppColors.gray500,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                      Switch(
                                        value: themeProvider.isDarkMode,
                                        activeThumbColor: AppColors.indigo,
                                        onChanged: (_) =>
                                            themeProvider.toggleTheme(),
                                      ),
                                    ],
                                  ),
                                ),
                                Divider(
                                  height: 1,
                                  color: isDark
                                      ? AppColors.gray700
                                      : AppColors.gray100,
                                ),
                                _SettingsRow(
                                  leading: Icon(
                                    Icons.palette_outlined,
                                    size: 24,
                                    color: isDark
                                        ? AppColors.gray300
                                        : AppColors.gray700,
                                  ),
                                  title: 'Theme Mode',
                                  subtitle:
                                      _themeModeLabel(themeProvider.themeMode),
                                  onTap: () =>
                                      _showThemeDialog(context, themeProvider),
                                ),
                              ],
                            ),
                          );
                        },
                      ),
                      const SizedBox(height: 20),

                      // Data
                      const _SettingsSectionLabel('Data'),
                      _SettingsCard(
                        child: _SettingsRow(
                          leading: Icon(
                            Icons.refresh_rounded,
                            size: 24,
                            color: isDark
                                ? AppColors.gray300
                                : AppColors.gray700,
                          ),
                          title: 'Refresh All Data',
                          subtitle:
                              'Reload all tasks, wishlist, and grocery items',
                          onTap: () => _refreshAllData(context),
                        ),
                      ),
                      const SizedBox(height: 20),

                      // About
                      const _SettingsSectionLabel('About'),
                      _SettingsCard(
                        child: _SettingsRow(
                          leading: Icon(
                            Icons.info_outline_rounded,
                            size: 24,
                            color: isDark
                                ? AppColors.gray300
                                : AppColors.gray700,
                          ),
                          title: 'App Version',
                          subtitle: appVersion,
                          showChevron: false,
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

  void _openSyncSetup(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const SyncSetupScreen()),
    );
  }

  Future<void> _confirmClearCloudData(BuildContext context) async {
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
            style: TextButton.styleFrom(foregroundColor: AppColors.red500),
            child: const Text('Clear'),
          ),
        ],
      ),
    );

    if (confirmed == true && context.mounted) {
      await context.read<SyncManager>().deleteCloudData();
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Cloud data cleared. Sync again to upload.'),
          ),
        );
      }
    }
  }

  Future<void> _refreshAllData(BuildContext context) async {
    await Future.wait([
      context.read<TaskProvider>().loadTasks(),
      context.read<WishlistProvider>().loadItems(),
      context.read<GroceryProvider>().loadItems(),
      context.read<FinanceProvider>().loadExpenses(),
    ]);
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('All data refreshed!')),
      );
    }
  }

  String _themeModeLabel(ThemeMode mode) {
    switch (mode) {
      case ThemeMode.light:
        return 'Light';
      case ThemeMode.dark:
        return 'Dark';
      case ThemeMode.system:
        return 'System Default';
    }
  }

  void _showThemeDialog(BuildContext context, ThemeProvider themeProvider) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Choose Theme'),
        content: RadioGroup<ThemeMode>(
          groupValue: themeProvider.themeMode,
          onChanged: (value) {
            if (value != null) {
              themeProvider.setThemeMode(value);
              Navigator.pop(context);
            }
          },
          child: const Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              RadioListTile<ThemeMode>(
                title: Text('Light'),
                value: ThemeMode.light,
              ),
              RadioListTile<ThemeMode>(
                title: Text('Dark'),
                value: ThemeMode.dark,
              ),
              RadioListTile<ThemeMode>(
                title: Text('System Default'),
                value: ThemeMode.system,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SyncHeroCard extends StatelessWidget {
  const _SyncHeroCard();

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Consumer<SyncManager>(
      builder: (context, syncManager, _) {
        final signedIn = syncManager.isSignedIn;
        final lastSyncStr = syncManager.lastSyncTime != null
            ? 'Last synced: ${DateFormat('MMM d, h:mm a').format(syncManager.lastSyncTime!)}'
            : 'Connected to Google Drive';

        return Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: isDark
                  ? [const Color(0xFF1E2235), const Color(0xFF252940)]
                  : [AppColors.indigoBg, const Color(0xFFE7E8F5)],
            ),
            borderRadius: BorderRadius.circular(18),
            border: Border.all(
              color: isDark ? AppColors.gray700 : AppColors.gray175,
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: isDark ? 0.25 : 0.06),
                blurRadius: 16,
                offset: const Offset(0, 6),
              ),
            ],
          ),
          child: Column(
            children: [
              Container(
                width: 56,
                height: 56,
                decoration: BoxDecoration(
                  color: signedIn ? AppColors.green100 : AppColors.red100,
                  shape: BoxShape.circle,
                ),
                alignment: Alignment.center,
                child: Icon(
                  signedIn
                      ? Icons.cloud_done_outlined
                      : Icons.cloud_off_rounded,
                  size: 28,
                  color: signedIn ? AppColors.green700 : AppColors.red900,
                ),
              ),
              const SizedBox(height: 14),
              Text(
                signedIn ? 'Sync is enabled' : 'Sync is not enabled',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                  color: isDark ? AppColors.gray50 : AppColors.gray850,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                signedIn
                    ? lastSyncStr
                    : 'Enable cloud synchronization to backup your tasks, finances, and data across devices.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 13,
                  height: 1.4,
                  color: isDark ? AppColors.gray350 : AppColors.gray600,
                ),
              ),
              const SizedBox(height: 18),
              ElevatedButton.icon(
                onPressed: syncManager.isSyncing
                    ? null
                    : () {
                        if (signedIn) {
                          syncManager.syncNow();
                        } else {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => const SyncSetupScreen(),
                            ),
                          );
                        }
                      },
                icon: syncManager.isSyncing
                    ? const SizedBox(
                        width: 16,
                        height: 16,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: AppColors.white,
                        ),
                      )
                    : const Icon(Icons.sync_rounded, size: 18),
                label: Text(
                  signedIn
                      ? (syncManager.isSyncing ? 'Syncing...' : 'Sync Now')
                      : 'Enable Sync',
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.indigo,
                  foregroundColor: AppColors.white,
                  elevation: 0,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 24,
                    vertical: 12,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(24),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _SettingsSectionLabel extends StatelessWidget {
  final String text;

  const _SettingsSectionLabel(this.text);

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Padding(
      padding: const EdgeInsets.only(bottom: 10, left: 2),
      child: Text(
        text,
        style: TextStyle(
          fontSize: 13,
          fontWeight: FontWeight.w700,
          color: isDark ? AppColors.gray300 : AppColors.gray700,
        ),
      ),
    );
  }
}

class _SettingsCard extends StatelessWidget {
  final Widget child;

  const _SettingsCard({required this.child});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: isDark ? AppColors.gray875 : AppColors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: isDark ? AppColors.gray700 : AppColors.gray175,
        ),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(14),
        child: child,
      ),
    );
  }
}

class _SettingsRow extends StatelessWidget {
  final Widget leading;
  final String title;
  final String subtitle;
  final VoidCallback? onTap;
  final bool showChevron;

  const _SettingsRow({
    required this.leading,
    required this.title,
    required this.subtitle,
    this.onTap,
    this.showChevron = true,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        child: Row(
          children: [
            leading,
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                      color: isDark ? AppColors.gray50 : AppColors.gray850,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    style: TextStyle(
                      fontSize: 12,
                      color: isDark ? AppColors.gray400 : AppColors.gray500,
                    ),
                  ),
                ],
              ),
            ),
            if (showChevron) ...[
              const SizedBox(width: 8),
              Icon(
                Icons.chevron_right_rounded,
                size: 20,
                color: isDark ? AppColors.gray400 : AppColors.gray500,
              ),
            ],
          ],
        ),
      ),
    );
  }
}
