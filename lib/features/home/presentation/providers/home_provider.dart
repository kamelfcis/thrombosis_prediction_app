import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../services/supabase_service.dart';

// User profile
final userProfileProvider = FutureProvider<Map<String, dynamic>?>((ref) async {
  final userId = SupabaseService.currentUserId;
  if (userId == null) return null;
  try {
    final data = await SupabaseService.usersTable
        .select()
        .eq('id', userId)
        .maybeSingle();
    return data != null ? Map<String, dynamic>.from(data) : null;
  } catch (_) {
    return null;
  }
});

// Medical profile
final medicalProfileProvider = FutureProvider<Map<String, dynamic>?>((ref) async {
  final userId = SupabaseService.currentUserId;
  if (userId == null) return null;
  try {
    final data = await SupabaseService.medicalProfilesTable
        .select()
        .eq('user_id', userId)
        .maybeSingle();
    return data != null ? Map<String, dynamic>.from(data) : null;
  } catch (_) {
    return null;
  }
});

// Recent predictions
final recentPredictionsProvider =
    FutureProvider<List<Map<String, dynamic>>>((ref) async {
  final userId = SupabaseService.currentUserId;
  if (userId == null) return [];
  try {
    final data = await SupabaseService.predictionsTable
        .select()
        .eq('user_id', userId)
        .order('created_at', ascending: false)
        .limit(5);
    return List<Map<String, dynamic>>.from(data);
  } catch (_) {
    return [];
  }
});

// Latest health log
final latestHealthLogProvider =
    FutureProvider<Map<String, dynamic>?>((ref) async {
  final userId = SupabaseService.currentUserId;
  if (userId == null) return null;
  try {
    final data = await SupabaseService.healthLogsTable
        .select()
        .eq('user_id', userId)
        .order('created_at', ascending: false)
        .limit(1)
        .maybeSingle();
    return data != null ? Map<String, dynamic>.from(data) : null;
  } catch (_) {
    return null;
  }
});

// Unread notifications count
final unreadNotificationsCountProvider = FutureProvider<int>((ref) async {
  final userId = SupabaseService.currentUserId;
  if (userId == null) return 0;
  try {
    final data = await SupabaseService.notificationsTable
        .select('id')
        .eq('user_id', userId)
        .eq('is_read', false);
    return (data as List).length;
  } catch (_) {
    return 0;
  }
});

// Health summary (using RPC)
final healthSummaryProvider =
    FutureProvider<Map<String, dynamic>?>((ref) async {
  try {
    return await SupabaseService.getUserHealthSummary();
  } catch (_) {
    return null;
  }
});

// Realtime notifications notifier
class RealtimeNotifier extends StateNotifier<List<Map<String, dynamic>>> {
  RealtimeNotifier() : super([]) {
    _subscribe();
  }

  dynamic _channel;

  void _subscribe() {
    final userId = SupabaseService.currentUserId;
    if (userId == null) return;
    _channel = SupabaseService.subscribeToNotifications(userId, (notification) {
      state = [notification, ...state];
    });
  }

  @override
  void dispose() {
    _channel?.unsubscribe();
    super.dispose();
  }
}

final realtimeNotificationsProvider =
    StateNotifierProvider<RealtimeNotifier, List<Map<String, dynamic>>>(
  (ref) => RealtimeNotifier(),
);
