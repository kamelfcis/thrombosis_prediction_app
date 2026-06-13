import 'dart:io';

import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:timezone/data/latest_all.dart' as tz_data;
import 'package:timezone/timezone.dart' as tz;

import 'supabase_service.dart';

/// Schedules, cancels, and syncs local notifications for Supabase reminders.
class ReminderNotificationService {
  ReminderNotificationService._();
  static final ReminderNotificationService instance =
      ReminderNotificationService._();

  static const _prefsKeyEnabled = 'reminder_notifications_enabled';
  static const _androidChannelId = 'reminder_notifications';
  static const _androidChannelName = 'Reminders';
  static const _androidChannelDescription =
      'Medication and health checkup reminders';

  final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();
  bool _initialized = false;

  Future<void> initialize() async {
    if (_initialized) return;

    tz_data.initializeTimeZones();
    try {
      final timeZoneName = await FlutterTimezone.getLocalTimezone();
      tz.setLocalLocation(tz.getLocation(timeZoneName));
    } catch (_) {
      tz.setLocalLocation(tz.UTC);
    }

    const androidSettings =
        AndroidInitializationSettings('@mipmap/ic_launcher');
    const iosSettings = DarwinInitializationSettings(
      requestAlertPermission: false,
      requestBadgePermission: false,
      requestSoundPermission: false,
    );

    await _plugin.initialize(
      const InitializationSettings(
        android: androidSettings,
        iOS: iosSettings,
      ),
    );

    if (Platform.isAndroid) {
      await _plugin
          .resolvePlatformSpecificImplementation<
              AndroidFlutterLocalNotificationsPlugin>()
          ?.createNotificationChannel(
            const AndroidNotificationChannel(
              _androidChannelId,
              _androidChannelName,
              description: _androidChannelDescription,
              importance: Importance.high,
            ),
          );
    }

    _initialized = true;
  }

