import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/sync/services/sync_manager.dart';
import '../../../shared/widgets/app_screen_background.dart';
import '../../../shared/widgets/form_widgets.dart';
import '../../../shared/widgets/user_avatar.dart';
import '../providers/profile_provider.dart';

class EditProfileScreen extends StatefulWidget {
  const EditProfileScreen({super.key});

  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late final TextEditingController _emailController;
  late final TextEditingController _phoneController;
  DateTime? _dateOfBirth;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    final profile = context.read<ProfileProvider>();
    final sync = context.read<SyncManager>();

    _nameController = TextEditingController(
      text: profile.fullName.isNotEmpty
          ? profile.fullName
          : (sync.userDisplayName ?? ''),
    );
    _emailController = TextEditingController(
      text: profile.email.isNotEmpty
          ? profile.email
          : (sync.userEmail ?? ''),
    );
    _phoneController = TextEditingController(text: profile.phone);
    _dateOfBirth = profile.dateOfBirth;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    super.dispose();
  }

  Future<void> _pickDob() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _dateOfBirth ?? DateTime(1995, 10, 14),
      firstDate: DateTime(1940),
      lastDate: DateTime.now(),
    );
    if (picked != null) {
      setState(() => _dateOfBirth = picked);
    }
  }

  Future<void> _saveProfile() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _saving = true);

    await context.read<ProfileProvider>().updateProfile(
          fullName: _nameController.text,
          email: _emailController.text,
          phone: _phoneController.text,
          dateOfBirth: _dateOfBirth,
        );

    if (!mounted) return;
    setState(() => _saving = false);
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Profile updated successfully')),
    );
    Navigator.pop(context);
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
              const FormTopHeader(title: 'Edit Profile'),
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
                  child: Form(
                    key: _formKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Centered Avatar + Change Photo
                        Center(
                          child: Column(
                            children: [
                              const Hero(
                                tag: 'settings-profile-avatar',
                                child: UserAvatar(size: 96, borderWidth: 2),
                              ),
                              const SizedBox(height: 12),
                              GestureDetector(
                                onTap: () {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    const SnackBar(
                                      content: Text(
                                        'Profile photo syncs automatically with your Google account.',
                                      ),
                                    ),
                                  );
                                },
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(
                                      Icons.camera_alt_outlined,
                                      size: 16,
                                      color: isDark
                                          ? AppColors.gray300
                                          : AppColors.gray700,
                                    ),
                                    const SizedBox(width: 6),
                                    Text(
                                      'Change Photo',
                                      style: TextStyle(
                                        fontSize: 13,
                                        fontWeight: FontWeight.w600,
                                        color: isDark
                                            ? AppColors.gray300
                                            : AppColors.gray700,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 28),

                        // Full Name
                        const FormFieldLabel(text: 'Full Name'),
                        TextFormField(
                          controller: _nameController,
                          decoration: figmaInputDecoration(
                            context,
                            hintText: 'John Doe',
                            suffixIcon: const Icon(
                              Icons.person_outline_rounded,
                              size: 20,
                              color: AppColors.gray450,
                            ),
                          ),
                          validator: (v) {
                            if (v == null || v.trim().isEmpty) {
                              return 'Please enter your name';
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: 18),

                        // Email Address
                        const FormFieldLabel(text: 'Email Address'),
                        TextFormField(
                          controller: _emailController,
                          keyboardType: TextInputType.emailAddress,
                          decoration: figmaInputDecoration(
                            context,
                            hintText: 'johndoe@example.com',
                            suffixIcon: const Icon(
                              Icons.mail_outline_rounded,
                              size: 20,
                              color: AppColors.gray450,
                            ),
                          ),
                        ),
                        const SizedBox(height: 18),

                        // Phone Number
                        const FormFieldLabel(text: 'Phone Number'),
                        TextFormField(
                          controller: _phoneController,
                          keyboardType: TextInputType.phone,
                          decoration: figmaInputDecoration(
                            context,
                            hintText: '+94 76 234-5678',
                            suffixIcon: const Icon(
                              Icons.phone_outlined,
                              size: 20,
                              color: AppColors.gray450,
                            ),
                          ),
                        ),
                        const SizedBox(height: 18),

                        // Date of Birth
                        const FormFieldLabel(text: 'Date of Birth'),
                        InkWell(
                          onTap: _pickDob,
                          borderRadius: BorderRadius.circular(12),
                          child: InputDecorator(
                            decoration: figmaInputDecoration(
                              context,
                              suffixIcon: const Icon(
                                Icons.calendar_today_outlined,
                                size: 20,
                                color: AppColors.gray450,
                              ),
                            ),
                            child: Text(
                              _dateOfBirth != null
                                  ? DateFormat('MMMM d, yyyy')
                                      .format(_dateOfBirth!)
                                  : 'Select date of birth',
                              style: TextStyle(
                                fontSize: 15,
                                color: _dateOfBirth != null
                                    ? (isDark
                                        ? AppColors.gray50
                                        : AppColors.gray850)
                                    : AppColors.gray350,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),

              // Bottom Save button
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
                child: FormPrimaryButton(
                  label: 'Save',
                  isLoading: _saving,
                  onPressed: _saveProfile,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
