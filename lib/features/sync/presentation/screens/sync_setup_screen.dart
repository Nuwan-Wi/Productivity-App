import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/sync/services/sync_manager.dart';
import '../../../../shared/widgets/app_screen_background.dart';
import '../../../../shared/widgets/form_widgets.dart';

class SyncSetupScreen extends StatefulWidget {
  const SyncSetupScreen({super.key});

  @override
  State<SyncSetupScreen> createState() => _SyncSetupScreenState();
}

class _SyncSetupScreenState extends State<SyncSetupScreen> {
  bool _isLoading = false;
  String? _errorMessage;

  Future<void> _connectGoogleDrive() async {
    if (_isLoading) return;
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final syncManager = context.read<SyncManager>();
      final signedIn = await syncManager.signIn();

      if (!mounted) return;
      setState(() => _isLoading = false);

      if (signedIn) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Google Drive sync enabled successfully!'),
            backgroundColor: AppColors.green500,
          ),
        );
        Navigator.pop(context);
      } else {
        final err = syncManager.lastSignInError;
        setState(() {
          if (err != null && err.contains('ApiException: 10')) {
            _errorMessage =
                'Google Sign-In configuration error (ApiException: 10).\n'
                'Register your Android debug SHA-1 fingerprint and package name '
                '(com.example.productivity_app) in Google Cloud Console.';
          } else if (err != null && err != 'Sign-in cancelled') {
            _errorMessage = 'Failed to connect: $err';
          } else {
            _errorMessage = 'Google sign-in was cancelled. Please try again.';
          }
        });
      }
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _isLoading = false;
        _errorMessage = 'Failed to connect to Google Drive: $e';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: AppScreenBackground(
        child: SafeArea(
          child: Column(
            children: [
              const FormTopHeader(title: 'Cloud Sync'),
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Container(
                        padding: const EdgeInsets.all(24),
                        decoration: BoxDecoration(
                          color: isDark ? AppColors.gray875 : AppColors.white,
                          borderRadius: BorderRadius.circular(18),
                          border: Border.all(
                            color:
                                isDark ? AppColors.gray700 : AppColors.gray175,
                          ),
                        ),
                        child: Column(
                          children: [
                            Container(
                              width: 68,
                              height: 68,
                              decoration: BoxDecoration(
                                color: isDark
                                    ? const Color(0xFF1A2540)
                                    : AppColors.blue100,
                                shape: BoxShape.circle,
                              ),
                              alignment: Alignment.center,
                              child: const Icon(
                                Icons.cloud_sync_rounded,
                                size: 34,
                                color: AppColors.indigo,
                              ),
                            ),
                            const SizedBox(height: 18),
                            Text(
                              'Google Drive Backup',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontSize: 20,
                                fontWeight: FontWeight.w800,
                                color: isDark
                                    ? AppColors.gray50
                                    : AppColors.gray850,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              'Sign in with your Google account to securely backup and sync your tasks, finances, grocery items, and wishlist across devices.',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontSize: 13,
                                height: 1.45,
                                color: isDark
                                    ? AppColors.gray350
                                    : AppColors.gray600,
                              ),
                            ),
                            const SizedBox(height: 20),
                            _BenefitRow(
                              icon: Icons.lock_outline_rounded,
                              text: 'Stored privately in your Google Drive App Data',
                              isDark: isDark,
                            ),
                            const SizedBox(height: 10),
                            _BenefitRow(
                              icon: Icons.devices_rounded,
                              text: 'Sync profile & data seamlessly across devices',
                              isDark: isDark,
                            ),
                          ],
                        ),
                      ),
                      if (_errorMessage != null) ...[
                        const SizedBox(height: 16),
                        Container(
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(
                            color: isDark
                                ? const Color(0xFF3E1C1E)
                                : AppColors.red50,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: AppColors.red400),
                          ),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Icon(
                                Icons.error_outline_rounded,
                                color: AppColors.red700,
                                size: 20,
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Text(
                                  _errorMessage!,
                                  style: TextStyle(
                                    fontSize: 13,
                                    height: 1.4,
                                    color: isDark
                                        ? AppColors.red100
                                        : AppColors.red900,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
                child: FormPrimaryButton(
                  label: 'Sign in with Google',
                  isLoading: _isLoading,
                  onPressed: _connectGoogleDrive,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _BenefitRow extends StatelessWidget {
  final IconData icon;
  final String text;
  final bool isDark;

  const _BenefitRow({
    required this.icon,
    required this.text,
    required this.isDark,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: 18, color: AppColors.indigo),
        const SizedBox(width: 10),
        Expanded(
          child: Text(
            text,
            style: TextStyle(
              fontSize: 13,
              color: isDark ? AppColors.gray300 : AppColors.gray700,
            ),
          ),
        ),
      ],
    );
  }
}
