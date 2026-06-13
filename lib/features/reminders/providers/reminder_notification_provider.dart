import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../services/reminder_notification_service.dart';

final reminderNotificationServiceProvider =
    Provider<ReminderNotificationService>(
  (ref) => ReminderNotificationService.instance,
);

final reminderNotificationsEnabledProvider =
    FutureProvider<bool>((ref) async {
  return ReminderNotificationService.instance.isEnabled;
});

final reminderNotificationPermissionProvider =
    FutureProvider<bool>((ref) async {
  return ReminderNotificationService.instance.hasPermission();
});
