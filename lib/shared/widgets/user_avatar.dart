import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../../core/constants/app_colors.dart';
import '../../core/sync/services/sync_manager.dart';
import '../../settings/presentation/providers/profile_provider.dart';

/// Displays the user's Google profile picture when signed in,
/// or a clean circular user icon when not signed in.
class UserAvatar extends StatelessWidget {
  final double size;
  final double borderWidth;

  const UserAvatar({
    super.key,
    this.size = 48,
    this.borderWidth = 1.5,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Consumer2<SyncManager, ProfileProvider>(
      builder: (context, syncManager, profile, _) {
        final photoUrl = (syncManager.userPhotoUrl?.trim().isNotEmpty ?? false)
            ? syncManager.userPhotoUrl!
            : profile.photoUrl;

        final hasPhoto = photoUrl.trim().isNotEmpty;

        return AnimatedContainer(
          duration: const Duration(milliseconds: 220),
          width: size,
          height: size,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: isDark ? const Color(0xFF1F2940) : AppColors.blue100,
            border: Border.all(
              color: isDark ? AppColors.gray700 : AppColors.gray175,
              width: borderWidth,
            ),
          ),
          child: ClipOval(
            child: hasPhoto
                ? Image.network(
                    photoUrl,
                    width: size,
                    height: size,
                    fit: BoxFit.cover,
                    errorBuilder: (_, _, _) => _fallbackIcon(isDark),
                  )
                : _fallbackIcon(isDark),
          ),
        );
      },
    );
  }

  Widget _fallbackIcon(bool isDark) {
    return Center(
      child: Icon(
        Icons.person_rounded,
        size: size * 0.54,
        color: isDark ? AppColors.blue300 : AppColors.indigo,
      ),
    );
  }
}

/// Reusable animated checkbox with pop-scale and check morph micro-animation.
class AnimatedCheckBox extends StatelessWidget {
  final bool checked;
  final Color activeColor;
  final Color? inactiveBorderColor;
  final VoidCallback onTap;

  const AnimatedCheckBox({
    super.key,
    required this.checked,
    required this.activeColor,
    this.inactiveBorderColor,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        HapticFeedback.lightImpact();
        onTap();
      },
      behavior: HitTestBehavior.opaque,
      child: AnimatedScale(
        scale: checked ? 1.0 : 0.96,
        duration: const Duration(milliseconds: 180),
        curve: Curves.easeOutBack,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          curve: Curves.easeOutCubic,
          width: 22,
          height: 22,
          decoration: BoxDecoration(
            color: checked ? activeColor : Colors.transparent,
            borderRadius: BorderRadius.circular(6),
            border: Border.all(
              color: checked
                  ? activeColor
                  : (inactiveBorderColor ?? AppColors.gray400),
              width: 1.7,
            ),
          ),
          child: AnimatedSwitcher(
            duration: const Duration(milliseconds: 180),
            transitionBuilder: (child, anim) => ScaleTransition(
              scale: CurvedAnimation(parent: anim, curve: Curves.easeOutBack),
              child: child,
            ),
            child: checked
                ? const Icon(
                    Icons.check_rounded,
                    key: ValueKey('checked'),
                    size: 15,
                    color: AppColors.white,
                  )
                : const SizedBox.shrink(key: ValueKey('unchecked')),
          ),
        ),
      ),
    );
  }
}

/// Tactile press-scale wrapper for cards, quick actions, and pills.
class TapScale extends StatefulWidget {
  final Widget child;
  final VoidCallback? onTap;
  final double pressedScale;

  const TapScale({
    super.key,
    required this.child,
    this.onTap,
    this.pressedScale = 0.96,
  });

  @override
  State<TapScale> createState() => _TapScaleState();
}

class _TapScaleState extends State<TapScale> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: widget.onTap == null ? null : (_) => setState(() => _pressed = true),
      onTapUp: widget.onTap == null ? null : (_) => setState(() => _pressed = false),
      onTapCancel: widget.onTap == null ? null : () => setState(() => _pressed = false),
      onTap: widget.onTap == null
          ? null
          : () {
              HapticFeedback.selectionClick();
              widget.onTap!();
            },
      child: AnimatedScale(
        scale: _pressed ? widget.pressedScale : 1.0,
        duration: const Duration(milliseconds: 120),
        curve: Curves.easeOutCubic,
        child: widget.child,
      ),
    );
  }
}
