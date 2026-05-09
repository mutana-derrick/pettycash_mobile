import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pettycash_mobile/core/theme/app_colors.dart';
import 'package:pettycash_mobile/core/theme/app_text_styles.dart';
import 'package:pettycash_mobile/core/theme/app_spacing.dart';
import 'package:pettycash_mobile/shared/widgets/app_widgets.dart';
import '../providers/auth_provider.dart';

class ForcePasswordChangeScreen extends ConsumerStatefulWidget {
  const ForcePasswordChangeScreen({super.key});

  @override
  ConsumerState<ForcePasswordChangeScreen> createState() =>
      _ForcePasswordChangeScreenState();
}

class _ForcePasswordChangeScreenState
    extends ConsumerState<ForcePasswordChangeScreen> {
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();
  final _formKey = GlobalKey<FormState>();
  bool _obscurePassword = true;
  bool _obscureConfirm = true;

  @override
  void dispose() {
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final authState = ref.watch(authProvider);
    final isLoading = authState.status == AuthStatus.loading;

    return Scaffold(
      backgroundColor: AppColors.pageBackground,
      appBar: AppBar(
        backgroundColor: AppColors.neutral0,
        elevation: 0,
        title: Text('Change password', style: AppTextStyles.headingMedium),
        automaticallyImplyLeading: false,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.pagePadding),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: AppSpacing.x4),

            // Warning notice
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(AppSpacing.x4),
              decoration: BoxDecoration(
                color: AppColors.warningBg,
                border: Border.all(color: AppColors.warningBorder),
                borderRadius: BorderRadius.circular(AppRadius.md),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(
                    Icons.info_outline_rounded,
                    color: AppColors.warningIcon,
                    size: 18,
                  ),
                  const SizedBox(width: AppSpacing.x3),
                  Expanded(
                    child: Text(
                      'You must set a new password before continuing.',
                      style: AppTextStyles.bodySmall.copyWith(
                        color: AppColors.warningText,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.x6),

            // Form
            Form(
              key: _formKey,
              child: Column(
                children: [
                  // Current password field (if needed)
                  // New password field
                  AppTextField(
                    controller: _passwordController,
                    label: 'New Password',
                    obscureText: _obscurePassword,
                    suffix: GestureDetector(
                      onTap: () {
                        setState(() {
                          _obscurePassword = !_obscurePassword;
                        });
                      },
                      child: Icon(
                        _obscurePassword
                            ? Icons.visibility_off_outlined
                            : Icons.visibility_outlined,
                        size: 18,
                        color: AppColors.textSecondary,
                      ),
                    ),
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'New password is required';
                      }
                      if (value.length < 8) {
                        return 'Use at least 8 characters';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: AppSpacing.formFieldGap),

                  // Confirm password field
                  AppTextField(
                    controller: _confirmPasswordController,
                    label: 'Confirm Password',
                    obscureText: _obscureConfirm,
                    suffix: GestureDetector(
                      onTap: () {
                        setState(() {
                          _obscureConfirm = !_obscureConfirm;
                        });
                      },
                      child: Icon(
                        _obscureConfirm
                            ? Icons.visibility_off_outlined
                            : Icons.visibility_outlined,
                        size: 18,
                        color: AppColors.textSecondary,
                      ),
                    ),
                    validator: (value) {
                      if (value != _passwordController.text) {
                        return 'Passwords do not match';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: AppSpacing.x8),

                  // Error message
                  if (authState.errorMessage != null)
                    Padding(
                      padding: const EdgeInsets.only(bottom: AppSpacing.x4),
                      child: Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(AppSpacing.x3),
                        decoration: BoxDecoration(
                          color: AppColors.dangerBg,
                          border: Border.all(color: AppColors.dangerBorder),
                          borderRadius: BorderRadius.circular(AppRadius.md),
                        ),
                        child: Row(
                          children: [
                            Icon(
                              Icons.error_outline_rounded,
                              color: AppColors.dangerIcon,
                              size: 16,
                            ),
                            const SizedBox(width: AppSpacing.x2),
                            Expanded(
                              child: Text(
                                authState.errorMessage!,
                                style: AppTextStyles.bodySmall.copyWith(
                                  color: AppColors.dangerText,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),

                  // Update password button
                  PrimaryButton(
                    label: 'Update password',
                    isLoading: isLoading,
                    onPressed: () async {
                      if (!_formKey.currentState!.validate()) return;
                      await ref
                          .read(authProvider.notifier)
                          .changePassword(
                            password: _passwordController.text.trim(),
                            passwordConfirmation: _confirmPasswordController
                                .text
                                .trim(),
                          );
                    },
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
