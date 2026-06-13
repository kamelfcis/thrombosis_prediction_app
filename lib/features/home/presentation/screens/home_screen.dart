import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:shimmer/shimmer.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/extensions/context_extensions.dart';
import '../../../../shared/widgets/glass_card.dart';
import '../../../../shared/widgets/gradient_background.dart';
import '../providers/home_provider.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final userAsync = ref.watch(userProfileProvider);
    final predictionsAsync = ref.watch(recentPredictionsProvider);
    final healthLogAsync = ref.watch(latestHealthLogProvider);
    final notifCountAsync = ref.watch(unreadNotificationsCountProvider);

    return Scaffold(
      backgroundColor: AppColors.backgroundDark,
      body: GradientBackground(
        showOrbs: true,
        child: RefreshIndicator(
          onRefresh: () async {
            ref.invalidate(userProfileProvider);
            ref.invalidate(recentPredictionsProvider);
            ref.invalidate(latestHealthLogProvider);
          },
          color: AppColors.primary,
          backgroundColor: AppColors.surfaceDark,
          child: CustomScrollView(
            slivers: [
              // App Bar
              SliverAppBar(
                floating: true,
                backgroundColor: Colors.transparent,
                expandedHeight: 0,
                flexibleSpace: null,
                title: userAsync.when(
                  data: (user) => Row(
                    children: [
                      Container(
                        width: 42,
                        height: 42,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          gradient: const LinearGradient(
                            colors: [AppColors.primary, AppColors.secondary],
                          ),
                        ),
                        child: Center(
                          child: Text(
                            (user?['full_name'] as String? ?? 'U')[0]
                                .toUpperCase(),
                            style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.w700,
                              fontSize: 18,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            l10n.goodGreetingFull(),
                            style: TextStyle(
                              color: AppColors.textSecondaryDark.withOpacity(0.7),
                              fontSize: 11,
                            ),
                          ),
                          Text(
                            user?['full_name'] ?? l10n.user,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 16,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                  loading: () => _shimmerWidget(width: 150, height: 40),
                  error: (_, __) => const Text('Hello'),
                ),
                actions: [
                  // Notification bell
                  Stack(
                    children: [
                      IconButton(
                        icon: const Icon(Icons.notifications_rounded,
                            color: Colors.white),
                        onPressed: () => context.push('/notifications'),
                      ),
                      notifCountAsync.when(
                        data: (count) => count > 0
                            ? Positioned(
                                right: 8,
                                top: 8,
                                child: Container(
                                  width: 18,
                                  height: 18,
                                  decoration: const BoxDecoration(
                                    color: AppColors.riskCritical,
                                    shape: BoxShape.circle,
                                  ),
                                  child: Center(
                                    child: Text(
                                      count > 9 ? '9+' : '$count',
                                      style: const TextStyle(
                                        color: Colors.white,
                                        fontSize: 9,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                  ),
                                ),
                              )
                            : const SizedBox.shrink(),
                        loading: () => const SizedBox.shrink(),
                        error: (_, __) => const SizedBox.shrink(),
                      ),
                    ],
                  ),
                  IconButton(
                    icon: const Icon(Icons.settings_rounded, color: Colors.white),
                    onPressed: () => context.push('/settings'),
                  ),
                  const SizedBox(width: 8),
                ],
              ),

              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Hero Risk Card
                      predictionsAsync.when(
                        data: (predictions) => _HeroRiskCard(
                          lastPrediction:
                              predictions.isNotEmpty ? predictions.first : null,
                        ),
                        loading: () => _shimmerWidget(height: 180),
                        error: (_, __) => _HeroRiskCard(lastPrediction: null),
                      ).animate().fadeIn(duration: 600.ms).slideY(begin: 0.2, end: 0),

                      const SizedBox(height: 24),

                      // Quick Actions
                      Text(
                        l10n.quickActions,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 18,
                          fontWeight: FontWeight.w700,
                        ),
                      ).animate().fadeIn(delay: 200.ms),

                      const SizedBox(height: 16),

                      _QuickActionsGrid(),

                      const SizedBox(height: 24),

                      // Vitals Row
                      healthLogAsync.when(
                        data: (log) => _VitalsRow(log: log),
                        loading: () => _shimmerWidget(height: 100),
                        error: (_, __) => _VitalsRow(log: null),
                      ).animate().fadeIn(delay: 400.ms),

                      const SizedBox(height: 24),

                      // Recent Predictions
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            l10n.recentPredictions,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 18,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          TextButton(
                            onPressed: () => context.push('/history'),
                            child: Text(
                              l10n.viewAll,
                              style: const TextStyle(color: AppColors.primary),
                            ),
                          ),
                        ],
                      ).animate().fadeIn(delay: 500.ms),

                      const SizedBox(height: 12),

                      predictionsAsync.when(
                        data: (predictions) => predictions.isEmpty
                            ? _EmptyState(
                                onTap: () => context.push('/prediction'))
                            : Column(
                                children: predictions
                                    .take(3)
                                    .toList()
                                    .asMap()
                                    .entries
                                    .map((e) => _PredictionCard(
                                          prediction: e.value,
                                          index: e.key,
                                        ))
                                    .toList(),
                              ),
                        loading: () => Column(
                          children: List.generate(
                              3, (i) => _shimmerWidget(height: 80, margin: 8)),
                        ),
                        error: (_, __) =>
                            _EmptyState(onTap: () => context.push('/prediction')),
                      ),

                      const SizedBox(height: 24),

                      // AI Insights
                      _AIInsightsCard(),

                      const SizedBox(height: 100),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _shimmerWidget({double? width, double height = 60, double margin = 0}) {
    return Shimmer.fromColors(
      baseColor: AppColors.surfaceDark,
      highlightColor: AppColors.surfaceDark2,
      child: Container(
        width: width,
        height: height,
        margin: EdgeInsets.only(bottom: margin),
        decoration: BoxDecoration(
          color: AppColors.surfaceDark,
          borderRadius: BorderRadius.circular(16),
        ),
      ),
    );
  }
}

class _HeroRiskCard extends StatelessWidget {
  final Map<String, dynamic>? lastPrediction;

  const _HeroRiskCard({this.lastPrediction});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final riskLevel = lastPrediction?['risk_level'] as String? ?? 'unknown';
    final riskScore =
        (lastPrediction?['risk_score'] as num?)?.toDouble() ?? 0.0;
    final gradient = _getRiskGradient(riskLevel);
    final color = _getRiskColor(riskLevel);

    return GlowCard(
      gradient: gradient,
      glowColor: color,
      glowRadius: 30,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    l10n.thrombosisRisk,
                    style: const TextStyle(
                      color: Colors.white70,
                      fontSize: 13,
                      letterSpacing: 1,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    lastPrediction == null
                        ? l10n.noDataYet
                        : l10n.riskLevelLabel(riskLevel),
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 26,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 1,
                    ),
                  ),
                ],
              ),
              _RiskGauge(score: riskScore, color: color),
            ],
          ),
          const SizedBox(height: 20),
          Row(
            children: [
              _StatChip(
                icon: Icons.calendar_today_rounded,
                label: lastPrediction != null
                    ? _formatDate(lastPrediction!['created_at'])
                    : l10n.startATest,
                color: Colors.white70,
              ),
              const SizedBox(width: 12),
              if (lastPrediction != null)
                _StatChip(
                  icon: Icons.psychology_rounded,
                  label: l10n.aiConfidence(
                      int.tryParse((lastPrediction!['ai_confidence'] as num?)
                              ?.toStringAsFixed(0) ??
                          '') ??
                          0),
                  color: Colors.white70,
                ),
            ],
          ),
          const SizedBox(height: 20),
          GestureDetector(
            onTap: () => context.push('/prediction'),
            child: Container(
              padding:
                  const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.15),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.white.withOpacity(0.3)),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.add_circle_outline_rounded,
                      color: Colors.white, size: 18),
                  const SizedBox(width: 8),
                  Text(
                    l10n.newPrediction,
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w600,
                      fontSize: 14,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  LinearGradient _getRiskGradient(String level) {
    switch (level) {
      case 'low':
        return AppColors.riskLowGradient;
      case 'moderate':
        return AppColors.riskModerateGradient;
      case 'high':
        return AppColors.riskHighGradient;
      case 'critical':
        return AppColors.riskCriticalGradient;
      default:
        return AppColors.primaryGradient;
    }
  }

  Color _getRiskColor(String level) {
    switch (level) {
      case 'low':
        return AppColors.riskLow;
      case 'moderate':
        return AppColors.riskModerate;
      case 'high':
        return AppColors.riskHigh;
      case 'critical':
        return AppColors.riskCritical;
      default:
        return AppColors.primary;
    }
  }

  String _formatDate(String? isoDate) {
    if (isoDate == null) return '--';
    try {
      final dt = DateTime.parse(isoDate).toLocal();
      return '${dt.day}/${dt.month}/${dt.year}';
    } catch (_) {
      return '--';
    }
  }
}

class _RiskGauge extends StatelessWidget {
  final double score;
  final Color color;

  const _RiskGauge({required this.score, required this.color});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 80,
      height: 80,
      child: Stack(
        alignment: Alignment.center,
        children: [
          CircularProgressIndicator(
            value: score / 100,
            strokeWidth: 6,
            backgroundColor: Colors.white.withOpacity(0.2),
            valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
            strokeCap: StrokeCap.round,
          ),
          Text(
            score == 0 ? '--' : '${score.toInt()}%',
            style: const TextStyle(
              color: Colors.white,
              fontSize: 14,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}

class _StatChip extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;

  const _StatChip(
      {required this.icon, required this.label, required this.color});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, color: color, size: 14),
        const SizedBox(width: 4),
        Text(label, style: TextStyle(color: color, fontSize: 12)),
      ],
    );
  }
}

class _QuickActionsGrid extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final actions = [
      _QuickAction(Icons.biotech_rounded, l10n.newTest, AppColors.primary, '/prediction'),
      _QuickAction(Icons.monitor_heart_rounded, l10n.logVitals, AppColors.secondary, '/health-log'),
      _QuickAction(Icons.chat_bubble_rounded, l10n.navAiChat, AppColors.accent, '/chatbot'),
      _QuickAction(Icons.local_hospital_rounded, l10n.emergency, AppColors.riskCritical, '/emergency'),
      _QuickAction(Icons.alarm_rounded, l10n.reminders, AppColors.riskModerate, '/reminders'),
      _QuickAction(Icons.bar_chart_rounded, l10n.navAnalytics, AppColors.riskLow, '/analytics'),
    ];

    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 3,
        childAspectRatio: 0.92,
        crossAxisSpacing: 12,
        mainAxisSpacing: 12,
      ),
      itemCount: actions.length,
      itemBuilder: (context, i) {
        final action = actions[i];
        return GestureDetector(
          onTap: () => context.push(action.route),
          child: GlassCard(
            padding: const EdgeInsets.all(12),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: action.color.withOpacity(0.15),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Icon(action.icon, color: action.color, size: 22),
                ),
                const SizedBox(height: 6),
                Text(
                  action.label,
                  textAlign: TextAlign.center,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 11,
                    height: 1.1,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ).animate(delay: Duration(milliseconds: i * 80)).fadeIn().scale(
                begin: const Offset(0.8, 0.8),
                end: const Offset(1, 1),
              ),
        );
      },
    );
  }
}

