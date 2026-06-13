import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../shared/widgets/gradient_background.dart';
import '../../../../shared/widgets/premium_button.dart';

class EmailConfirmedScreen extends ConsumerStatefulWidget {
  const EmailConfirmedScreen({super.key});

  @override
  ConsumerState<EmailConfirmedScreen> createState() =>
      _EmailConfirmedScreenState();
}

class _EmailConfirmedScreenState extends ConsumerState<EmailConfirmedScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _pulseCtrl;
  bool _isSigningIn = false;

  @override
  void initState() {
    super.initState();
    _pulseCtrl = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..repeat(reverse: true);

    // Auto-navigate if already signed in
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      await Future.delayed(const Duration(milliseconds: 800));
      final session = Supabase.instance.client.auth.currentSession;
      if (session != null && mounted) {
        await Future.delayed(const Duration(seconds: 2));
        if (mounted) context.go('/home');
      }
    });
  }

  @override
  void dispose() {
    _pulseCtrl.dispose();
    super.dispose();
  }

  Future<void> _goToLogin() async {
    setState(() => _isSigningIn = true);
    await Future.delayed(const Duration(milliseconds: 300));
    if (mounted) context.go('/login');
  }

  @override
  Widget build(BuildContext context) {
    final session = Supabase.instance.client.auth.currentSession;
    final isConfirmed = session != null;

    return Scaffold(
      backgroundColor: AppColors.backgroundDark,
      body: GradientBackground(
        showOrbs: true,
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 32),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                // Animated success ring
                AnimatedBuilder(
                  animation: _pulseCtrl,
                  builder: (context, child) {
                    final scale = 1.0 + (_pulseCtrl.value * 0.08);
                    return Transform.scale(
                      scale: scale,
                      child: child,
                    );
                  },
                  child: Container(
                    width: 120,
                    height: 120,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: const LinearGradient(
                        colors: [Color(0xFF22C55E), Color(0xFF16A34A)],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: const Color(0xFF22C55E).withOpacity(0.4),
                          blurRadius: 40,
                          spreadRadius: 4,
                        ),
                        BoxShadow(
                          color: const Color(0xFF22C55E).withOpacity(0.2),
                          blurRadius: 80,
                          spreadRadius: 8,
                        ),
                      ],
                    ),
                    child: const Icon(
                      Icons.mark_email_read_rounded,
                      color: Colors.white,
                      size: 52,
                    ),
                  ),
                ).animate().scale(
                      begin: const Offset(0.3, 0.3),
                      end: const Offset(1, 1),
                      curve: Curves.elasticOut,
                      duration: 900.ms,
                    ),

                const SizedBox(height: 36),

                // Title
                Text(
                  isConfirmed ? 'Email Confirmed!' : 'Almost There!',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 32,
                    fontWeight: FontWeight.w800,
                    letterSpacing: -0.5,
                  ),
                  textAlign: TextAlign.center,
                ).animate().fadeIn(delay: 300.ms).slideY(begin: 0.3, end: 0),

                const SizedBox(height: 14),

                Text(
                  isConfirmed
                      ? 'Your email has been successfully verified.\nWelcome to Thrombosis Prediction AI 🩺'
                      : 'Your email has been verified.\nSign in to start your health journey.',
                  style: TextStyle(
                    color: AppColors.textSecondaryDark.withOpacity(0.8),
                    fontSize: 16,
                    height: 1.6,
                  ),
                  textAlign: TextAlign.center,
                ).animate().fadeIn(delay: 450.ms),

                const SizedBox(height: 40),

                // Feature badges
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    _FeatureBadge(icon: '🧬', label: 'AI Analysis'),
                    const SizedBox(width: 12),
                    _FeatureBadge(icon: '📊', label: 'Analytics'),
                    const SizedBox(width: 12),
                    _FeatureBadge(icon: '🤖', label: 'Chatbot'),
                  ],
                ).animate().fadeIn(delay: 600.ms),

                const SizedBox(height: 48),

                if (isConfirmed)
                  // Auto-navigating indicator
                  Column(
                    children: [
                      const CircularProgressIndicator(
                        color: AppColors.riskLow,
                        strokeWidth: 2.5,
                      ),
                      const SizedBox(height: 14),
                      Text(
                        'Taking you to the app...',
                        style: TextStyle(
                          color: AppColors.textSecondaryDark.withOpacity(0.6),
                          fontSize: 14,
                        ),
                      ),
                    ],
                  ).animate().fadeIn(delay: 800.ms)
                else
                  PremiumButton(
                    text: 'Sign In to Continue',
                    onPressed: _isSigningIn ? null : _goToLogin,
                    isLoading: _isSigningIn,
                    prefixIcon: const Icon(Icons.login_rounded,
                        color: Colors.white, size: 18),
                  ).animate().fadeIn(delay: 700.ms).slideY(begin: 0.3, end: 0),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _FeatureBadge extends StatelessWidget {
  final String icon;
  final String label;

  const _FeatureBadge({required this.icon, required this.label});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.05),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.white.withOpacity(0.08)),
      ),
      child: Column(
        children: [
          Text(icon, style: const TextStyle(fontSize: 22)),
          const SizedBox(height: 4),
          Text(
            label,
            style: TextStyle(
              color: AppColors.textSecondaryDark.withOpacity(0.7),
              fontSize: 11,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
}
