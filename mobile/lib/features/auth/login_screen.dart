import 'package:flutter/material.dart';
import 'package:mobile/core/localization/app_localizations.dart';
import 'package:mobile/core/theme/app_colors.dart';
import 'package:mobile/core/theme/app_spacing.dart';
import 'package:mobile/features/auth/auth_controller.dart';
import 'package:mobile/widgets/app_text_field.dart';
import 'package:mobile/widgets/branding/myedu_logo.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key, required this.authController});

  final AuthController authController;

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final email = _emailController.text.trim();
    final password = _passwordController.text;

    if (!_formKey.currentState!.validate()) {
      return;
    }

    await widget.authController.login(email: email, password: password);
  }

  @override
  Widget build(BuildContext context) {
    final controller = widget.authController;
    final l10n = AppLocalizations.of(context);

    return Scaffold(
      body: DecoratedBox(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              AppColors.primary.withValues(alpha: 0.08),
              AppColors.primary.withValues(alpha: 0.03),
              AppColors.background,
              AppColors.background,
            ],
          ),
        ),
        child: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(AppSpacing.lg),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 460),
                child: TweenAnimationBuilder<double>(
                  tween: Tween<double>(begin: 0, end: 1),
                  duration: const Duration(milliseconds: 650),
                  curve: Curves.easeOutCubic,
                  builder: (BuildContext context, double value, _) {
                    return Transform.translate(
                      offset: Offset(0, (1 - value) * 26),
                      child: Opacity(
                        opacity: value,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            const SizedBox(height: AppSpacing.lg),
                            const MyEduLogo(size: 72),
                            const SizedBox(height: AppSpacing.xl),
                            Container(
                              padding: const EdgeInsets.all(AppSpacing.xl),
                              decoration: BoxDecoration(
                                color: AppColors.surface.withValues(alpha: 0.95),
                                borderRadius: BorderRadius.circular(32),
                                border: Border.all(color: AppColors.border),
                                boxShadow: [
                                  BoxShadow(
                                    color: AppColors.primary.withValues(alpha: 0.08),
                                    blurRadius: 36,
                                    offset: const Offset(0, 20),
                                  ),
                                ],
                              ),
                              child: Form(
                                key: _formKey,
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.stretch,
                                  children: [
                                    Text(
                                      l10n.welcomeBack,
                                      style: Theme.of(context).textTheme.headlineSmall,
                                    ),
                                    const SizedBox(height: 8),
                                    Text(
                                      l10n.loginSubtitle,
                                      style: Theme.of(context).textTheme.bodyMedium,
                                    ),
                                    const SizedBox(height: AppSpacing.xl),
                                    AppTextField(
                                      controller: _emailController,
                                      label: l10n.emailAddress,
                                      hintText: l10n.emailHint,
                                      keyboardType: TextInputType.emailAddress,
                                      enabled: !controller.isSubmitting,
                                      textInputAction: TextInputAction.next,
                                      prefixIcon: Icons.mail_outline_rounded,
                                      autofillHints: const <String>[AutofillHints.username],
                                      validator: (value) {
                                        final text = (value ?? '').trim();
                                        if (text.isEmpty) {
                                          return l10n.emailRequired;
                                        }
                                        if (!text.contains('@')) {
                                          return l10n.emailInvalid;
                                        }
                                        return null;
                                      },
                                    ),
                                    const SizedBox(height: AppSpacing.md),
                                    AppTextField(
                                      controller: _passwordController,
                                      label: l10n.password,
                                      hintText: l10n.passwordHint,
                                      obscureText: true,
                                      enabled: !controller.isSubmitting,
                                      textInputAction: TextInputAction.done,
                                      prefixIcon: Icons.lock_outline_rounded,
                                      autofillHints: const <String>[AutofillHints.password],
                                      onSubmitted: (_) => _submit(),
                                      validator: (value) {
                                        if ((value ?? '').isEmpty) {
                                          return l10n.passwordRequired;
                                        }
                                        return null;
                                      },
                                    ),
                                    if (controller.errorMessage != null) ...[
                                      const SizedBox(height: AppSpacing.md),
                                      Container(
                                        padding: const EdgeInsets.all(14),
                                        decoration: BoxDecoration(
                                          color: AppColors.error.withValues(alpha: 0.08),
                                          borderRadius: BorderRadius.circular(16),
                                          border: Border.all(
                                            color: AppColors.error.withValues(alpha: 0.18),
                                          ),
                                        ),
                                        child: Row(
                                          crossAxisAlignment: CrossAxisAlignment.start,
                                          children: [
                                            const Icon(Icons.error_outline_rounded, color: AppColors.error),
                                            const SizedBox(width: 10),
                                            Expanded(
                                              child: Text(
                                                controller.errorMessage!,
                                                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                                      color: AppColors.error,
                                                    ),
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ],
                                    const SizedBox(height: AppSpacing.xl),
                                    FilledButton(
                                      onPressed: controller.isSubmitting ? null : _submit,
                                      child: controller.isSubmitting
                                          ? const SizedBox(
                                              width: 22,
                                              height: 22,
                                              child: CircularProgressIndicator(
                                                strokeWidth: 2.4,
                                                valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                                              ),
                                            )
                                          : Text(l10n.signIn),
                                    ),
                                    const SizedBox(height: AppSpacing.md),
                                    Text(
                                      l10n.protectedByAuth,
                                      textAlign: TextAlign.center,
                                      style: Theme.of(context).textTheme.bodySmall,
                                    ),
                                  ],
                                ),
                              ),
                            ),
                            const SizedBox(height: AppSpacing.lg),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
