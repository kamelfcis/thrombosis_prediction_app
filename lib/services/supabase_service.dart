import 'dart:typed_data';
import 'package:supabase_flutter/supabase_flutter.dart';

class SupabaseService {
  static SupabaseClient get client => Supabase.instance.client;
  static GoTrueClient get auth => Supabase.instance.client.auth;
  static SupabaseStorageClient get storage => Supabase.instance.client.storage;
  static RealtimeClient get realtime => Supabase.instance.client.realtime;

  static User? get currentUser => auth.currentUser;
  static String? get currentUserId => auth.currentUser?.id;
  static bool get isAuthenticated => auth.currentUser != null;

  static Stream<AuthState> get authStateChanges => auth.onAuthStateChange;

  // ─── Table References ──────────────────────────────────────────
  static SupabaseQueryBuilder get usersTable =>
      client.from('users');
  static SupabaseQueryBuilder get medicalProfilesTable =>
      client.from('medical_profiles');
  static SupabaseQueryBuilder get predictionsTable =>
      client.from('thrombosis_predictions');
  static SupabaseQueryBuilder get healthLogsTable =>
      client.from('health_logs');
  static SupabaseQueryBuilder get remindersTable =>
      client.from('reminders');
  static SupabaseQueryBuilder get reportsTable =>
      client.from('reports');
  static SupabaseQueryBuilder get chatbotMessagesTable =>
      client.from('chatbot_messages');
  static SupabaseQueryBuilder get notificationsTable =>
      client.from('notifications');
  static SupabaseQueryBuilder get emergencyContactsTable =>
      client.from('emergency_contacts');
  static SupabaseQueryBuilder get doctorConsultationsTable =>
      client.from('doctor_consultations');

  // ─── RPC Functions ─────────────────────────────────────────────

  /// Complete user profile after signup
  static Future<void> completeUserProfile({
    required String fullName,
    required String gender,
    required int age,
    required double height,
    required double weight,
    String? bloodType,
    String? phone,
  }) async {
    await client.rpc('complete_user_profile', params: {
      'p_full_name': fullName,
      'p_gender': gender,
      'p_age': age,
      'p_height': height,
      'p_weight': weight,
      'p_blood_type': bloodType,
      'p_phone': phone,
    });
  }

  /// Update medical profile
  static Future<void> updateMedicalProfile({
    required String smokingStatus,
    required bool diabetes,
    required bool hypertension,
    required bool heartDisease,
    required bool previousThrombosis,
    required bool familyHistory,
    String? medications,
    String? surgeries,
    String? allergies,
  }) async {
    await client.rpc('update_medical_profile', params: {
      'p_smoking_status': smokingStatus,
      'p_diabetes': diabetes,
      'p_hypertension': hypertension,
      'p_heart_disease': heartDisease,
      'p_prev_thrombosis': previousThrombosis,
      'p_family_history': familyHistory,
      'p_medications': medications,
      'p_surgeries': surgeries,
      'p_allergies': allergies,
    });
  }

  /// Log health vitals
  static Future<String?> logHealthVitals({
    int? bpSystolic,
    int? bpDiastolic,
    int? heartRate,
    double? oxygen,
    double? weight,
    double? temperature,
    double? bloodGlucose,
    int? steps,
    double? sleepHours,
    String? mood,
    String? notes,
  }) async {
    final result = await client.rpc('log_health_vitals', params: {
      'p_bp_sys': bpSystolic,
      'p_bp_dia': bpDiastolic,
      'p_heart_rate': heartRate,
      'p_oxygen': oxygen,
      'p_weight': weight,
      'p_temperature': temperature,
      'p_glucose': bloodGlucose,
      'p_steps': steps,
      'p_sleep_hours': sleepHours,
      'p_mood': mood,
      'p_notes': notes,
    });
    return result?.toString();
  }

  /// Mark notification as read
  static Future<void> markNotificationRead(String notificationId) async {
    await client.rpc('mark_notification_read', params: {
      'notification_id': notificationId,
    });
  }

  /// Mark all notifications as read
  static Future<void> markAllNotificationsRead() async {
    await client.rpc('mark_all_notifications_read');
  }

  /// Get user health summary
  static Future<Map<String, dynamic>?> getUserHealthSummary() async {
    final userId = currentUserId;
    if (userId == null) return null;
    final result = await client.rpc('get_user_health_summary', params: {
      'p_user_id': userId,
    });
    if (result is List && result.isNotEmpty) {
      return Map<String, dynamic>.from(result.first);
    }
    return null;
  }

  /// Get risk trend data
  static Future<List<Map<String, dynamic>>> getRiskTrend({int days = 30}) async {
    final userId = currentUserId;
    if (userId == null) return [];
    final result = await client.rpc('get_risk_trend', params: {
      'p_user_id': userId,
      'p_days': days,
    });
    if (result is List) {
      return List<Map<String, dynamic>>.from(result);
    }
    return [];
  }

  // ─── Storage Helpers ───────────────────────────────────────────

  /// Upload avatar and return public URL
  static Future<String?> uploadAvatar(
      String filePath, Uint8List fileBytes) async {
    final userId = currentUserId;
    if (userId == null) return null;
    final path = '$userId/avatar.jpg';
    await storage.from('avatars').uploadBinary(
          path,
          fileBytes,
          fileOptions: const FileOptions(
            contentType: 'image/jpeg',
            upsert: true,
          ),
        );
    return storage.from('avatars').getPublicUrl(path);
  }

  /// Upload PDF report and return URL
  static Future<String?> uploadReport(
      String reportName, Uint8List pdfBytes) async {
    final userId = currentUserId;
    if (userId == null) return null;
    final path = '$userId/$reportName';
    await storage.from('reports').uploadBinary(
          path,
          pdfBytes,
          fileOptions: const FileOptions(
            contentType: 'application/pdf',
            upsert: true,
          ),
        );
    return await storage.from('reports').createSignedUrl(path, 3600);
  }

  // ─── Realtime Helpers ──────────────────────────────────────────

  /// Subscribe to realtime notifications
  static RealtimeChannel subscribeToNotifications(
    String userId,
    void Function(Map<String, dynamic>) onInsert,
  ) {
    return client
        .channel('notifications:$userId')
        .onPostgresChanges(
          event: PostgresChangeEvent.insert,
          schema: 'public',
          table: 'notifications',
          filter: PostgresChangeFilter(
            type: PostgresChangeFilterType.eq,
            column: 'user_id',
            value: userId,
          ),
          callback: (payload) {
            if (payload.newRecord.isNotEmpty) {
              onInsert(payload.newRecord);
            }
          },
        )
        .subscribe();
  }

  /// Subscribe to realtime health log updates
  static RealtimeChannel subscribeToHealthLogs(
    String userId,
    void Function(Map<String, dynamic>) onInsert,
  ) {
    return client
        .channel('health_logs:$userId')
        .onPostgresChanges(
          event: PostgresChangeEvent.insert,
          schema: 'public',
          table: 'health_logs',
          filter: PostgresChangeFilter(
            type: PostgresChangeFilterType.eq,
            column: 'user_id',
            value: userId,
          ),
          callback: (payload) {
            if (payload.newRecord.isNotEmpty) {
              onInsert(payload.newRecord);
            }
          },
        )
        .subscribe();
  }
}
