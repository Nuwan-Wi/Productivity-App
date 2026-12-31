import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/routes/app_routes.dart';
import '../../../../core/sync/services/sync_manager.dart';
import '../../../../shared/widgets/user_avatar.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  bool _isSigningIn = false;
  late final AnimationController _animController;
  late final Animation<double> _emblemScale;
  late final Animation<double> _fadeIn;
  late final Animation<Offset> _slideUp;

  @override
  void initState() {
    super.initState();
    _animController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 700),
    );
    _emblemScale = CurvedAnimation(
      parent: _animController,
      curve: const Interval(0.0, 0.7, curve: Curves.easeOutBack),
    );
    _fadeIn = CurvedAnimation(
      parent: _animController,
      curve: const Interval(0.2, 1.0, curve: Curves.easeOut),
    );
    _slideUp = Tween<Offset>(
      begin: const Offset(0, 0.08),
      end: Offset.zero,
    ).animate(
      CurvedAnimation(
        parent: _animController,
        curve: const Interval(0.2, 1.0, curve: Curves.easeOutCubic),
      ),
    );
    _animController.forward();
  }

  @override
  void dispose() {
    _animController.dispose();
    super.dispose();
  }

  Future<void> _handleGoogleSignIn() async {
    if (_isSigningIn) return;
    setState(() => _isSigningIn = true);

    try {
      final syncManager = context.read<SyncManager>();
      final success = await syncManager.signIn();
      if (!mounted) return;

      if (success) {
        Navigator.pushReplacementNamed(context, AppRoutes.home);
      } else {
        final err = syncManager.lastSignInError;
        setState(() => _isSigningIn = false);
        final message = (err != null && err.contains('ApiException: 10'))
            ? 'Google Sign-In needs Android OAuth SHA-1 setup in Google Cloud. Tap "Continue without signing in" to enter.'
            : (err != null && err != 'Sign-in cancelled')
                ? 'Google Sign-In failed: $err'
                : 'Google sign-in was cancelled. You can retry or continue without signing in.';
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(message)),
        );
      }
    } catch (_) {
      if (!mounted) return;
      setState(() => _isSigningIn = false);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Could not connect to Google Sign-In. You can continue without signing in.',
          ),
        ),
      );
    }
  }

  void _continueWithoutLogin() {
    if (_isSigningIn) return;
    Navigator.pushReplacementNamed(context, AppRoutes.home);
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: isDark ? AppColors.gray950 : AppColors.gray50,
      body: Stack(
        fit: StackFit.expand,
        children: [
          // Subtle pastel mesh background from Figma
          Positioned.fill(
            child: IgnorePointer(
              child: Opacity(
                opacity: isDark ? 0.06 : 0.10,
                child: Image.asset(
                  'assets/images/bg_mesh.png',
                  fit: BoxFit.cover,
                ),
              ),
            ),
          ),

          // Main layout
          SafeArea(
            child: Column(
              children: [
                const Spacer(flex: 3),

                // Brand block (emblem + titles)
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 40),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      ScaleTransition(
                        scale: _emblemScale,
                        child: const _BrandEmblem(),
                      ),
                      const SizedBox(height: 24),
                      FadeTransition(
                        opacity: _fadeIn,
                        child: SlideTransition(
                          position: _slideUp,
                          child: Column(
                            children: [
                              Text(
                                'Productivity Manager',
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  fontSize: 26,
                                  fontWeight: FontWeight.w800,
                                  color: isDark
                                      ? AppColors.gray50
                                      : AppColors.gray850,
                                  letterSpacing: -0.3,
                                ),
                              ),
                              const SizedBox(height: 8),
                              Text(
                                'Organize your life',
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  fontSize: 15,
                                  fontWeight: FontWeight.w400,
                                  color: isDark
                                      ? AppColors.gray400
                                      : AppColors.splashSubtitle,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                const Spacer(flex: 4),

                // Login options panel
                FadeTransition(
                  opacity: _fadeIn,
                  child: SlideTransition(
                    position: _slideUp,
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(32, 16, 32, 24),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            'GET STARTED',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              letterSpacing: 0.6,
                              color: isDark
                                  ? AppColors.gray400
                                  : AppColors.splashMuted,
                            ),
                          ),
                          const SizedBox(height: 16),
                          TapScale(
                            onTap: _isSigningIn ? null : _handleGoogleSignIn,
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 180),
                              width: double.infinity,
                              height: 52,
                              decoration: BoxDecoration(
                                color: _isSigningIn
                                    ? AppColors.indigoDark
                                        .withValues(alpha: 0.7)
                                    : AppColors.indigoDark,
                                borderRadius: BorderRadius.circular(16),
                                boxShadow: [
                                  BoxShadow(
                                    color: AppColors.indigoDark
                                        .withValues(alpha: 0.28),
                                    blurRadius: 12,
                                    offset: const Offset(0, 4),
                                  ),
                                ],
                              ),
                              padding:
                                  const EdgeInsets.symmetric(horizontal: 16),
                              alignment: Alignment.center,
                              child: _isSigningIn
                                  ? const SizedBox(
                                      width: 20,
                                      height: 20,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2.2,
                                        color: AppColors.white,
                                      ),
                                    )
                                  : const Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.center,
                                      children: [
                                        _GoogleGlyph(size: 20),
                                        SizedBox(width: 12),
                                        Text(
                                          'Sign in with Google',
                                          style: TextStyle(
                                            fontSize: 15,
                                            fontWeight: FontWeight.w700,
                                            color: AppColors.white,
                                          ),
                                        ),
                                      ],
                                    ),
                            ),
                          ),
                          const SizedBox(height: 12),
                          TapScale(
                            onTap: _isSigningIn ? null : _continueWithoutLogin,
                            child: Container(
                              width: double.infinity,
                              height: 46,
                              decoration: BoxDecoration(
                                color: isDark
                                    ? AppColors.gray875.withValues(alpha: 0.75)
                                    : AppColors.white.withValues(alpha: 0.88),
                                borderRadius: BorderRadius.circular(14),
                                border: Border.all(
                                  color: isDark
                                      ? AppColors.gray700
                                      : AppColors.gray175,
                                ),
                              ),
                              alignment: Alignment.center,
                              child: Text(
                                'Continue without signing in',
                                style: TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w600,
                                  color: isDark
                                      ? AppColors.gray200
                                      : AppColors.gray700,
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(height: 14),
                          Text(
                            'By signing in, you agree to our Terms of Service\nand Privacy Policy.',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w400,
                              height: 1.45,
                              color: isDark
                                  ? AppColors.gray400
                                  : AppColors.splashMuted,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _BrandEmblem extends StatefulWidget {
  const _BrandEmblem();

  @override
  State<_BrandEmblem> createState() => _BrandEmblemState();
}

class _BrandEmblemState extends State<_BrandEmblem>
    with SingleTickerProviderStateMixin {
  late final AnimationController _floatController;
  late final Animation<double> _floatY;

  @override
  void initState() {
    super.initState();
    _floatController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2400),
    )..repeat(reverse: true);
    _floatY = Tween<double>(begin: -5, end: 5).animate(
      CurvedAnimation(parent: _floatController, curve: Curves.easeInOutSine),
    );
  }

  @override
  void dispose() {
    _floatController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _floatY,
      builder: (context, child) => Transform.translate(
        offset: Offset(0, _floatY.value),
        child: child,
      ),
      child: Container(
        width: 80,
        height: 80,
        decoration: BoxDecoration(
          color: AppColors.blue300,
          borderRadius: BorderRadius.circular(24),
          border: Border.all(
            color: AppColors.indigo,
            width: 2,
          ),
          boxShadow: [
            BoxShadow(
              color: AppColors.indigo.withValues(alpha: 0.22),
              blurRadius: 20,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                _emblemSquare(filled: true),
                const SizedBox(width: 4),
                _emblemSquare(filled: true),
              ],
            ),
            const SizedBox(height: 4),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                _emblemSquare(filled: true),
                const SizedBox(width: 4),
                _emblemSquare(filled: false),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _emblemSquare({required bool filled}) {
    return Container(
      width: 14,
      height: 14,
      decoration: BoxDecoration(
        color: filled ? AppColors.indigo : Colors.transparent,
        borderRadius: BorderRadius.circular(4),
        border: filled
            ? null
            : Border.all(
                color: AppColors.indigo,
                width: 1.4,
              ),
      ),
    );
  }
}

class _GoogleGlyph extends StatelessWidget {
  final double size;

  const _GoogleGlyph({required this.size});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(size / 2),
      ),
      alignment: Alignment.center,
      child: const Text(
        'G',
        style: TextStyle(
          fontSize: 13,
          fontWeight: FontWeight.w800,
          color: AppColors.indigoDark,
          height: 1,
        ),
      ),
    );
  }
}
