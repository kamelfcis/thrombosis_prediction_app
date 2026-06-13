class AppConstants {
  AppConstants._();

  static const String appName = 'Thrombosis Prediction';
  static const String appNameAr = 'نظام التنبؤ بالتخثر';
  static const String appVersion = '1.0.0';

  // Supabase
  static const String supabaseUrl = String.fromEnvironment(
    'SUPABASE_URL',
    defaultValue: '',
  );
  static const String supabaseAnonKey = String.fromEnvironment(
    'SUPABASE_ANON_KEY',
    defaultValue: '',
  );

  // Gemini
  static const String geminiBaseUrl =
      'https://generativelanguage.googleapis.com/v1beta';
  static const String geminiModel = 'gemini-2.5-flash';

  // Hive Boxes
  static const String userBox = 'user_box';
  static const String settingsBox = 'settings_box';
  static const String predictionsBox = 'predictions_box';
  static const String healthLogsBox = 'health_logs_box';
  static const String chatBox = 'chat_box';

  // Shared Prefs Keys
  static const String themeKey = 'theme_mode';
  static const String languageKey = 'language';
  static const String onboardingKey = 'onboarding_done';
  static const String biometricKey = 'biometric_enabled';

  // Timeouts
  static const Duration connectTimeout = Duration(seconds: 30);
  static const Duration receiveTimeout = Duration(seconds: 60);

  // Pagination
  static const int pageSize = 20;

  // Risk Levels
  static const String riskLow = 'low';
  static const String riskModerate = 'moderate';
  static const String riskHigh = 'high';
  static const String riskCritical = 'critical';
}
