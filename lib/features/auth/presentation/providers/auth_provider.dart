import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../../../services/supabase_service.dart';

// ── Auth state stream ──────────────────────────────────────────────────
final authStateProvider = StreamProvider<AuthState>((ref) {
  return SupabaseService.authStateChanges;
});

// ── Current user ──────────────────────────────────────────────────────
final currentUserProvider = Provider<User?>((ref) {
  return SupabaseService.currentUser;
});

// ── Sign-up result model ───────────────────────────────────────────────
enum SignUpResult { success, emailConfirmationRequired, failed }

// ── Auth Notifier ──────────────────────────────────────────────────────
class AuthNotifier extends StateNotifier<AsyncValue<void>> {
  AuthNotifier() : super(const AsyncValue.data(null));

  Future<bool> signIn({
    required String email,
    required String password,
  }) async {
    state = const AsyncValue.loading();
    try {
      final response = await SupabaseService.auth.signInWithPassword(
        email: email.trim(),
        password: password,
      );
      if (response.user != null) {
        state = const AsyncValue.data(null);
        return true;
      }
      state = AsyncValue.error(
          'Login failed. Please check your credentials.', StackTrace.current);
      return false;
    } on AuthException catch (e) {
      state = AsyncValue.error(e.message, StackTrace.current);
      return false;
    } catch (e, stack) {
      state = AsyncValue.error(e.toString(), stack);
      return false;
    }
  }

  /// Returns [SignUpResult] to differentiate between success states.
  Future<SignUpResult> signUpWithResult({
    required String email,
    required String password,
    required String fullName,
    String? phone,
  }) async {
    state = const AsyncValue.loading();
    try {
      final response = await SupabaseService.auth.signUp(
        email: email.trim(),
        password: password,
        data: {
          'full_name': fullName,
          if (phone != null && phone.isNotEmpty) 'phone': phone,
        },
      );

      if (response.user == null) {
        state = AsyncValue.error('Registration failed.', StackTrace.current);
        return SignUpResult.failed;
      }

      // Session is null when email confirmation is required
      if (response.session == null) {
        state = const AsyncValue.data(null);
        return SignUpResult.emailConfirmationRequired;
      }

      // Session exists → auto-confirmed, user is signed in
      // The DB trigger already created users + medical_profiles rows.
      // Try upsert as fallback (trigger may be async on cold start).
      try {
        await Future.delayed(const Duration(milliseconds: 300));
        await SupabaseService.usersTable.upsert({
          'id': response.user!.id,
          'full_name': fullName,
          'email': email.trim(),
          if (phone != null && phone.isNotEmpty) 'phone': phone,
        });
      } catch (_) {
        // Trigger already handled it — ignore upsert errors
      }

      state = const AsyncValue.data(null);
      return SignUpResult.success;
    } on AuthException catch (e) {
      state = AsyncValue.error(e.message, StackTrace.current);
      return SignUpResult.failed;
    } catch (e, stack) {
      state = AsyncValue.error(e.toString(), stack);
      return SignUpResult.failed;
    }
  }

  /// Legacy wrapper kept for compatibility
  Future<bool> signUp({
    required String email,
    required String password,
    required String fullName,
    String? phone,
  }) async {
    final result = await signUpWithResult(
      email: email,
      password: password,
      fullName: fullName,
      phone: phone,
    );
    return result != SignUpResult.failed;
  }

  Future<void> signOut() async {
    try {
      await SupabaseService.auth.signOut();
    } catch (_) {}
    state = const AsyncValue.data(null);
  }

  Future<bool> resetPassword(String email) async {
    state = const AsyncValue.loading();
    try {
      await SupabaseService.auth.resetPasswordForEmail(
        email.trim(),
        redirectTo: 'io.thrombosis.app://reset-password',
      );
      state = const AsyncValue.data(null);
      return true;
    } on AuthException catch (e) {
      state = AsyncValue.error(e.message, StackTrace.current);
      return false;
    } catch (e, stack) {
      state = AsyncValue.error(e.toString(), stack);
      return false;
    }
  }

  String? get errorMessage {
    return state.whenOrNull(error: (e, _) => e.toString());
  }
}

final authNotifierProvider =
    StateNotifierProvider<AuthNotifier, AsyncValue<void>>(
  (ref) => AuthNotifier(),
);
