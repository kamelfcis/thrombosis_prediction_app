import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'config/app_theme.dart';
import 'core/localization/app_localizations.dart';
import 'core/providers/locale_provider.dart';
import 'features/settings/presentation/settings_screen.dart';
import 'routes/app_routes.dart';
import 'services/reminder_notification_service.dart';
import 'services/supabase_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Load environment variables
  await dotenv.load(fileName: '.env');

  // Set system UI
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.light,
      systemNavigationBarColor: Colors.transparent,
    ),
  );

  SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);

  // Initialize Hive
  await Hive.initFlutter();

  // Initialize local reminder notifications
  await ReminderNotificationService.instance.initialize();

  // Initialize Supabase with deep link support
  await Supabase.initialize(
    url: dotenv.env['SUPABASE_URL'] ?? '',
    anonKey: dotenv.env['SUPABASE_ANON_KEY'] ?? '',
    realtimeClientOptions: const RealtimeClientOptions(
      logLevel: RealtimeLogLevel.info,
    ),
    // PKCE flow is default in supabase_flutter v2 – handles deep links automatically
  );

  runApp(
    const ProviderScope(
      child: ThrombosisApp(),
    ),
  );
}

class ThrombosisApp extends ConsumerStatefulWidget {
  const ThrombosisApp({super.key});

  @override
  ConsumerState<ThrombosisApp> createState() => _ThrombosisAppState();
}

class _ThrombosisAppState extends ConsumerState<ThrombosisApp> {
  @override
  void initState() {
    super.initState();
    // Listen for deep link auth events (email confirmation, password reset)
    Supabase.instance.client.auth.onAuthStateChange.listen((data) {
      final event = data.event;
      if (!mounted) return;
      final router = ref.read(routerProvider);
      if (event == AuthChangeEvent.signedIn) {
        ReminderNotificationService.instance.syncPendingReminders();
        router.go('/home');
      } else if (event == AuthChangeEvent.signedOut) {
        ReminderNotificationService.instance.cancelAllReminders();
      } else if (event == AuthChangeEvent.passwordRecovery) {
        router.go('/reset-password');
      }
    });

    if (SupabaseService.isAuthenticated) {
      ReminderNotificationService.instance.syncPendingReminders();
    }
  }

  @override
  Widget build(BuildContext context) {
    final router = ref.watch(routerProvider);
    final themeMode = ref.watch(themeModeProvider);
    final locale = ref.watch(localeProvider);
    final l10n = AppLocalizations(locale);

    return MaterialApp.router(
      title: l10n.appTitle,
      debugShowCheckedModeBanner: false,
      locale: locale,
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      theme: AppTheme.lightTheme(locale),
      darkTheme: AppTheme.darkTheme(locale),
      themeMode: themeMode,
      routerConfig: router,
      builder: (context, child) {
        return MediaQuery(
          data: MediaQuery.of(context).copyWith(
            textScaler: const TextScaler.linear(1.0),
          ),
          child: child!,
        );
      },
    );
  }
}
