import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/extensions/context_extensions.dart';
import '../../auth/presentation/providers/auth_provider.dart';
import '../../home/presentation/providers/home_provider.dart';
import '../../../shared/widgets/glass_card.dart';
import '../../../shared/widgets/gradient_background.dart';
import '../../../shared/widgets/premium_button.dart';

class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final userAsync = ref.watch(userProfileProvider);

    return Scaffold(
      backgroundColor: AppColors.backgroundDark,
      body: GradientBackground(
        showOrbs: true,
        child: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: userAsync.when(
              data: (user) => Column(
                children: [
                  const SizedBox(height: 20),

                  // Profile header
                  Center(
                    child: Column(
                      children: [
                        Stack(
                          alignment: Alignment.bottomRight,
                          children: [
                            Container(
                              width: 100,
                              height: 100,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                gradient: const LinearGradient(
                                  colors: [
                                    AppColors.primary,
                                    AppColors.secondary
                                  ],
                                ),
                                boxShadow: [
                                  BoxShadow(
                                    color: AppColors.primary.withOpacity(0.4),
                                    blurRadius: 20,
                                    spreadRadius: 3,
                                  ),
                                ],
                              ),
                              child: Center(
                                child: Text(
                                  (user?['full_name'] as String? ?? 'U')[0]
                                      .toUpperCase(),
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 40,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                            ),
                            Container(
                              width: 30,
                              height: 30,
                              decoration: BoxDecoration(
                                color: AppColors.surfaceDark,
                                shape: BoxShape.circle,
                                border:
                                    Border.all(color: AppColors.primary, width: 2),
                              ),
                              child: const Icon(Icons.camera_alt_rounded,
                                  color: AppColors.primary, size: 16),
                            ),
                          ],
                        ).animate().scale(duration: 600.ms, curve: Curves.elasticOut),

                        const SizedBox(height: 16),

                        Text(
                          user?['full_name'] ?? l10n.user,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 22,
                            fontWeight: FontWeight.w700,
                          ),
                        ).animate().fadeIn(delay: 200.ms),

                        Text(
                          user?['email'] ?? '',
                          style: TextStyle(
                            color: AppColors.textSecondaryDark.withOpacity(0.7),
                            fontSize: 14,
                          ),
                        ).animate().fadeIn(delay: 300.ms),
                      ],
                    ),
                  ),

                  const SizedBox(height: 32),

                  // Profile info
                  GlassCard(
                    child: Column(
                      children: [
                        _InfoRow(
                          icon: Icons.person_rounded,
                          label: l10n.fullName,
                          value: user?['full_name'] ?? '--',
                        ),
                        const Divider(color: AppColors.glassBorder),
                        _InfoRow(
                          icon: Icons.email_rounded,
                          label: l10n.email,
                          value: user?['email'] ?? '--',
                        ),
                        const Divider(color: AppColors.glassBorder),
                        _InfoRow(
                          icon: Icons.phone_rounded,
                          label: l10n.phone,
                          value: user?['phone'] ?? l10n.notSet,
                        ),
                        const Divider(color: AppColors.glassBorder),
                        _InfoRow(
                          icon: Icons.wc_rounded,
                          label: l10n.gender,
                          value: user?['gender'] ?? l10n.notSet,
                        ),
                        const Divider(color: AppColors.glassBorder),
                        _InfoRow(
                          icon: Icons.cake_rounded,
                          label: l10n.age,
                          value: user?['age']?.toString() ?? l10n.notSet,
                        ),
                      ],
                    ),
                  ).animate().fadeIn(delay: 400.ms),

                  const SizedBox(height: 20),

                  // Action buttons
                  _MenuCard(
                    items: [
                      _MenuItem(
                        icon: Icons.history_rounded,
                        label: l10n.predictionHistory,
                        color: AppColors.primary,
                        onTap: () => context.push('/history'),
                      ),
                      _MenuItem(
                        icon: Icons.assessment_rounded,
                        label: l10n.myReports,
                        color: AppColors.secondary,
                        onTap: () => context.push('/reports'),
                      ),
                      _MenuItem(
                        icon: Icons.local_hospital_rounded,
                        label: l10n.emergencyContacts,
                        color: AppColors.riskCritical,
                        onTap: () => context.push('/emergency'),
                      ),
                      _MenuItem(
                        icon: Icons.settings_rounded,
                        label: l10n.settings,
                        color: AppColors.textSecondaryDark,
                        onTap: () => context.push('/settings'),
                      ),
                    ],
                  ).animate().fadeIn(delay: 500.ms),

                  const SizedBox(height: 20),

                  PremiumButton(
                    text: l10n.signOut,
                    onPressed: () async {
                      await ref.read(authNotifierProvider.notifier).signOut();
                      if (context.mounted) context.go('/login');
                    },
                    isOutlined: true,
                    backgroundColor: AppColors.riskCritical,
                    textColor: AppColors.riskCritical,
                  ).animate().fadeIn(delay: 600.ms),

                  const SizedBox(height: 100),
                ],
              ),
              loading: () => const Center(
                child: Padding(
                  padding: EdgeInsets.only(top: 100),
                  child: CircularProgressIndicator(color: AppColors.primary),
                ),
              ),
              error: (_, __) => Center(
                child: Text(l10n.errorLoadingProfile,
                    style: const TextStyle(color: AppColors.textSecondaryDark)),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;

  const _InfoRow(
      {required this.icon, required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Row(
        children: [
          Icon(icon, color: AppColors.primary, size: 20),
          const SizedBox(width: 16),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: TextStyle(
                  color: AppColors.textSecondaryDark.withOpacity(0.7),
                  fontSize: 11,
                ),
              ),
              Text(
                value,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _MenuCard extends StatelessWidget {
  final List<_MenuItem> items;

  const _MenuCard({required this.items});

  @override
  Widget build(BuildContext context) {
    return GlassCard(
      child: Column(
        children: items.asMap().entries.map((e) {
          final item = e.value;
          return Column(
            children: [
              GestureDetector(
                onTap: item.onTap,
                behavior: HitTestBehavior.opaque,
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  child: Row(
                    children: [
                      Container(
                        width: 38,
                        height: 38,
                        decoration: BoxDecoration(
                          color: item.color.withOpacity(0.15),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Icon(item.icon, color: item.color, size: 20),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Text(
                          item.label,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 14,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                      Icon(
                        Icons.chevron_right_rounded,
                        color: AppColors.textSecondaryDark.withOpacity(0.5),
                        size: 20,
                      ),
                    ],
                  ),
                ),
              ),
              if (e.key < items.length - 1)
                const Divider(color: AppColors.glassBorder, height: 1),
            ],
          );
        }).toList(),
      ),
    );
  }
}

class _MenuItem {
  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;

  const _MenuItem({
    required this.icon,
    required this.label,
    required this.color,
    required this.onTap,
  });
}