class _QuickAction {
  final IconData icon;
  final String label;
  final Color color;
  final String route;

  _QuickAction(this.icon, this.label, this.color, this.route);
}

class _VitalsRow extends StatelessWidget {
  final Map<String, dynamic>? log;

  const _VitalsRow({this.log});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Row(
      children: [
        Expanded(
          child: _VitalCard(
            icon: Icons.favorite_rounded,
            label: l10n.heartRate,
            value: log?['heart_rate']?.toString() ?? '--',
            unit: 'bpm',
            color: AppColors.riskCritical,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _VitalCard(
            icon: Icons.bloodtype_rounded,
            label: l10n.bloodPressure,
            value: log?['blood_pressure_systolic'] != null
                ? '${log!['blood_pressure_systolic']}/${log!['blood_pressure_diastolic']}'
                : '--/--',
            unit: 'mmHg',
            color: AppColors.secondary,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _VitalCard(
            icon: Icons.air_rounded,
            label: 'SpO2',
            value: log?['oxygen_level']?.toString() ?? '--',
            unit: '%',
            color: AppColors.riskLow,
          ),
        ),
      ],
    );
  }
}

class _VitalCard extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final String unit;
  final Color color;

  const _VitalCard({
    required this.icon,
    required this.label,
    required this.value,
    required this.unit,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return GlassCard(
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: color, size: 20),
          const SizedBox(height: 8),
          Text(
            value,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 18,
              fontWeight: FontWeight.w700,
            ),
          ),
          Text(
            unit,
            style: TextStyle(
              color: AppColors.textSecondaryDark.withOpacity(0.7),
              fontSize: 10,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            label,
            style: TextStyle(
              color: AppColors.textSecondaryDark.withOpacity(0.7),
              fontSize: 10,
            ),
          ),
        ],
      ),
    );
  }
}

