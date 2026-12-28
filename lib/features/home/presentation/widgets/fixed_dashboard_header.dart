import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/routes/app_routes.dart';
import '../../../../core/sync/services/sync_manager.dart';
import '../../../../settings/presentation/providers/profile_provider.dart';
import '../../../../shared/widgets/user_avatar.dart';

class FixedDashboardHeader extends StatelessWidget {
  final String? subtitle;
  final String? title;

  const FixedDashboardHeader({
    super.key,
    this.subtitle,
    this.title,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Consumer2<SyncManager, ProfileProvider>(
      builder: (context, syncManager, profileProvider, _) {
        final userName = profileProvider.fullName.trim().isNotEmpty
            ? profileProvider.fullName.trim()
            : (syncManager.userDisplayName?.trim() ?? '');

        final hasCustomTitle = title != null;
        final headerSubtitle = subtitle ?? 'Welcome back,';
        final headerTitle = hasCustomTitle
            ? title!
            : (userName.isNotEmpty ? userName : 'Productivity Manager');

        return Padding(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 16),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      headerSubtitle,
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                        color: isDark
                            ? AppColors.gray350
                            : AppColors.greetingText,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      headerTitle,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.w700,
                        color: isDark ? AppColors.gray50 : AppColors.gray850,
                        letterSpacing: -0.3,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              TapScale(
                pressedScale: 0.92,
                onTap: () {
                  Navigator.pushNamed(context, AppRoutes.mySettings);
                },
                child: const UserAvatar(size: 48),
              ),
            ],
          ),
        );
      },
    );
  }
}
