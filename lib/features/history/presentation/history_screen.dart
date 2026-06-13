import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/extensions/context_extensions.dart';
import '../../../services/supabase_service.dart';
import '../../../shared/widgets/glass_card.dart';
import '../../../shared/widgets/gradient_background.dart';

final historyProvider =
    FutureProvider<List<Map<String, dynamic>>>((ref) async {
  final userId = SupabaseService.currentUserId;
  if (userId == null) return [];
  final data = await SupabaseService.predictionsTable
      .select()
      .eq('user_id', userId)
      .order('created_at', ascending: false);
  return List<Map<String, dynamic>>.from(data);
});

class HistoryScreen extends ConsumerWidget {
  const HistoryScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final historyAsync = ref.watch(historyProvider);

    return Scaffold(
      backgroundColor: AppColors.backgroundDark,
      body: GradientBackground(
        showOrbs: false,
        child: SafeArea(
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      l10n.predictionHistory,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 20,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.filter_list_rounded,
                          color: AppColors.primary),
                      onPressed: () {},
                    ),
                  ],
                ),
              ),
              Expanded(
                child: historyAsync.when(
                  data: (history) => history.isEmpty
                      ? Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              const Icon(Icons.history_rounded,
                                  color: AppColors.primary, size: 60),
                              const SizedBox(height: 16),
                              Text(
                                l10n.noPredictionHistory,
                                style: const TextStyle(
                                    color: Colors.white, fontSize: 16),
                              ),
                              const SizedBox(height: 8),
                              Text(
                                l10n.runFirstTest,
                                style: const TextStyle(
                                  color: AppColors.textSecondaryDark,
                                  fontSize: 13,
                                ),
                              ),
                            ],
                          ),
                        )
                      : ListView.builder(
                          padding: const EdgeInsets.symmetric(horizontal: 16),
                          itemCount: history.length,
                          itemBuilder: (context, i) {
                            final p = history[i];
                            return _HistoryItem(prediction: p, index: i);
                          },
                        ),
                  loading: () => const Center(
                    child: CircularProgressIndicator(color: AppColors.primary),
                  ),
                  error: (e, _) => Center(
                    child: Text('Error: $e',
                        style:
                            const TextStyle(color: AppColors.textSecondaryDark)),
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

class _HistoryItem extends StatelessWidget {
  final Map<String, dynamic> prediction;
  final int index;

  const _HistoryItem({required this.prediction, required this.index});

  Color get _riskColor {
    switch (prediction['risk_level']) {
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

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final riskScore = (prediction['risk_score'] as num?)?.toDouble() ?? 0;
    final riskLevel = prediction['risk_level'] as String? ?? '--';
    final date = prediction['created_at'] != null
        ? DateTime.parse(prediction['created_at'])
        : null;

    return GestureDetector(
      onTap: () => context.push('/prediction-result', extra: prediction),
      child: GlassCard(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            SizedBox(
              width: 56,
              height: 56,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  CircularProgressIndicator(
                    value: riskScore / 100,
                    strokeWidth: 4,
                    backgroundColor: _riskColor.withOpacity(0.2),
                    valueColor: AlwaysStoppedAnimation<Color>(_riskColor),
                    strokeCap: StrokeCap.round,
                  ),
                  Text(
                    '${riskScore.toInt()}%',
                    style: TextStyle(
                      color: _riskColor,
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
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
                      color: _riskColor,
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 1,
                    ),
                  ),
                  const SizedBox(height: 4),
                  if (date != null)
                    Text(
                      '${date.day}/${date.month}/${date.year} at ${date.hour.toString().padLeft(2, '0')}:${date.minute.toString().padLeft(2, '0')}',
                      style: TextStyle(
                        color: AppColors.textSecondaryDark.withOpacity(0.7),
                        fontSize: 12,
                      ),
                    ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      _MiniChip(
                        label:
                            'BP: ${prediction['blood_pressure_systolic'] ?? '--'}/${prediction['blood_pressure_diastolic'] ?? '--'}',
                        color: AppColors.secondary,
                      ),
                      const SizedBox(width: 6),
                      _MiniChip(
                        label: 'HR: ${prediction['heart_rate'] ?? '--'} bpm',
                        color: AppColors.riskCritical,
                      ),
                    ],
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
      ).animate(delay: Duration(milliseconds: index * 60)).fadeIn().slideX(begin: 0.1, end: 0),
    );
  }
}

class _MiniChip extends StatelessWidget {
  final String label;
  final Color color;

  const _MiniChip({required this.label, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: color,
          fontSize: 10,
          fontWeight: FontWeight.w500,
        ),
      ),
    );
  }
}
