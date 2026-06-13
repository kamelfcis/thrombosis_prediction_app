import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/extensions/context_extensions.dart';
import '../../../services/supabase_service.dart';
import '../../../shared/widgets/glass_card.dart';
import '../../../shared/widgets/gradient_background.dart';

final analyticsDataProvider =
    FutureProvider<List<Map<String, dynamic>>>((ref) async {
  final userId = SupabaseService.currentUserId;
  if (userId == null) return [];
  final data = await SupabaseService.predictionsTable
      .select('risk_score, risk_level, created_at')
      .eq('user_id', userId)
      .order('created_at', ascending: true)
      .limit(30);
  return List<Map<String, dynamic>>.from(data);
});

final healthLogsAnalyticsProvider =
    FutureProvider<List<Map<String, dynamic>>>((ref) async {
  final userId = SupabaseService.currentUserId;
  if (userId == null) return [];
  final data = await SupabaseService.healthLogsTable
      .select()
      .eq('user_id', userId)
      .order('created_at', ascending: true)
      .limit(14);
  return List<Map<String, dynamic>>.from(data);
});

class AnalyticsScreen extends ConsumerWidget {
  const AnalyticsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final predictionsAsync = ref.watch(analyticsDataProvider);
    final healthAsync = ref.watch(healthLogsAnalyticsProvider);

