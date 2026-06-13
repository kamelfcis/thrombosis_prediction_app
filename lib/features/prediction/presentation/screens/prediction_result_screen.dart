import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/extensions/context_extensions.dart';
import '../../../../shared/widgets/glass_card.dart';
import '../../../../shared/widgets/gradient_background.dart';
import '../../../../shared/widgets/premium_button.dart';

class PredictionResultScreen extends StatefulWidget {
  final Map<String, dynamic> predictionData;

  const PredictionResultScreen({super.key, required this.predictionData});

  @override
  State<PredictionResultScreen> createState() => _PredictionResultScreenState();
}

class _PredictionResultScreenState extends State<PredictionResultScreen>
    with TickerProviderStateMixin {
  late AnimationController _gaugeController;
  late Animation<double> _gaugeAnim;

  @override
  void initState() {
    super.initState();
    final score =
        (widget.predictionData['risk_score'] as num?)?.toDouble() ?? 0;
    _gaugeController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    );
    _gaugeAnim =
        Tween<double>(begin: 0, end: score / 100).animate(
      CurvedAnimation(parent: _gaugeController, curve: Curves.easeOutCubic),
    );
    _gaugeController.forward();
  }

  @override
  void dispose() {
    _gaugeController.dispose();
    super.dispose();
  }

  Color get _riskColor {
    final level = widget.predictionData['risk_level'] as String? ?? 'low';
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

  LinearGradient get _riskGradient {
    final level = widget.predictionData['risk_level'] as String? ?? 'low';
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

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final riskLevel =
        widget.predictionData['risk_level'] as String? ?? 'unknown';
    final aiConfidence =
        (widget.predictionData['ai_confidence'] as num?)?.toDouble() ?? 0;
    final aiExplanation =
        widget.predictionData['ai_explanation'] as String? ?? '';
    final recommendations =
        widget.predictionData['recommendations'] as String? ?? '';

    return Scaffold(
      backgroundColor: AppColors.backgroundDark,
      body: GradientBackground(
        showOrbs: true,
        child: SafeArea(
          child: Column(
            children: [
              // Header
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
                child: Row(
                  children: [
                    IconButton(
                      icon: const Icon(Icons.arrow_back_ios_rounded,
                          color: Colors.white),
                      onPressed: () => context.pop(),
                    ),
                    Expanded(
                      child: Text(
                        l10n.aiPredictionResult,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 18,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.share_rounded, color: Colors.white),
                      onPressed: () {},
                    ),
                  ],
                ),
              ),

              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: Column(
                    children: [
                      const SizedBox(height: 16),

                      // Hero gauge card
                      GlowCard(
                        gradient: _riskGradient,
                        glowColor: _riskColor,
                        glowRadius: 40,
                        child: Column(
                          children: [
                            // Animated gauge
                            AnimatedBuilder(
                              animation: _gaugeAnim,
                              builder: (context, _) {
                                return CustomPaint(
                                  size: const Size(180, 100),
                                  painter: _SemiCircleGaugePainter(
                                    progress: _gaugeAnim.value,
                                    color: _riskColor,
                                  ),
                                );
                              },
                            ),
                            const SizedBox(height: 8),
                            AnimatedBuilder(
                              animation: _gaugeAnim,
                              builder: (context, _) => Text(
                                '${(_gaugeAnim.value * 100).toInt()}%',
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 48,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            ),
                            Text(
                              l10n.riskScore,
                              style: TextStyle(
                                color: Colors.white.withOpacity(0.7),
                                fontSize: 14,
                              ),
                            ),
                            const SizedBox(height: 16),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 24, vertical: 8),
                              decoration: BoxDecoration(
                                color: Colors.white.withOpacity(0.2),
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: Text(
                                l10n.riskLevelLabel(riskLevel),
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 18,
                                  fontWeight: FontWeight.w800,
                                  letterSpacing: 3,
                                ),
                              ),
                            ),
                            const SizedBox(height: 16),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                _StatBadge(
                                    label: l10n.aiConfidenceLabel,
                                    value: '${aiConfidence.toInt()}%'),
                                const SizedBox(width: 16),
                                _StatBadge(
                                    label: l10n.analysis,
                                    value: l10n.complete),
                              ],
                            ),
                          ],
                        ),
                      ).animate().fadeIn(duration: 600.ms).scale(
                            begin: const Offset(0.9, 0.9),
                          ),

                      const SizedBox(height: 24),

                      // Key metrics
                      _KeyMetricsCard(data: widget.predictionData),

                      const SizedBox(height: 24),

                      // AI Explanation
                      if (aiExplanation.isNotEmpty) ...[
                        _AIExplanationCard(explanation: aiExplanation),
                        const SizedBox(height: 24),
                      ],

                      // Recommendations
                      if (recommendations.isNotEmpty) ...[
                        _RecommendationsCard(recommendations: recommendations),
                        const SizedBox(height: 24),
                      ],

                      // Action buttons
                      PremiumButton(
                        text: l10n.newPrediction,
                        onPressed: () => context.pushReplacement('/prediction'),
                        isOutlined: true,
                      ).animate().fadeIn(delay: 800.ms),

                      const SizedBox(height: 12),

                      PremiumButton(
                        text: l10n.goToDashboard,
                        onPressed: () => context.go('/home'),
                      ).animate().fadeIn(delay: 900.ms),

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
}

class _SemiCircleGaugePainter extends CustomPainter {
  final double progress;
  final Color color;

  _SemiCircleGaugePainter({required this.progress, required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final cx = size.width / 2;
    final cy = size.height;
    final radius = size.width / 2;

    final bgPaint = Paint()
      ..color = Colors.white.withOpacity(0.2)
      ..strokeWidth = 10
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    canvas.drawArc(
      Rect.fromCircle(center: Offset(cx, cy), radius: radius - 5),
      pi,
      pi,
      false,
      bgPaint,
    );

    final fgPaint = Paint()
      ..color = Colors.white
      ..strokeWidth = 10
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    canvas.drawArc(
      Rect.fromCircle(center: Offset(cx, cy), radius: radius - 5),
      pi,
      pi * progress,
      false,
      fgPaint,
    );

    // Tick marks
    final tickPaint = Paint()
      ..color = Colors.white.withOpacity(0.3)
      ..strokeWidth = 2;

    for (int i = 0; i <= 10; i++) {
      final angle = pi + (pi * i / 10);
      final x1 = cx + cos(angle) * (radius - 18);
      final y1 = cy + sin(angle) * (radius - 18);
      final x2 = cx + cos(angle) * (radius - 5);
      final y2 = cy + sin(angle) * (radius - 5);
      canvas.drawLine(Offset(x1, y1), Offset(x2, y2), tickPaint);
    }
  }

  @override
  bool shouldRepaint(_SemiCircleGaugePainter old) =>
      old.progress != progress;
}

class _StatBadge extends StatelessWidget {
  final String label;
  final String value;

  const _StatBadge({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.white.withOpacity(0.2)),
      ),
      child: Column(
        children: [
          Text(
            value,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 16,
              fontWeight: FontWeight.w700,
            ),
          ),
          Text(
            label,
            style: TextStyle(
              color: Colors.white.withOpacity(0.7),
              fontSize: 11,
            ),
          ),
        ],
      ),
    );
  }
}

class _KeyMetricsCard extends StatelessWidget {
  final Map<String, dynamic> data;

  const _KeyMetricsCard({required this.data});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final metrics = [
      _Metric(
        l10n.bloodPressure,
        '${data['blood_pressure_systolic'] ?? '--'}/${data['blood_pressure_diastolic'] ?? '--'} mmHg',
        Icons.water_drop_rounded,
        AppColors.secondary,
      ),
      _Metric(
        l10n.dDimerShort,
        '${data['d_dimer'] ?? '--'} μg/mL',
        Icons.biotech_rounded,
        AppColors.accent,
      ),
      _Metric(
        l10n.cholesterol.split(' ').first,
        '${data['cholesterol'] ?? '--'} mg/dL',
        Icons.opacity_rounded,
        AppColors.riskModerate,
      ),
      _Metric(
        'SpO2',
        '${data['oxygen_level'] ?? '--'}%',
        Icons.air_rounded,
        AppColors.riskLow,
      ),
      _Metric(
        l10n.heartRate,
        '${data['heart_rate'] ?? '--'} bpm',
        Icons.favorite_rounded,
        AppColors.riskCritical,
      ),
      _Metric(
        'BMI',
        data['bmi'] != null
            ? (data['bmi'] as num).toStringAsFixed(1)
            : '--',
        Icons.monitor_weight_rounded,
        AppColors.primary,
      ),
    ];

    return GlassCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            l10n.keyMetrics,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 16,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 16),
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 3,
              childAspectRatio: 1.0,
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
            ),
            itemCount: metrics.length,
            itemBuilder: (context, i) {
              final m = metrics[i];
              return Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: m.color.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: m.color.withOpacity(0.3)),
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(m.icon, color: m.color, size: 16),
                    const SizedBox(height: 2),
                    Text(
                      m.value,
                      textAlign: TextAlign.center,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    Text(
                      m.label,
                      textAlign: TextAlign.center,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: AppColors.textSecondaryDark.withOpacity(0.7),
                        fontSize: 8,
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        ],
      ),
    ).animate().fadeIn(delay: 300.ms).slideY(begin: 0.2, end: 0);
  }
}

