import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/extensions/context_extensions.dart';
import '../../../services/supabase_service.dart';
import '../../../shared/widgets/glass_card.dart';
import '../../../shared/widgets/gradient_background.dart';
import '../../../shared/widgets/premium_button.dart';

final reportsProvider =
    FutureProvider<List<Map<String, dynamic>>>((ref) async {
  final userId = SupabaseService.currentUserId;
  if (userId == null) return [];
  final data = await SupabaseService.reportsTable
      .select()
      .eq('user_id', userId)
      .order('generated_at', ascending: false);
  return List<Map<String, dynamic>>.from(data);
});

class ReportsScreen extends ConsumerWidget {
  const ReportsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final reportsAsync = ref.watch(reportsProvider);

    return Scaffold(
      backgroundColor: AppColors.backgroundDark,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        title: Text(l10n.myReports,
            style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700)),
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: GradientBackground(
        showOrbs: false,
        child: Column(
          children: [
            // Generate report button
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
              child: PremiumButton(
                text: l10n.generateNewReport,
                onPressed: () async {
                  // Show generating dialog
                  showDialog(
                    context: context,
                    barrierDismissible: false,
                    builder: (ctx) => AlertDialog(
                      backgroundColor: AppColors.surfaceDark,
                      content: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const CircularProgressIndicator(
                            color: AppColors.primary,
                          ),
                          const SizedBox(height: 16),
                          Text(
                            l10n.generatingAiReport,
                            style: const TextStyle(color: Colors.white),
                          ),
                        ],
                      ),
                    ),
                  );
                  await Future.delayed(const Duration(seconds: 2));
                  if (context.mounted) Navigator.of(context).pop();
                },
                prefixIcon: const Icon(Icons.auto_awesome_rounded,
                    color: Colors.white, size: 18),
              ),
            ),

            Expanded(
              child: reportsAsync.when(
                data: (reports) => reports.isEmpty
                    ? Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Icon(Icons.assessment_rounded,
                                color: AppColors.primary, size: 60),
                            const SizedBox(height: 16),
                            Text(
                              l10n.noReportsYet,
                              style: const TextStyle(
                                  color: Colors.white, fontSize: 16),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              l10n.generateFirstReport,
                              style: TextStyle(
                                color: AppColors.textSecondaryDark
                                    .withOpacity(0.7),
                                fontSize: 13,
                              ),
                            ),
                          ],
                        ),
                      )
                    : ListView.builder(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 20, vertical: 8),
                        itemCount: reports.length,
                        itemBuilder: (context, i) {
                          final r = reports[i];
                          final date = r['generated_at'] != null
                              ? DateTime.parse(r['generated_at'])
                              : null;

                          return GlassCard(
                            margin: const EdgeInsets.only(bottom: 12),
                            padding: const EdgeInsets.all(16),
                            onTap: () {},
                            child: Row(
                              children: [
                                Container(
                                  width: 50,
                                  height: 50,
                                  decoration: BoxDecoration(
                                    gradient: const LinearGradient(
                                      colors: [
                                        AppColors.primary,
                                        AppColors.secondary
                                      ],
                                    ),
                                    borderRadius: BorderRadius.circular(14),
                                  ),
                                  child: const Icon(Icons.picture_as_pdf_rounded,
                                      color: Colors.white, size: 26),
                                ),
                                const SizedBox(width: 14),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        r['title'] ?? 'Medical Report',
                                        style: const TextStyle(
                                          color: Colors.white,
                                          fontSize: 14,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                      if (date != null)
                                        Text(
                                          '${date.day}/${date.month}/${date.year}',
                                          style: TextStyle(
                                            color:
                                                AppColors.textSecondaryDark
                                                    .withOpacity(0.6),
                                            fontSize: 12,
                                          ),
                                        ),
                                      if (r['report_type'] != null)
                                        Container(
                                          margin:
                                              const EdgeInsets.only(top: 6),
                                          padding: const EdgeInsets.symmetric(
                                              horizontal: 8, vertical: 3),
                                          decoration: BoxDecoration(
                                            color: AppColors.primary
                                                .withOpacity(0.1),
                                            borderRadius:
                                                BorderRadius.circular(6),
                                            border: Border.all(
                                                color: AppColors.primary
                                                    .withOpacity(0.3)),
                                          ),
                                          child: Text(
                                            (r['report_type'] as String)
                                                .toUpperCase(),
                                            style: const TextStyle(
                                              color: AppColors.primary,
                                              fontSize: 10,
                                              fontWeight: FontWeight.w600,
                                            ),
                                          ),
                                        ),
                                    ],
                                  ),
                                ),
                                IconButton(
                                  icon: const Icon(Icons.download_rounded,
                                      color: AppColors.primary),
                                  onPressed: () {},
                                ),
                              ],
                            ),
                          ).animate(delay: Duration(milliseconds: i * 80)).fadeIn();
                        },
                      ),
                loading: () => const Center(
                  child: CircularProgressIndicator(color: AppColors.primary),
                ),
                error: (_, __) => const Center(
                  child: Text('Failed to load reports',
                      style: TextStyle(
                          color: AppColors.textSecondaryDark)),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