  Future<bool> get isEnabled async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_prefsKeyEnabled) ?? true;
  }

  Future<void> setEnabled(bool enabled) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_prefsKeyEnabled, enabled);
    if (!enabled) {
      await cancelAllReminders();
    } else if (SupabaseService.isAuthenticated) {
      await syncPendingReminders();
    }
  }

  /// Requests platform notification permissions (Android 13+ and iOS).
  Future<bool> requestPermissions() async {
    if (!_initialized) await initialize();

    var granted = true;

    if (Platform.isAndroid) {
      final android = _plugin.resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin>();
      final notificationsGranted =
          await android?.requestNotificationsPermission();
      if (notificationsGranted != null) {
        granted = notificationsGranted;
      }
      await android?.requestExactAlarmsPermission();

      final status = await Permission.notification.status;
      if (!status.isGranted) {
        final result = await Permission.notification.request();
        granted = result.isGranted;
      }
    }

    if (Platform.isIOS) {
      final ios = _plugin.resolvePlatformSpecificImplementation<
          IOSFlutterLocalNotificationsPlugin>();
      final iosGranted = await ios?.requestPermissions(
        alert: true,
        badge: true,
        sound: true,
      );
      if (iosGranted != null) {
        granted = iosGranted;
      }
    }

    return granted;
  }

  Future<bool> hasPermission() async {
    if (!_initialized) await initialize();

    if (Platform.isAndroid) {
      final android = _plugin.resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin>();
      final enabled = await android?.areNotificationsEnabled();
      if (enabled != null) return enabled;
      return Permission.notification.isGranted;
    }

    if (Platform.isIOS) {
      final ios = _plugin.resolvePlatformSpecificImplementation<
          IOSFlutterLocalNotificationsPlugin>();
      final settings = await ios?.checkPermissions();
      return settings?.isEnabled ?? false;
    }

    return true;
  }

  int notificationIdFor(String reminderId) =>
      reminderId.hashCode.abs() % 2147483647;

  DateTime? _scheduledDateTime(Map<String, dynamic> reminder) {
    final reminderTimeRaw = reminder['reminder_time'];
    if (reminderTimeRaw == null) return null;

    final reminderTime = DateTime.parse(reminderTimeRaw.toString()).toLocal();
    final notifyBeforeMins = reminder['notify_before_mins'] as int? ?? 15;
    return reminderTime.subtract(Duration(minutes: notifyBeforeMins));
  }

  bool _shouldSchedule(Map<String, dynamic> reminder) {
    final isCompleted = reminder['is_completed'] as bool? ?? false;
    final isActive = reminder['is_active'] as bool? ?? true;
    if (isCompleted || !isActive) return false;

    final scheduledAt = _scheduledDateTime(reminder);
    if (scheduledAt == null) return false;

    final isRecurring = reminder['is_recurring'] as bool? ?? false;
    if (!isRecurring && scheduledAt.isBefore(DateTime.now())) {
      return false;
    }

    final recurrenceEndRaw = reminder['recurrence_end_date'];
    if (isRecurring && recurrenceEndRaw != null) {
      final endDate = DateTime.parse(recurrenceEndRaw.toString());
      if (DateTime.now().isAfter(endDate.add(const Duration(days: 1)))) {
        return false;
      }
    }

    return true;
  }

  DateTimeComponents? _recurrenceMatch(String? pattern) {
    switch (pattern) {
      case 'daily':
        return DateTimeComponents.time;
      case 'weekly':
        return DateTimeComponents.dayOfWeekAndTime;
      case 'monthly':
        return DateTimeComponents.dayOfMonthAndTime;
      default:
        return null;
    }
  }

  NotificationDetails _notificationDetails() {
    return const NotificationDetails(
      android: AndroidNotificationDetails(
        _androidChannelId,
        _androidChannelName,
        channelDescription: _androidChannelDescription,
        importance: Importance.high,
        priority: Priority.high,
        icon: '@mipmap/ic_launcher',
      ),
      iOS: DarwinNotificationDetails(
        presentAlert: true,
        presentBadge: true,
        presentSound: true,
      ),
    );
  }

  String _notificationBody(
    Map<String, dynamic> reminder,
    int notifyBeforeMins,
  ) {
    final description = reminder['description'] as String?;
    if (description != null && description.trim().isNotEmpty) {
      return description.trim();
    }
    if (notifyBeforeMins > 0) {
      return 'Due in $notifyBeforeMins minutes';
    }
    return reminder['title'] as String? ?? 'Reminder';
  }

  Future<void> scheduleReminder(Map<String, dynamic> reminder) async {
    if (!_initialized) await initialize();
    if (!await isEnabled) return;

    final reminderId = reminder['id']?.toString();
    if (reminderId == null) return;

    if (!_shouldSchedule(reminder)) {
      await cancelReminder(reminderId);
      return;
    }

    final scheduledAt = _scheduledDateTime(reminder)!;
    final title = reminder['title'] as String? ?? 'Reminder';
    final notifyBeforeMins = reminder['notify_before_mins'] as int? ?? 15;
    final body = _notificationBody(reminder, notifyBeforeMins);
    final isRecurring = reminder['is_recurring'] as bool? ?? false;
    final pattern = reminder['recurrence_pattern'] as String?;
    final notificationId = notificationIdFor(reminderId);
    final tzScheduledTime = tz.TZDateTime.from(scheduledAt, tz.local);

    await cancelReminder(reminderId);

    if (isRecurring) {
      final matchComponents = _recurrenceMatch(pattern);
      if (matchComponents != null) {
        await _plugin.zonedSchedule(
          notificationId,
          title,
          body,
          tzScheduledTime,
          _notificationDetails(),
          androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
          uiLocalNotificationDateInterpretation:
              UILocalNotificationDateInterpretation.absoluteTime,
          matchDateTimeComponents: matchComponents,
          payload: reminderId,
        );
        return;
      }
    }

    await _plugin.zonedSchedule(
      notificationId,
      title,
      body,
      tzScheduledTime,
      _notificationDetails(),
      androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
      uiLocalNotificationDateInterpretation:
          UILocalNotificationDateInterpretation.absoluteTime,
      payload: reminderId,
    );
  }

  Future<void> cancelReminder(String reminderId) async {
    await _plugin.cancel(notificationIdFor(reminderId));
  }

  Future<void> cancelAllReminders() async {
    await _plugin.cancelAll();
  }

  Future<List<Map<String, dynamic>>> fetchPendingReminders() async {
    final userId = SupabaseService.currentUserId;
    if (userId == null) return [];

    final data = await SupabaseService.remindersTable
        .select()
        .eq('user_id', userId)
        .eq('is_active', true)
        .eq('is_completed', false);

    return List<Map<String, dynamic>>.from(data);
  }

  /// Reconcile all pending Supabase reminders with the OS scheduler.
  Future<void> syncPendingReminders() async {
    if (!_initialized) await initialize();

    if (!SupabaseService.isAuthenticated) return;
    if (!await isEnabled) {
      await cancelAllReminders();
      return;
    }

    await requestPermissions();
    await cancelAllReminders();

    final reminders = await fetchPendingReminders();
    for (final reminder in reminders) {
      await scheduleReminder(reminder);
    }
  }
}