class _PredictionCard extends StatelessWidget {
  final Map<String, dynamic> prediction;
  final int index;

  const _PredictionCard({required this.prediction, required this.index});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final riskLevel = prediction['risk_level'] as String? ?? 'unknown';
    final riskScore = (prediction['risk_score'] as num?)?.toDouble() ?? 0;
    final color = _getRiskColor(riskLevel);

    return GestureDetector(
      onTap: () => context.push('/prediction-result', extra: prediction),
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppColors.surfaceDark.withOpacity(0.7),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.glassBorder),
        ),
        child: Row(
          children: [
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: color.withOpacity(0.15),
                borderRadius: BorderRadius.circular(14),
              ),
              child: Center(
                child: Text(
                  '${riskScore.toInt()}%',
                  style: TextStyle(
                    color: color,
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    l10n.riskLevelLabel(riskLevel),
                    style: TextStyle(
                      color: color,
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 1,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    _formatDate(prediction['created_at']),
                    style: TextStyle(
                      color: AppColors.textSecondaryDark.withOpacity(0.6),
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ),
            Icon(
              Icons.chevron_right_rounded,
              color: AppColors.textSecondaryDark.withOpacity(0.5),
            ),
          ],
        ),
      ).animate(delay: Duration(milliseconds: index * 100)).fadeIn().slideX(begin: 0.2, end: 0),
    );
  }

  Color _getRiskColor(String level) {
    switch (level) {
      case 'low':
        return AppColors.riskLow;
      case 'moderate':
        return AppColors.riskModerate;
      case 'high':
        return AppColors.riskHigh;
      case 'critical':
        return AppColors.riskCritical;
      default:
        return AppColors.primary;
    }
  }

  String _formatDate(String? isoDate) {
    if (isoDate == null) return '--';
    try {
      final dt = DateTime.parse(isoDate).toLocal();
      return '${dt.day}/${dt.month}/${dt.year} ${dt.hour.toString().padLeft(2, '0')}:${dt.minute.toString().padLeft(2, '0')}';
    } catch (_) {
      return '--';
    }
  }
}