    return Scaffold(
      backgroundColor: AppColors.backgroundDark,
      body: GradientBackground(
        showOrbs: true,
        child: SafeArea(
          child: CustomScrollView(
            slivers: [
              SliverAppBar(
                backgroundColor: Colors.transparent,
                floating: true,
                title: Text(
                  l10n.healthAnalytics,
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                actions: [
                  TextButton(
                    onPressed: () {},
                    child: Text(l10n.export,
                        style: const TextStyle(color: AppColors.primary)),
                  ),
                ],
              ),
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    children: [
                      // Risk score trend chart
                      predictionsAsync.when(
                        data: (predictions) => _RiskTrendChart(
                          data: predictions,
                        ),
                        loading: () => const SizedBox(
                          height: 220,
                          child: Center(
                            child: CircularProgressIndicator(
                              color: AppColors.primary,
                            ),
                          ),
                        ),
                        error: (_, __) => const SizedBox.shrink(),
                      ).animate().fadeIn(duration: 600.ms),

                      const SizedBox(height: 20),

                      // Stats row
                      predictionsAsync.when(
                        data: (predictions) =>
                            _StatsRow(predictions: predictions),
                        loading: () => const SizedBox.shrink(),
                        error: (_, __) => const SizedBox.shrink(),
                      ).animate().fadeIn(delay: 200.ms),

                      const SizedBox(height: 20),

                      // Risk distribution pie chart
                      predictionsAsync.when(
                        data: (predictions) => predictions.isNotEmpty
                            ? _RiskDistributionCard(data: predictions)
                            : const SizedBox.shrink(),
                        loading: () => const SizedBox.shrink(),
                        error: (_, __) => const SizedBox.shrink(),
                      ).animate().fadeIn(delay: 400.ms),

                      const SizedBox(height: 20),

                      // Heart rate & BP trend
                      healthAsync.when(
                        data: (logs) =>
                            logs.isNotEmpty ? _VitalsTrend(logs: logs) : const SizedBox.shrink(),
                        loading: () => const SizedBox.shrink(),
                        error: (_, __) => const SizedBox.shrink(),
                      ).animate().fadeIn(delay: 600.ms),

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

class _RiskTrendChart extends StatelessWidget {
  final List<Map<String, dynamic>> data;

  const _RiskTrendChart({required this.data});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    if (data.isEmpty) {
      return GlassCard(
        height: 220,
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.show_chart_rounded, color: AppColors.primary, size: 50),
              const SizedBox(height: 12),
              Text(
                l10n.noPredictionDataYet,
                style: const TextStyle(color: AppColors.textSecondaryDark),
              ),
            ],
          ),
        ),
      );
    }

    final spots = data.asMap().entries.map((e) {
      final score = (e.value['risk_score'] as num?)?.toDouble() ?? 0;
      return FlSpot(e.key.toDouble(), score);
    }).toList();

    return GlassCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            l10n.riskScoreTrend,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 16,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 20),
          SizedBox(
            height: 150,
            child: LineChart(
              LineChartData(
                gridData: FlGridData(
                  show: true,
                  drawVerticalLine: false,
                  horizontalInterval: 25,
                  getDrawingHorizontalLine: (value) => FlLine(
                    color: Colors.white.withOpacity(0.05),
                    strokeWidth: 1,
                  ),
                ),
                titlesData: FlTitlesData(
                  leftTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      reservedSize: 40,
                      interval: 25,
                      getTitlesWidget: (value, meta) => Text(
                        '${value.toInt()}%',
                        style: TextStyle(
                          color: AppColors.textSecondaryDark.withOpacity(0.5),
                          fontSize: 10,
                        ),
                      ),
                    ),
                  ),
                  rightTitles: const AxisTitles(
                      sideTitles: SideTitles(showTitles: false)),
                  topTitles: const AxisTitles(
                      sideTitles: SideTitles(showTitles: false)),
                  bottomTitles: const AxisTitles(
                      sideTitles: SideTitles(showTitles: false)),
                ),
                borderData: FlBorderData(show: false),
                minY: 0,
                maxY: 100,
                lineBarsData: [
                  LineChartBarData(
                    spots: spots,
                    isCurved: true,
                    gradient: const LinearGradient(
                      colors: [AppColors.primary, AppColors.secondary],
                    ),
                    barWidth: 3,
                    isStrokeCapRound: true,
                    dotData: FlDotData(
                      show: spots.length < 15,
                      getDotPainter: (spot, _, __, ___) =>
                          FlDotCirclePainter(
                        radius: 4,
                        color: AppColors.primary,
                        strokeWidth: 2,
                        strokeColor: Colors.white,
                      ),
                    ),
                    belowBarData: BarAreaData(
                      show: true,
                      gradient: LinearGradient(
                        colors: [
                          AppColors.primary.withOpacity(0.3),
                          AppColors.primary.withOpacity(0.0),
                        ],
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                      ),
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
}

class _StatsRow extends StatelessWidget {
  final List<Map<String, dynamic>> predictions;

  const _StatsRow({required this.predictions});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    if (predictions.isEmpty) return const SizedBox.shrink();

    final avgScore = predictions.isEmpty
        ? 0.0
        : predictions
                .map((p) => (p['risk_score'] as num?)?.toDouble() ?? 0)
                .reduce((a, b) => a + b) /
            predictions.length;

    final maxScore = predictions.isEmpty
        ? 0.0
        : predictions
            .map((p) => (p['risk_score'] as num?)?.toDouble() ?? 0)
            .reduce((a, b) => a > b ? a : b);

    final _ = predictions
        .where((p) => p['risk_level'] == 'critical' || p['risk_level'] == 'high')
        .length;

    return Row(
      children: [
        Expanded(
          child: _StatCard(
            label: l10n.avgScore,
            value: '${avgScore.toStringAsFixed(1)}%',
            icon: Icons.analytics_rounded,
            color: AppColors.primary,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _StatCard(
            label: l10n.maxScore,
            value: '${maxScore.toStringAsFixed(1)}%',
            icon: Icons.trending_up_rounded,
            color: AppColors.riskHigh,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _StatCard(
            label: l10n.totalTests,
            value: '${predictions.length}',
            icon: Icons.biotech_rounded,
            color: AppColors.secondary,
          ),
        ),
      ],
    );
  }
}

class _StatCard extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;
  final Color color;

  const _StatCard({
    required this.label,
    required this.value,
    required this.icon,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return GlassCard(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: color, size: 22),
          const SizedBox(height: 8),
          Text(
            value,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 20,
              fontWeight: FontWeight.w700,
            ),
          ),
          Text(
            label,
            style: TextStyle(
              color: AppColors.textSecondaryDark.withOpacity(0.7),
              fontSize: 11,
            ),
          ),
        ],
      ),
    );
  }
}

class _RiskDistributionCard extends StatelessWidget {
  final List<Map<String, dynamic>> data;

  const _RiskDistributionCard({required this.data});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final countMap = <String, int>{};
    for (final p in data) {
      final level = p['risk_level'] as String? ?? 'unknown';
      countMap[level] = (countMap[level] ?? 0) + 1;
    }

    final colors = {
      'low': AppColors.riskLow,
      'moderate': AppColors.riskModerate,
      'high': AppColors.riskHigh,
      'critical': AppColors.riskCritical,
    };

    final sections = countMap.entries
        .where((e) => e.value > 0)
        .map(
          (e) => PieChartSectionData(
            value: e.value.toDouble(),
            color: colors[e.key] ?? AppColors.primary,
            title: '${e.value}',
            radius: 60,
            titleStyle: const TextStyle(
              color: Colors.white,
              fontSize: 14,
              fontWeight: FontWeight.w700,
            ),
          ),
        )
        .toList();

    return GlassCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            l10n.riskDistribution,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 16,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 20),
          Row(
            children: [
              SizedBox(
                height: 160,
                width: 160,
                child: PieChart(
                  PieChartData(
                    sections: sections,
                    centerSpaceRadius: 40,
                    sectionsSpace: 3,
                  ),
                ),
              ),
              const SizedBox(width: 24),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: countMap.entries.map((e) {
                    final color = colors[e.key] ?? AppColors.primary;
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: Row(
                        children: [
                          Container(
                            width: 12,
                            height: 12,
                            decoration: BoxDecoration(
                              color: color,
                              borderRadius: BorderRadius.circular(3),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              l10n.riskLevelDisplay(e.key),
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 13,
                              ),
                            ),
                          ),
                          Text(
                            '${e.value}',
                            style: TextStyle(
                              color: color,
                              fontWeight: FontWeight.w700,
                              fontSize: 14,
                            ),
                          ),
                        ],
                      ),
                    );
                  }).toList(),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _VitalsTrend extends StatelessWidget {
  final List<Map<String, dynamic>> logs;

  const _VitalsTrend({required this.logs});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final hrSpots = logs.asMap().entries
        .where((e) => e.value['heart_rate'] != null)
        .map((e) => FlSpot(
            e.key.toDouble(),
            (e.value['heart_rate'] as num).toDouble()))
        .toList();

    if (hrSpots.isEmpty) return const SizedBox.shrink();

    return GlassCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            l10n.heartRateTrend,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 16,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 20),
          SizedBox(
            height: 120,
            child: LineChart(
              LineChartData(
                gridData: const FlGridData(show: false),
                titlesData: const FlTitlesData(
                  leftTitles:
                      AxisTitles(sideTitles: SideTitles(showTitles: false)),
                  rightTitles:
                      AxisTitles(sideTitles: SideTitles(showTitles: false)),
                  topTitles:
                      AxisTitles(sideTitles: SideTitles(showTitles: false)),
                  bottomTitles:
                      AxisTitles(sideTitles: SideTitles(showTitles: false)),
                ),
                borderData: FlBorderData(show: false),
                lineBarsData: [
                  LineChartBarData(
                    spots: hrSpots,
                    isCurved: true,
                    color: AppColors.riskCritical,
                    barWidth: 2.5,
                    dotData: const FlDotData(show: false),
                    belowBarData: BarAreaData(
                      show: true,
                      color: AppColors.riskCritical.withOpacity(0.1),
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
}
