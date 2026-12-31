import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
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

/// Shared floating `+` action button with spring entrance and tactile press bounce.
class AppFloatingAddButton extends StatefulWidget {
  final VoidCallback onPressed;

  const AppFloatingAddButton({super.key, required this.onPressed});

  @override
  State<AppFloatingAddButton> createState() => _AppFloatingAddButtonState();
}

class _AppFloatingAddButtonState extends State<AppFloatingAddButton>
    with SingleTickerProviderStateMixin {
  bool _pressed = false;
  late final AnimationController _appearController;
  late final Animation<double> _appearScale;

  @override
  void initState() {
    super.initState();
    _appearController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 380),
    );
    _appearScale = CurvedAnimation(
      parent: _appearController,
      curve: Curves.easeOutBack,
    );
    _appearController.forward();
  }

  @override
  void dispose() {
    _appearController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.of(context).padding.bottom;
    return Padding(
      padding: EdgeInsets.only(bottom: 92 + bottomInset, right: 2),
      child: ScaleTransition(
        scale: _appearScale,
        child: GestureDetector(
          onTapDown: (_) => setState(() => _pressed = true),
          onTapUp: (_) => setState(() => _pressed = false),
          onTapCancel: () => setState(() => _pressed = false),
          onTap: () {
            HapticFeedback.lightImpact();
            widget.onPressed();
          },
          child: AnimatedScale(
            scale: _pressed ? 0.90 : 1.0,
            duration: const Duration(milliseconds: 120),
            curve: Curves.easeOutCubic,
            child: AnimatedRotation(
              turns: _pressed ? 0.125 : 0.0,
              duration: const Duration(milliseconds: 160),
              curve: Curves.easeOutCubic,
              child: Container(
                width: 56,
                height: 56,
                decoration: BoxDecoration(
                  color: AppColors.indigo,
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.indigoDark.withValues(alpha: 0.42),
                      blurRadius: 14,
                      offset: const Offset(0, 6),
                    ),
                  ],
                ),
                alignment: Alignment.center,
                child: const Icon(
                  Icons.add_rounded,
                  color: AppColors.white,
                  size: 28,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
