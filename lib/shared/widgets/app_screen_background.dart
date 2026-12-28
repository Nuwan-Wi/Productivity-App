import 'package:flutter/material.dart';
import '../../core/constants/app_colors.dart';

/// Shared background wrapper matching the Figma pastel mesh backdrop (`#F9FAFB` + 10% mesh).
class AppScreenBackground extends StatelessWidget {
  final Widget child;

  const AppScreenBackground({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      color: isDark ? AppColors.gray950 : AppColors.gray50,
      child: Stack(
        fit: StackFit.expand,
        children: [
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
          child,
        ],
      ),
    );
  }
}

/// Shared floating `+` action button positioned above the floating pill bottom nav.
class AppFloatingAddButton extends StatelessWidget {
  final VoidCallback onPressed;

  const AppFloatingAddButton({super.key, required this.onPressed});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 84),
      child: SizedBox(
        width: 56,
        height: 56,
        child: Material(
          color: AppColors.indigo,
          borderRadius: BorderRadius.circular(16),
          elevation: 6,
          shadowColor: AppColors.indigoDark.withValues(alpha: 0.45),
          child: InkWell(
            onTap: onPressed,
            borderRadius: BorderRadius.circular(16),
            child: const Icon(
              Icons.add_rounded,
              color: AppColors.white,
              size: 28,
            ),
          ),
        ),
      ),
    );
  }
}
