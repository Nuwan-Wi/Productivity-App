import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/routes/app_routes.dart';
import '../../../../core/sync/services/sync_manager.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  bool _isSigningIn = false;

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
        setState(() => _isSigningIn = false);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Google sign-in cancelled. Continuing in offline mode...'),
            duration: Duration(seconds: 2),
          ),
        );
        Navigator.pushReplacementNamed(context, AppRoutes.home);
      }
    } catch (_) {
      if (!mounted) return;
      setState(() => _isSigningIn = false);
      Navigator.pushReplacementNamed(context, AppRoutes.home);
    }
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
                      const _BrandEmblem(),
                      const SizedBox(height: 24),
                      Text(
                        'Productivity Manager',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 26,
                          fontWeight: FontWeight.w800,
                          color: isDark ? AppColors.gray50 : AppColors.gray850,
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

                const Spacer(flex: 4),

                // Login options panel
                Padding(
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
                      SizedBox(
                        width: double.infinity,
                        height: 52,
                        child: ElevatedButton(
                          onPressed: _isSigningIn ? null : _handleGoogleSignIn,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.indigoDark,
                            foregroundColor: AppColors.white,
                            disabledBackgroundColor:
                                AppColors.indigoDark.withValues(alpha: 0.7),
                            elevation: 0,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(16),
                            ),
                            padding: const EdgeInsets.symmetric(horizontal: 16),
                          ),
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
                                  mainAxisAlignment: MainAxisAlignment.center,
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
                      const SizedBox(height: 16),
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
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _BrandEmblem extends StatelessWidget {
  const _BrandEmblem();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 80,
      height: 80,
      decoration: BoxDecoration(
        color: AppColors.blue300,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(
          color: AppColors.indigo,
          width: 2,
        ),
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
