import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../features/auth/presentation/screens/email_confirmed_screen.dart';
import '../features/splash/presentation/splash_screen.dart';
import '../features/onboarding/presentation/onboarding_screen.dart';
import '../features/auth/presentation/screens/login_screen.dart';
import '../features/auth/presentation/screens/register_screen.dart';
import '../features/auth/presentation/screens/forgot_password_screen.dart';
import '../features/home/presentation/screens/home_screen.dart';
import '../features/prediction/presentation/screens/prediction_form_screen.dart';
import '../features/prediction/presentation/screens/prediction_result_screen.dart';
import '../features/analytics/presentation/analytics_screen.dart';
import '../features/history/presentation/history_screen.dart';
import '../features/chatbot/presentation/screens/chatbot_screen.dart';
import '../features/reports/presentation/reports_screen.dart';
import '../features/reminders/presentation/screens/reminders_screen.dart';
import '../features/notifications/presentation/notifications_screen.dart';
import '../features/profile/presentation/profile_screen.dart';
import '../features/settings/presentation/settings_screen.dart';
import '../features/emergency/presentation/emergency_screen.dart';
import '../features/health_log/presentation/health_log_screen.dart';
import '../shared/widgets/main_scaffold.dart';

final _rootNavigatorKey = GlobalKey<NavigatorState>();
final _shellNavigatorKey = GlobalKey<NavigatorState>();

final routerProvider = Provider<GoRouter>((ref) {
  return GoRouter(
    navigatorKey: _rootNavigatorKey,
    initialLocation: '/splash',
    debugLogDiagnostics: false,
    routes: [
      // ── Public routes ─────────────────────────────────────────
      GoRoute(
        path: '/splash',
        builder: (context, state) => const SplashScreen(),
      ),
      GoRoute(
        path: '/onboarding',
        builder: (context, state) => const OnboardingScreen(),
      ),
      GoRoute(
        path: '/login',
        builder: (context, state) => const LoginScreen(),
      ),
      GoRoute(
        path: '/register',
        builder: (context, state) => const RegisterScreen(),
      ),
      GoRoute(
        path: '/forgot-password',
        builder: (context, state) => const ForgotPasswordScreen(),
      ),

      // ── Shell routes (with bottom nav) ────────────────────────
      ShellRoute(
        navigatorKey: _shellNavigatorKey,
        builder: (context, state, child) => MainScaffold(child: child),
        routes: [
          GoRoute(
            path: '/home',
            builder: (context, state) => const HomeScreen(),
          ),
          GoRoute(
            path: '/analytics',
            builder: (context, state) => const AnalyticsScreen(),
          ),
          GoRoute(
            path: '/chatbot',
            builder: (context, state) => const ChatbotScreen(),
          ),
          GoRoute(
            path: '/history',
            builder: (context, state) => const HistoryScreen(),
          ),
          GoRoute(
            path: '/profile',
            builder: (context, state) => const ProfileScreen(),
          ),
        ],
      ),

      // ── Feature routes (full screen) ──────────────────────────
      GoRoute(
        path: '/prediction',
        builder: (context, state) => const PredictionFormScreen(),
      ),
      GoRoute(
        path: '/prediction-result',
        builder: (context, state) {
          final predictionData = state.extra as Map<String, dynamic>? ?? {};
          return PredictionResultScreen(predictionData: predictionData);
        },
      ),
      GoRoute(
        path: '/health-log',
        builder: (context, state) => const HealthLogScreen(),
      ),
      GoRoute(
        path: '/reports',
        builder: (context, state) => const ReportsScreen(),
      ),
      GoRoute(
        path: '/reminders',
        builder: (context, state) => const RemindersScreen(),
      ),
      GoRoute(
        path: '/notifications',
        builder: (context, state) => const NotificationsScreen(),
      ),
      GoRoute(
        path: '/settings',
        builder: (context, state) => const SettingsScreen(),
      ),
      GoRoute(
        path: '/emergency',
        builder: (context, state) => const EmergencyScreen(),
      ),

      // ── Deep link callback routes ──────────────────────────────
      GoRoute(
        path: '/login-callback',
        builder: (context, state) {
          // Supabase handles the token exchange automatically via
          // the Supabase Flutter SDK's deep link listener.
          // We show a confirmation success screen.
          final session = Supabase.instance.client.auth.currentSession;
          if (session != null) {
            return const EmailConfirmedScreen();
          }
          return const EmailConfirmedScreen();
        },
      ),
      GoRoute(
        path: '/reset-password',
        builder: (context, state) => const ForgotPasswordScreen(),
      ),
    ],
    errorBuilder: (context, state) => Scaffold(
      backgroundColor: const Color(0xFF0A0E27),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.error_outline_rounded,
                color: Colors.red, size: 60),
            const SizedBox(height: 16),
            Text(
              'Page not found',
              style: const TextStyle(color: Colors.white, fontSize: 18),
            ),
            TextButton(
              onPressed: () => context.go('/home'),
              child: const Text('Go Home'),
            ),
          ],
        ),
      ),
    ),
  );
});
