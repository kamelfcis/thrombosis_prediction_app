import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/extensions/context_extensions.dart';
import '../../../core/providers/locale_provider.dart';
import '../../../shared/widgets/glass_card.dart';
import '../../../shared/widgets/gradient_background.dart';
import '../../reminders/providers/reminder_notification_provider.dart';
import '../../../services/reminder_notification_service.dart';

final themeModeProvider = StateProvider<ThemeMode>((ref) => ThemeMode.dark);

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final themeMode = ref.watch(themeModeProvider);
    final locale = ref.watch(localeProvider);
    final reminderNotificationsAsync =
        ref.watch(reminderNotificationsEnabledProvider);

    return Scaffold(
      backgroundColor: AppColors.backgroundDark,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        title: Text(l10n.settings,
            style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700)),
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: GradientBackground(
        showOrbs: false,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            children: [
              _SettingsSection(
                title: l10n.appearance,
                items: [
                  _SettingsTile(
                    icon: Icons.dark_mode_rounded,
                    label: l10n.darkMode,
                    trailing: Switch(
                      value: themeMode == ThemeMode.dark,
                      onChanged: (v) => ref.read(themeModeProvider.notifier).state =
                          v ? ThemeMode.dark : ThemeMode.light,
                      activeThumbColor: AppColors.primary,
                    ),
                  ),
                  _SettingsTile(
                    icon: Icons.language_rounded,
                    label: l10n.language,
                    trailing: DropdownButton<String>(
                      value: locale.languageCode,
                      dropdownColor: AppColors.surfaceDark,
                      underline: const SizedBox(),
                      style: const TextStyle(color: Colors.white, fontSize: 14),
                      items: [
                        DropdownMenuItem(value: 'en', child: Text(l10n.english)),
                        DropdownMenuItem(value: 'ar', child: Text(l10n.arabic)),
                      ],
                      onChanged: (v) {
                        if (v != null) {
                          ref.read(localeProvider.notifier).setLanguage(v);
                        }
                      },
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              _SettingsSection(
                title: l10n.notifications,
                items: [
                  _SettingsTile(
                    icon: Icons.notifications_rounded,
                    label: l10n.pushNotifications,
                    trailing: Switch(
                      value: true,
                      onChanged: (v) {},
                      activeThumbColor: AppColors.primary,
                    ),
                  ),
                  _SettingsTile(
                    icon: Icons.alarm_rounded,
                    label: l10n.reminderNotifications,
                    trailing: reminderNotificationsAsync.when(
                      data: (enabled) => Switch(
                        value: enabled,
                        onChanged: (v) async {
                          await ReminderNotificationService.instance
                              .setEnabled(v);
                          ref.invalidate(reminderNotificationsEnabledProvider);
                        },
                        activeThumbColor: AppColors.primary,
                      ),
                      loading: () => const SizedBox(
                        width: 24,
                        height: 24,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      ),
                      error: (_, __) => Switch(
                        value: true,
                        onChanged: (v) async {
                          await ReminderNotificationService.instance
                              .setEnabled(v);
                          ref.invalidate(reminderNotificationsEnabledProvider);
                        },
                        activeThumbColor: AppColors.primary,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              _SettingsSection(
                title: l10n.security,
                items: [
                  _SettingsTile(
                    icon: Icons.fingerprint_rounded,
                    label: l10n.biometricLogin,
                    trailing: Switch(
                      value: false,
                      onChanged: (v) {},
                      activeThumbColor: AppColors.primary,
                    ),
                  ),
                  _SettingsTile(
                    icon: Icons.lock_rounded,
                    label: l10n.changePassword,
                    trailing: const Icon(Icons.chevron_right_rounded,
                        color: AppColors.textSecondaryDark),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              _SettingsSection(
                title: l10n.about,
                items: [
                  _SettingsTile(
                    icon: Icons.info_rounded,
                    label: l10n.appVersion,
                    trailing: Text(
                      '1.0.0',
                      style: TextStyle(
                          color: AppColors.textSecondaryDark.withValues(alpha: 0.7)),
                    ),
                  ),
                  _SettingsTile(
                    icon: Icons.privacy_tip_rounded,
                    label: l10n.privacyPolicy,
                    trailing: const Icon(Icons.chevron_right_rounded,
                        color: AppColors.textSecondaryDark),
                  ),
                  _SettingsTile(
                    icon: Icons.help_rounded,
                    label: l10n.helpSupport,
                    trailing: const Icon(Icons.chevron_right_rounded,
                        color: AppColors.textSecondaryDark),
                  ),
                ],
              ),
              const SizedBox(height: 40),
            ],
          ),
        ),
      ),
    );
  }
}

class _SettingsSection extends StatelessWidget {
  final String title;
  final List<_SettingsTile> items;

  const _SettingsSection({required this.title, required this.items});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsetsDirectional.only(start: 4, bottom: 12),
          child: Text(
            title,
            style: TextStyle(
              color: AppColors.textSecondaryDark.withValues(alpha: 0.6),
              fontSize: 12,
              fontWeight: FontWeight.w600,
              letterSpacing: 1,
            ),
          ),
        ),
        GlassCard(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
          child: Column(
            children: items.asMap().entries.map((e) {
              return Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    child: Row(
                      children: [
                        Icon(e.value.icon,
                            color: AppColors.primary, size: 20),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Text(
                            e.value.label,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 14,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                        e.value.trailing,
                      ],
                    ),
                  ),
                  if (e.key < items.length - 1)
                    const Divider(color: AppColors.glassBorder, height: 1),
                ],
              );
            }).toList(),
          ),
        ),
      ],
    );
  }
}

class _SettingsTile {
  final IconData icon;
  final String label;
  final Widget trailing;

  const _SettingsTile({
    required this.icon,
    required this.label,
    required this.trailing,
  });
}