class _Metric {
  final String label;
  final String value;
  final IconData icon;
  final Color color;

  const _Metric(this.label, this.value, this.icon, this.color);
}

class _AIExplanationCard extends StatelessWidget {
  final String explanation;

  const _AIExplanationCard({required this.explanation});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return GlassCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [AppColors.primary, AppColors.secondary],
                  ),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(Icons.psychology_rounded,
                    color: Colors.white, size: 20),
              ),
              const SizedBox(width: 12),
              Text(
                l10n.aiExplanation,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Text(
            explanation,
            style: TextStyle(
              color: AppColors.textSecondaryDark.withOpacity(0.9),
              fontSize: 13,
              height: 1.7,
            ),
          ),
        ],
      ),
    ).animate().fadeIn(delay: 500.ms).slideY(begin: 0.2, end: 0);
  }
}

class _RecommendationsCard extends StatelessWidget {
  final String recommendations;

  const _RecommendationsCard({required this.recommendations});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final lines = recommendations
        .split('\n')
        .where((l) => l.trim().isNotEmpty)
        .toList();

    return GlassCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [AppColors.riskLow, AppColors.secondary],
                  ),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(Icons.checklist_rounded,
                    color: Colors.white, size: 20),
              ),
              const SizedBox(width: 12),
              Text(
                l10n.recommendations,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          ...lines.asMap().entries.map(
            (e) => Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 22,
                    height: 22,
                    margin: const EdgeInsets.only(right: 10, top: 1),
                    decoration: BoxDecoration(
                      color: AppColors.riskLow.withOpacity(0.2),
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Center(
                      child: Text(
                        '${e.key + 1}',
                        style: const TextStyle(
                          color: AppColors.riskLow,
                          fontSize: 10,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ),
                  Expanded(
                    child: Text(
                      e.value.replaceFirst(RegExp(r'^\d+[\.\)]\s*'), ''),
                      style: TextStyle(
                        color: AppColors.textSecondaryDark.withOpacity(0.9),
                        fontSize: 13,
                        height: 1.5,
                      ),
                    ),
                  ),
                ],
              ).animate(delay: Duration(milliseconds: e.key * 60)).fadeIn().slideX(begin: 0.1, end: 0),
            ),
          ),
        ],
      ),
    ).animate().fadeIn(delay: 600.ms).slideY(begin: 0.2, end: 0);
  }
}
