import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/extensions/context_extensions.dart';
import '../../../../shared/widgets/custom_text_field.dart';
import '../../../../shared/widgets/gradient_background.dart';
import '../../../../shared/widgets/premium_button.dart';
import '../providers/auth_provider.dart';

class ForgotPasswordScreen extends ConsumerStatefulWidget {
  const ForgotPasswordScreen({super.key});

  @override
  ConsumerState<ForgotPasswordScreen> createState() =>
      _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends ConsumerState<ForgotPasswordScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailCtrl = TextEditingController();
  bool _emailSent = false;

  @override
  void dispose() {
    _emailCtrl.dispose();
    super.dispose();
  }

  Future<void> _sendReset() async {
    if (!_formKey.currentState!.validate()) return;
    final auth = ref.read(authNotifierProvider.notifier);
    final success = await auth.resetPassword(_emailCtrl.text.trim());
    if (success && mounted) {
      setState(() => _emailSent = true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final authState = ref.watch(authNotifierProvider);
    final isLoading = authState.isLoading;

    return Scaffold(
      backgroundColor: AppColors.backgroundDark,
      body: GradientBackground(
        showOrbs: true,
        child: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                IconButton(
                  icon: const Icon(Icons.arrow_back_ios_rounded,
                      color: Colors.white),
                  onPressed: () => context.pop(),
                ).animate().fadeIn(),

                const SizedBox(height: 40),

                if (!_emailSent) ...[
                  // Icon
                  Center(
                    child: Container(
                      width: 100,
                      height: 100,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: const LinearGradient(
                          colors: [AppColors.primary, AppColors.secondary],
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: AppColors.primary.withOpacity(0.4),
                            blurRadius: 30,
                          ),
                        ],
                      ),
                      child: const Icon(Icons.lock_reset_rounded,
                          color: Colors.white, size: 50),
                    ).animate().scale(duration: 600.ms, curve: Curves.elasticOut),
                  ),

                  const SizedBox(height: 32),

                  Center(
                    child: Text(
                      l10n.forgotPasswordTitle,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 28,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ).animate().fadeIn(delay: 200.ms),

                  const SizedBox(height: 12),

                  Center(
                    child: Text(
                      l10n.forgotPasswordSubtitle,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: AppColors.textSecondaryDark.withOpacity(0.8),
                        fontSize: 14,
                        height: 1.6,
                      ),
                    ),
                  ).animate().fadeIn(delay: 300.ms),

                  const SizedBox(height: 48),

                  Form(
                    key: _formKey,
                    child: CustomTextField(
                      label: l10n.emailAddress,
                      hint: l10n.emailHint,
                      controller: _emailCtrl,
                      keyboardType: TextInputType.emailAddress,
                      prefixIcon: const Icon(Icons.email_rounded,
                          color: AppColors.primary, size: 20),
                      validator: (v) {
                        if (v == null || v.isEmpty) return l10n.emailRequired;
                        if (!RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$')
                            .hasMatch(v)) {
                          return l10n.enterValidEmail;
                        }
                        return null;
                      },
                    ),
                  ).animate().fadeIn(delay: 400.ms).slideX(begin: -0.2, end: 0),

                  const SizedBox(height: 32),

                  PremiumButton(
                    text: l10n.sendResetLink,
                    onPressed: isLoading ? null : _sendReset,
                    isLoading: isLoading,
                  ).animate().fadeIn(delay: 500.ms),
                ] else ...[
                  // Success state
                  Center(
                    child: Column(
                      children: [
                        Container(
                          width: 120,
                          height: 120,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: AppColors.riskLow.withOpacity(0.2),
                            border: Border.all(
                                color: AppColors.riskLow, width: 2),
                          ),
                          child: const Icon(Icons.check_rounded,
                              color: AppColors.riskLow, size: 60),
                        ).animate().scale(duration: 600.ms, curve: Curves.elasticOut),

                        const SizedBox(height: 32),

                        Text(
                          l10n.emailSent,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 28,
                            fontWeight: FontWeight.w700,
                          ),
                        ).animate().fadeIn(delay: 300.ms),

                        const SizedBox(height: 12),

                        Text(
                          l10n.checkInboxReset,
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: AppColors.textSecondaryDark.withOpacity(0.8),
                            fontSize: 14,
                            height: 1.6,
                          ),
                        ).animate().fadeIn(delay: 400.ms),

                        const SizedBox(height: 48),

                        PremiumButton(
                          text: l10n.backToLogin,
                          onPressed: () => context.go('/login'),
                        ).animate().fadeIn(delay: 500.ms),
                      ],
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
