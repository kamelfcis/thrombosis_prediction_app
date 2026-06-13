import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/extensions/context_extensions.dart';
import '../../../../services/reminder_notification_service.dart';
import '../../../../services/supabase_service.dart';
import '../../../../shared/widgets/glass_card.dart';
import '../../../../shared/widgets/gradient_background.dart';
import '../../providers/reminder_notification_provider.dart';

final remindersProvider =
    FutureProvider<List<Map<String, dynamic>>>((ref) async {
  final userId = SupabaseService.currentUserId;
  if (userId == null) return [];
  final data = await SupabaseService.remindersTable
      .select()
      .eq('user_id', userId)
      .order('reminder_time', ascending: true);
  return List<Map<String, dynamic>>.from(data);
});

class RemindersScreen extends ConsumerWidget {
  const RemindersScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final remindersAsync = ref.watch(remindersProvider);
    final notificationService = ref.watch(reminderNotificationServiceProvider);

    return Scaffold(
      backgroundColor: AppColors.backgroundDark,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        title: Text(l10n.reminders,
            style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700)),
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showAddReminderSheet(context, ref, notificationService),
        backgroundColor: AppColors.primary,
        icon: const Icon(Icons.add_rounded, color: Colors.white),
        label: Text(l10n.addReminder,
            style: const TextStyle(color: Colors.white)),
      ),
      body: GradientBackground(
        showOrbs: false,
        child: remindersAsync.when(
          data: (reminders) => reminders.isEmpty
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(Icons.alarm_rounded,
                          color: AppColors.primary, size: 60),
                      const SizedBox(height: 16),
                      Text(l10n.noRemindersSet,
                          style: const TextStyle(color: Colors.white, fontSize: 16)),
                      const SizedBox(height: 8),
                      Text(l10n.addMedicationReminders,
                          style: const TextStyle(
                              color: AppColors.textSecondaryDark,
                              fontSize: 13)),
                    ],
                  ),
                )
              : ListView.builder(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 100),
                  itemCount: reminders.length,
                  itemBuilder: (context, i) {
                    final r = reminders[i];
                    final isCompleted = r['is_completed'] as bool? ?? false;
                    final time = r['reminder_time'] != null
                        ? DateTime.parse(r['reminder_time'].toString()).toLocal()
                        : null;

                    return Dismissible(
                      key: ValueKey(r['id']),
                      direction: DismissDirection.endToStart,
                      background: Container(
                        margin: const EdgeInsets.only(bottom: 12),
                        alignment: Alignment.centerRight,
                        padding: const EdgeInsets.only(right: 24),
                        decoration: BoxDecoration(
                          color: AppColors.riskHigh.withOpacity(0.85),
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: const Icon(Icons.delete_rounded, color: Colors.white),
                      ),
                      onDismissed: (_) async {
                        final reminderId = r['id'].toString();
                        await SupabaseService.remindersTable
                            .delete()
                            .eq('id', reminderId);
                        await notificationService.cancelReminder(reminderId);
                        ref.invalidate(remindersProvider);
                      },
                      child: GlassCard(
                        margin: const EdgeInsets.only(bottom: 12),
                        padding: const EdgeInsets.all(16),
                        child: Row(
                          children: [
                            Container(
                              width: 50,
                              height: 50,
                              decoration: BoxDecoration(
                                color: _getTypeColor(r['reminder_type'])
                                    .withOpacity(0.15),
                                borderRadius: BorderRadius.circular(14),
                              ),
                              child: Icon(
                                _getTypeIcon(r['reminder_type']),
                                color: _getTypeColor(r['reminder_type']),
                                size: 24,
                              ),
                            ),
                            const SizedBox(width: 14),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    r['title'] ?? 'Reminder',
                                    style: TextStyle(
                                      color: Colors.white,
                                      fontSize: 14,
                                      fontWeight: FontWeight.w600,
                                      decoration: isCompleted
                                          ? TextDecoration.lineThrough
                                          : null,
                                    ),
                                  ),
                                  if (r['description'] != null &&
                                      (r['description'] as String).isNotEmpty)
                                    Text(
                                      r['description'],
                                      style: TextStyle(
                                        color: AppColors.textSecondaryDark
                                            .withOpacity(0.7),
                                        fontSize: 12,
                                      ),
                                    ),
                                  if (time != null)
                                    Row(
                                      children: [
                                        const Icon(Icons.access_time_rounded,
                                            color: AppColors.primary, size: 12),
                                        const SizedBox(width: 4),
                                        Text(
                                          '${time.hour.toString().padLeft(2, '0')}:${time.minute.toString().padLeft(2, '0')} - ${time.day}/${time.month}/${time.year}',
                                          style: const TextStyle(
                                            color: AppColors.primary,
                                            fontSize: 11,
                                          ),
                                        ),
                                      ],
                                    ),
                                ],
                              ),
                            ),
                            Checkbox(
                              value: isCompleted,
                              onChanged: (v) async {
                                if (v == null) return;
                                final reminderId = r['id'].toString();
                                await SupabaseService.remindersTable
                                    .update({'is_completed': v})
                                    .eq('id', reminderId);

                                final updated = Map<String, dynamic>.from(r)
                                  ..['is_completed'] = v;
                                if (v) {
                                  await notificationService
                                      .cancelReminder(reminderId);
                                } else {
                                  await notificationService
                                      .requestPermissions();
                                  await notificationService
                                      .scheduleReminder(updated);
                                }
                                ref.invalidate(remindersProvider);
                              },
                              activeColor: AppColors.riskLow,
                              shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(6)),
                            ),
                          ],
                        ),
                      ).animate(delay: Duration(milliseconds: i * 80)).fadeIn(),
                    );
                  },
                ),
          loading: () => const Center(
            child: CircularProgressIndicator(color: AppColors.primary),
          ),
          error: (_, __) => const Center(
            child: Text('Failed to load reminders',
                style: TextStyle(color: AppColors.textSecondaryDark)),
          ),
        ),
      ),
    );
  }

  Color _getTypeColor(String? type) {
    switch (type) {
      case 'medication':
        return AppColors.riskHigh;
      case 'checkup':
        return AppColors.secondary;
      case 'exercise':
        return AppColors.riskLow;
      case 'hydration':
        return AppColors.accent;
      default:
        return AppColors.primary;
    }
  }

  IconData _getTypeIcon(String? type) {
    switch (type) {
      case 'medication':
        return Icons.medication_rounded;
      case 'checkup':
        return Icons.medical_services_rounded;
      case 'exercise':
        return Icons.fitness_center_rounded;
      case 'hydration':
        return Icons.water_drop_rounded;
      default:
        return Icons.alarm_rounded;
    }
  }

  Future<void> _showAddReminderSheet(
    BuildContext context,
    WidgetRef ref,
    ReminderNotificationService notificationService,
  ) async {
    final titleCtrl = TextEditingController();
    final descCtrl = TextEditingController();
    String type = 'medication';
    DateTime selectedTime = DateTime.now().add(const Duration(minutes: 20));

    if (!context.mounted) return;

    showModalBottomSheet(
      context: context,
      backgroundColor: AppColors.backgroundDark2,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setSheetState) {
          return Padding(
            padding: EdgeInsets.only(
              left: 24,
              right: 24,
              top: 24,
              bottom: MediaQuery.of(ctx).viewInsets.bottom + 24,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'New Reminder',
                  style: TextStyle(
                      color: Colors.white,
                      fontSize: 18,
                      fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 20),
                TextField(
                  controller: titleCtrl,
                  style: const TextStyle(color: Colors.white),
                  decoration: InputDecoration(
                    labelText: 'Title',
                    labelStyle:
                        const TextStyle(color: AppColors.textSecondaryDark),
                    filled: true,
                    fillColor: AppColors.surfaceDark.withOpacity(0.5),
                    border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide.none),
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: descCtrl,
                  style: const TextStyle(color: Colors.white),
                  decoration: InputDecoration(
                    labelText: 'Description (optional)',
                    labelStyle:
                        const TextStyle(color: AppColors.textSecondaryDark),
                    filled: true,
                    fillColor: AppColors.surfaceDark.withOpacity(0.5),
                    border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide.none),
                  ),
                ),
                const SizedBox(height: 12),
                OutlinedButton.icon(
                  onPressed: () async {
                    final date = await showDatePicker(
                      context: ctx,
                      initialDate: selectedTime,
                      firstDate: DateTime.now(),
                      lastDate: DateTime.now().add(const Duration(days: 365)),
                    );
                    if (date == null || !ctx.mounted) return;

                    final time = await showTimePicker(
                      context: ctx,
                      initialTime: TimeOfDay.fromDateTime(selectedTime),
                    );
                    if (time == null) return;

                    setSheetState(() {
                      selectedTime = DateTime(
                        date.year,
                        date.month,
                        date.day,
                        time.hour,
                        time.minute,
                      );
                    });
                  },
                  icon: const Icon(Icons.calendar_today_rounded,
                      color: AppColors.primary, size: 18),
                  label: Text(
                    '${selectedTime.day}/${selectedTime.month}/${selectedTime.year} '
                    '${selectedTime.hour.toString().padLeft(2, '0')}:'
                    '${selectedTime.minute.toString().padLeft(2, '0')}',
                    style: const TextStyle(color: Colors.white),
                  ),
                  style: OutlinedButton.styleFrom(
                    minimumSize: const Size(double.infinity, 48),
                    side: const BorderSide(color: AppColors.glassBorder),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12)),
                  ),
                ),
                const SizedBox(height: 20),
                ElevatedButton.icon(
                  onPressed: () async {
                    if (titleCtrl.text.trim().isEmpty) return;
                    final userId = SupabaseService.currentUserId;
                    if (userId == null) return;

                    final granted =
                        await notificationService.requestPermissions();
                    if (!granted && ctx.mounted) {
                      ScaffoldMessenger.of(ctx).showSnackBar(
                        const SnackBar(
                          content: Text(
                            'Notification permission is required for reminders.',
                          ),
                        ),
                      );
                      return;
                    }

                    final inserted =
                        await SupabaseService.remindersTable.insert({
                      'user_id': userId,
                      'title': titleCtrl.text.trim(),
                      'description': descCtrl.text.trim(),
                      'reminder_type': type,
                      'reminder_time': selectedTime.toUtc().toIso8601String(),
                    }).select().single();

                    await notificationService.scheduleReminder(
                      Map<String, dynamic>.from(inserted),
                    );

                    ref.invalidate(remindersProvider);
                    ref.invalidate(reminderNotificationPermissionProvider);
                    if (ctx.mounted) Navigator.of(ctx).pop();
                  },
                  icon: const Icon(Icons.save_rounded, color: Colors.white),
                  label: const Text('Save Reminder',
                      style: TextStyle(color: Colors.white)),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    minimumSize: const Size(double.infinity, 50),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14)),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