class _EmptyState extends StatelessWidget {
  final VoidCallback onTap;

  const _EmptyState({required this.onTap});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(32),
        decoration: BoxDecoration(
          color: AppColors.surfaceDark.withOpacity(0.4),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
              color: AppColors.primary.withOpacity(0.3), style: BorderStyle.solid),
        ),
        child: Column(
          children: [
            Icon(
              Icons.biotech_rounded,
              color: AppColors.primary.withOpacity(0.5),
              size: 50,
            ),
            const SizedBox(height: 16),
            Text(
              l10n.noPredictionsYet,
              style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 8),
            Text(
              l10n.tapFirstPrediction,
              textAlign: TextAlign.center,
              style: TextStyle(
                  color: AppColors.textSecondaryDark.withOpacity(0.7),
                  fontSize: 13),
            ),
          ],
        ),
      ),
    );
  }
}

class _AIInsightsCard extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return GlowCard(
      glowColor: AppColors.primary,
      gradient: const LinearGradient(
        colors: [Color(0xFF1A1060), Color(0xFF0D1642)],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      ),
      child: Row(
        children: [
          Container(
            width: 50,
            height: 50,
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [AppColors.primary, AppColors.secondary],
              ),
              borderRadius: BorderRadius.circular(15),
            ),
            child: const Icon(Icons.psychology_rounded,
                color: Colors.white, size: 28),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l10n.aiHealthAssistant,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  l10n.askHealthAnything,
                  style: TextStyle(
                    color: AppColors.textSecondaryDark.withOpacity(0.8),
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
          GestureDetector(
            onTap: () => context.go('/chatbot'),
            child: Container(
              padding:
                  const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [AppColors.primary, AppColors.secondary],
                ),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                l10n.chat,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
