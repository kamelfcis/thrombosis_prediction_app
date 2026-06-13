import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

/// App-wide localization with English and Arabic support.
class AppLocalizations {
  AppLocalizations(this.locale);

  final Locale locale;

  static const supportedLocales = [
    Locale('en'),
    Locale('ar'),
  ];

  static const localizationsDelegates = [
    AppLocalizations.delegate,
    GlobalMaterialLocalizations.delegate,
    GlobalWidgetsLocalizations.delegate,
    GlobalCupertinoLocalizations.delegate,
  ];

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  bool get isArabic => locale.languageCode == 'ar';
  String get languageCode => locale.languageCode;

  String _t(String en, String ar) => isArabic ? ar : en;

  // ── App ──────────────────────────────────────────────────────────────────
  String get appTitle => _t('Thrombosis Prediction', 'التنبؤ بالتخثر');
  String get appNameSplash => _t('THROMBOSIS', 'التخثر');
  String get appSubtitleSplash => _t('PREDICTION SYSTEM', 'نظام التنبؤ');
  String get aiPoweredHealthcare => _t('AI-Powered Healthcare', 'رعاية صحية بالذكاء الاصطناعي');
  String get loading => _t('Loading...', 'جاري التحميل...');

  // ── Common ─────────────────────────────────────────────────────────────
  String get continue_ => _t('Continue', 'متابعة');
  String get back => _t('Back', 'رجوع');
  String get skip => _t('Skip', 'تخطي');
  String get or => _t('or', 'أو');
  String get user => _t('User', 'مستخدم');
  String get notSet => _t('Not set', 'غير محدد');
  String get required => _t('Required', 'مطلوب');
  String get invalid => _t('Invalid', 'غير صالح');
  String get invalidValue => _t('Invalid value', 'قيمة غير صالحة');
  String get viewAll => _t('View All', 'عرض الكل');
  String get export => _t('Export', 'تصدير');
  String get chat => _t('Chat', 'محادثة');
  String get complete => _t('Complete', 'مكتمل');
  String get error => _t('Error', 'خطأ');
  String get reminder => _t('Reminder', 'تذكير');

  // ── Navigation ───────────────────────────────────────────────────────────
  String get navHome => _t('Home', 'الرئيسية');
  String get navAnalytics => _t('Analytics', 'التحليلات');
  String get navAiChat => _t('AI Chat', 'المساعد الذكي');
  String get navProfile => _t('Profile', 'الملف الشخصي');

  // ── Greetings ────────────────────────────────────────────────────────────
  String greeting(String period) {
    switch (period) {
      case 'morning':
        return _t('Morning', 'صباح');
      case 'afternoon':
        return _t('Afternoon', 'مساء');
      case 'evening':
        return _t('Evening', 'مساء');
      default:
        return period;
    }
  }

  String goodGreeting(String period) =>
      _t('Good $period', isArabic ? 'صباح/مساء الخير' : 'Good $period');

  String greetingPeriod() {
    final hour = DateTime.now().hour;
    if (hour < 12) return greeting('morning');
    if (hour < 17) return greeting('afternoon');
    return greeting('evening');
  }

  String goodGreetingFull() {
    final hour = DateTime.now().hour;
    if (isArabic) {
      if (hour < 12) return 'صباح الخير';
      if (hour < 17) return 'مساء الخير';
      return 'مساء الخير';
    }
    if (hour < 12) return 'Good Morning';
    if (hour < 17) return 'Good Afternoon';
    return 'Good Evening';
  }

  // ── Onboarding ───────────────────────────────────────────────────────────
  String get getStarted => _t('Get Started', 'ابدأ الآن');
  String get alreadyHaveAccount => _t('Already have an account? ', 'لديك حساب بالفعل؟ ');
  String get signIn => _t('Sign In', 'تسجيل الدخول');

  String onboardingTitle(int index) {
    const en = [
      'AI-Powered Thrombosis\nPrediction',
      'Track Your Health\nin Real Time',
      'Get Smart Medical\nRecommendations',
    ];
    const ar = [
      'التنبؤ بتخثر الدم\nبالذكاء الاصطناعي',
      'تتبع صحتك\nفي الوقت الفعلي',
      'احصل على توصيات\nطبية ذكية',
    ];
    return isArabic ? ar[index] : en[index];
  }

  String onboardingSubtitle(int index) {
    const en = [
      'Advanced AI analyzes your health data to predict thrombosis risk with high accuracy.',
      'Monitor vital signs, blood pressure, oxygen levels, and more with beautiful analytics.',
      'Receive personalized AI-generated health advice, reminders, and emergency support.',
    ];
    const ar = [
      'يحلل الذكاء الاصطناعي المتقدم بياناتك الصحية للتنبؤ بخطر التخثر بدقة عالية.',
      'راقب العلامات الحيوية وضغط الدم ومستويات الأكسجين والمزيد مع تحليلات جميلة.',
      'احصل على نصائح صحية مخصصة بالذكاء الاصطناعي وتذكيرات ودعم طوارئ.',
    ];
    return isArabic ? ar[index] : en[index];
  }

  // ── Auth ─────────────────────────────────────────────────────────────────
  String get welcomeBack => _t('Welcome Back', 'مرحباً بعودتك');
  String get signInSubtitle => _t('Sign in to your health account', 'سجّل الدخول إلى حسابك الصحي');
  String get emailAddress => _t('Email Address', 'البريد الإلكتروني');
  String get emailHint => _t('your@email.com', 'your@email.com');
  String get password => _t('Password', 'كلمة المرور');
  String get rememberMe => _t('Remember me', 'تذكرني');
  String get forgotPassword => _t('Forgot Password?', 'نسيت كلمة المرور؟');
  String get continueWithGoogle => _t('Continue with Google', 'المتابعة مع Google');
  String get dontHaveAccount => _t("Don't have an account? ", 'ليس لديك حساب؟ ');
  String get createAccount => _t('Create Account', 'إنشاء حساب');
  String get loginFailed => _t('Login failed. Please try again.', 'فشل تسجيل الدخول. حاول مرة أخرى.');
  String get emailRequired => _t('Email is required', 'البريد الإلكتروني مطلوب');
  String get enterValidEmail => _t('Enter a valid email', 'أدخل بريداً إلكترونياً صالحاً');
  String get passwordRequired => _t('Password is required', 'كلمة المرور مطلوبة');
  String get passwordTooShort => _t('Password too short', 'كلمة المرور قصيرة جداً');
  String get joinHealth => _t('Join and take control of your health', 'انضم وتحكم بصحتك');
  String get fullName => _t('Full Name', 'الاسم الكامل');
  String get nameHint => _t('John Doe', 'محمد أحمد');
  String get nameRequired => _t('Name is required', 'الاسم مطلوب');
  String get nameTooShort => _t('Name too short', 'الاسم قصير جداً');
  String get phoneOptional => _t('Phone Number (Optional)', 'رقم الهاتف (اختياري)');
  String get confirmPassword => _t('Confirm Password', 'تأكيد كلمة المرور');
  String get min8Characters => _t('Min 8 characters', '8 أحرف على الأقل');
  String get passwordsDoNotMatch => _t('Passwords do not match', 'كلمتا المرور غير متطابقتين');
  String get agreeTermsFirst =>
      _t('Please agree to the Terms and Conditions first.', 'يرجى الموافقة على الشروط والأحكام أولاً.');
  String get registrationFailed =>
      _t('Registration failed. Please try again.', 'فشل التسجيل. حاول مرة أخرى.');
  String get agreeTermsPrefix => _t('I agree to the ', 'أوافق على ');
  String get termsOfService => _t('Terms of Service', 'شروط الخدمة');
  String get and => _t(' and ', ' و ');
  String get privacyPolicy => _t('Privacy Policy', 'سياسة الخصوصية');
  String get checkYourInbox => _t('Check Your Inbox!', 'تحقق من بريدك!');
  String get confirmationEmailSent =>
      _t('We sent a confirmation email to:', 'أرسلنا رسالة تأكيد إلى:');
  String get emailStep1 => _t('Open your email app', 'افتح تطبيق البريد');
  String get emailStep2 => _t('Tap the confirmation button', 'اضغط على زر التأكيد');
  String get emailStep3 =>
      _t("You'll be brought back here automatically", 'سيتم إعادتك هنا تلقائياً');
  String get goToSignIn => _t('Go to Sign In', 'الذهاب لتسجيل الدخول');
  String get checkSpam =>
      _t("Didn't receive it? Check spam folder or wait a minute.", 'لم تصلك؟ تحقق من البريد المزعج أو انتظر دقيقة.');
  String get forgotPasswordTitle => _t('Forgot Password?', 'نسيت كلمة المرور؟');
  String get forgotPasswordSubtitle =>
      _t("Enter your email and we'll send you\na reset link.", 'أدخل بريدك وسنرسل لك\nرابط إعادة التعيين.');
  String get sendResetLink => _t('Send Reset Link', 'إرسال رابط إعادة التعيين');
  String get emailSent => _t('Email Sent!', 'تم إرسال البريد!');
  String get checkInboxReset =>
      _t('Check your inbox for the password\nreset link.', 'تحقق من بريدك لرابط\nإعادة تعيين كلمة المرور.');
  String get backToLogin => _t('Back to Login', 'العودة لتسجيل الدخول');
  String get signOut => _t('Sign Out', 'تسجيل الخروج');

  // ── Home ─────────────────────────────────────────────────────────────────
  String get quickActions => _t('Quick Actions', 'إجراءات سريعة');
  String get recentPredictions => _t('Recent Predictions', 'التنبؤات الأخيرة');
  String get thrombosisRisk => _t('Thrombosis Risk', 'خطر التخثر');
  String get noDataYet => _t('No Data Yet', 'لا توجد بيانات');
  String get startATest => _t('Start a test', 'ابدأ اختباراً');
  String aiConfidence(int value) =>
      _t('AI Confidence: $value%', 'ثقة الذكاء الاصطناعي: $value%');
  String get newPrediction => _t('New Prediction', 'تنبؤ جديد');
  String get newTest => _t('New Test', 'اختبار جديد');
  String get logVitals => _t('Log Vitals', 'تسجيل العلامات');
  String get emergency => _t('Emergency', 'طوارئ');
  String get reminders => _t('Reminders', 'التذكيرات');
  String get heartRate => _t('Heart Rate', 'معدل النبض');
  String get bloodPressure => _t('Blood Pressure', 'ضغط الدم');
  String get noPredictionsYet => _t('No predictions yet', 'لا توجد تنبؤات بعد');
  String get tapFirstPrediction =>
      _t('Tap to run your first thrombosis risk prediction', 'اضغط لإجراء أول تنبؤ بخطر التخثر');
  String get aiHealthAssistant => _t('AI Health Assistant', 'المساعد الصحي الذكي');
  String get askHealthAnything =>
      _t('Ask me anything about your health', 'اسألني أي شيء عن صحتك');

  // ── Prediction ───────────────────────────────────────────────────────────
  String get thrombosisAssessment => _t('Thrombosis Assessment', 'تقييم التخثر');
  String stepOf(int current, int total) =>
      _t('Step $current/$total', 'الخطوة $current/$total');
  String get runAiAnalysis => _t('Run AI Analysis', 'تشغيل التحليل الذكي');
  String get predictionFailed =>
      _t('Prediction failed. Please try again.', 'فشل التنبؤ. حاول مرة أخرى.');
  String get personalInformation => _t('Personal Information', 'المعلومات الشخصية');
  String get basicDemographicData => _t('Basic demographic data', 'البيانات الديموغرافية الأساسية');
  String get age => _t('Age', 'العمر');
  String get ageRequired => _t('Age is required', 'العمر مطلوب');
  String get enterValidAge => _t('Enter valid age', 'أدخل عمراً صالحاً');
  String get gender => _t('Gender', 'الجنس');
  String get male => _t('Male', 'ذكر');
  String get female => _t('Female', 'أنثى');
  String get heightCm => _t('Height (cm)', 'الطول (سم)');
  String get weightKg => _t('Weight (kg)', 'الوزن (كغ)');
  String get smokingStatus => _t('Smoking Status', 'حالة التدخين');
  String get medicalHistory => _t('Medical History', 'التاريخ الطبي');
  String get selectAllThatApply => _t('Select all that apply', 'اختر كل ما ينطبق');
  String get diabetes => _t('Diabetes', 'السكري');
  String get hypertension => _t('Hypertension', 'ارتفاع ضغط الدم');
  String get heartDisease => _t('Heart Disease', 'أمراض القلب');
  String get previousThrombosis => _t('Previous Thrombosis', 'تخثر سابق');
  String get familyHistory => _t('Family History', 'التاريخ العائلي');
  String get labValuesVitals => _t('Lab Values & Vitals', 'قيم المختبر والعلامات الحيوية');
  String get enterRecentTestResults =>
      _t('Enter your recent test results', 'أدخل نتائج اختباراتك الأخيرة');
  String get bpSystolic => _t('BP Systolic', 'الضغط الانقباضي');
  String get bpDiastolic => _t('BP Diastolic', 'الضغط الانبساطي');
  String get dDimer => _t('D-Dimer (μg/mL)', 'دي دايمر (μg/mL)');
  String get dDimerShort => _t('D-Dimer', 'دي دايمر');
  String get cholesterol => _t('Cholesterol (mg/dL)', 'الكوليسترول (mg/dL)');
  String get spo2 => _t('SpO2 (%)', 'تشبع الأكسجين (%)');
  String get heartRateBpm => _t('Heart Rate (bpm)', 'معدل النبض (نبضة/د)');
  String get labInfoNote => _t(
        "If you don't have recent lab results, enter approximate values. For best accuracy, use results from the last 3 months.",
        'إذا لم تكن لديك نتائج مختبر حديثة، أدخل قيماً تقريبية. للحصول على أفضل دقة، استخدم نتائج آخر 3 أشهر.',
      );
  String get aiPredictionResult => _t('AI Prediction Result', 'نتيجة التنبؤ الذكي');
  String get riskScore => _t('Risk Score', 'درجة الخطر');
  String get aiConfidenceLabel => _t('AI Confidence', 'ثقة الذكاء الاصطناعي');
  String get analysis => _t('Analysis', 'التحليل');
  String get keyMetrics => _t('Key Metrics', 'المؤشرات الرئيسية');
  String get aiExplanation => _t('AI Explanation', 'شرح الذكاء الاصطناعي');
  String get recommendations => _t('Recommendations', 'التوصيات');
  String get goToDashboard => _t('Go to Dashboard', 'الذهاب للوحة التحكم');

  String smokingStatusLabel(String status) {
    switch (status) {
      case 'never':
        return _t('Never', 'لم أدخن');
      case 'former':
        return _t('Former', 'سابق');
      case 'current':
        return _t('Current', 'حالياً');
      default:
        return status;
    }
  }

  String riskLevelLabel(String level) {
    switch (level) {
      case 'low':
        return _t('LOW', 'منخفض');
      case 'moderate':
        return _t('MODERATE', 'متوسط');
      case 'high':
        return _t('HIGH', 'مرتفع');
      case 'critical':
        return _t('CRITICAL', 'حرج');
      case 'unknown':
        return _t('UNKNOWN', 'غير معروف');
      default:
        return level.toUpperCase();
    }
  }

  String riskLevelDisplay(String level) {
    switch (level) {
      case 'low':
        return _t('Low', 'منخفض');
      case 'moderate':
        return _t('Moderate', 'متوسط');
      case 'high':
        return _t('High', 'مرتفع');
      case 'critical':
        return _t('Critical', 'حرج');
      default:
        return level;
    }
  }

  // ── Chatbot ──────────────────────────────────────────────────────────────
  String get aiMedicalAssistant => _t('AI Medical Assistant', 'المساعد الطبي الذكي');
  String get typing => _t('Typing...', 'يكتب...');
  String get online => _t('Online', 'متصل');
  String get clearChat => _t('Clear chat', 'مسح المحادثة');
  String get askMedicalQuestion =>
      _t('Ask your medical question...', 'اسأل سؤالك الطبي...');
  String get suggestedQuestions => _t('Suggested Questions', 'أسئلة مقترحة');
  String get chatWelcomeMessage => _t(
        "Hello! I'm your AI Medical Assistant powered by Gemini. I'm here to help you understand your health, explain medical terms, and provide guidance about thrombosis prevention.\n\nHow can I assist you today?",
        'مرحباً! أنا مساعدك الطبي الذكي المدعوم بـ Gemini. أنا هنا لمساعدتك في فهم صحتك وشرح المصطلحات الطبية وتقديم إرشادات حول الوقاية من التخثر.\n\nكيف يمكنني مساعدتك اليوم؟',
      );
  String get chatErrorMessage => _t(
        'I apologize, I encountered an error. Please check your connection and try again.',
        'أعتذر، واجهت خطأً. يرجى التحقق من اتصالك والمحاولة مرة أخرى.',
      );

  List<String> get quickReplies => isArabic
      ? [
          'ما هو التخثر؟',
          'كيف أمنع الجلطات الدموية؟',
          'ما أعراض تجلط الأوردة العميقة؟',
          'هل درجة خطري خطيرة؟',
          'ماذا يقيس دي دايمر؟',
          'كيف يؤثر التدخين على الجلطات؟',
        ]
      : [
          'What is thrombosis?',
          'How can I prevent blood clots?',
          'What are the symptoms of DVT?',
          'Is my risk score serious?',
          'What does D-Dimer measure?',
          'How does smoking affect blood clots?',
        ];

  // ── Analytics ────────────────────────────────────────────────────────────
  String get healthAnalytics => _t('Health Analytics', 'التحليلات الصحية');
  String get noPredictionDataYet =>
      _t('No prediction data yet', 'لا توجد بيانات تنبؤ بعد');
  String get riskScoreTrend => _t('Risk Score Trend', 'اتجاه درجة الخطر');
  String get avgScore => _t('Avg Score', 'متوسط الدرجة');
  String get maxScore => _t('Max Score', 'أعلى درجة');
  String get totalTests => _t('Total Tests', 'إجمالي الاختبارات');
  String get riskDistribution => _t('Risk Distribution', 'توزيع الخطر');
  String get heartRateTrend => _t('Heart Rate Trend', 'اتجاه معدل النبض');

  // ── History ──────────────────────────────────────────────────────────────
  String get predictionHistory => _t('Prediction History', 'سجل التنبؤات');
  String get noPredictionHistory =>
      _t('No prediction history', 'لا يوجد سجل تنبؤات');
  String get runFirstTest =>
      _t('Run your first test to see results here', 'أجرِ أول اختبار لرؤية النتائج هنا');

  // ── Profile ──────────────────────────────────────────────────────────────
  String get email => _t('Email', 'البريد الإلكتروني');
  String get phone => _t('Phone', 'الهاتف');
  String get myReports => _t('My Reports', 'تقاريري');
  String get emergencyContacts => _t('Emergency Contacts', 'جهات اتصال الطوارئ');
  String get settings => _t('Settings', 'الإعدادات');
  String get errorLoadingProfile =>
      _t('Error loading profile', 'خطأ في تحميل الملف الشخصي');

  // ── Settings ─────────────────────────────────────────────────────────────
  String get appearance => _t('Appearance', 'المظهر');
  String get darkMode => _t('Dark Mode', 'الوضع الداكن');
  String get language => _t('Language', 'اللغة');
  String get english => _t('English', 'English');
  String get arabic => _t('العربية', 'العربية');
  String get notifications => _t('Notifications', 'الإشعارات');
  String get pushNotifications => _t('Push Notifications', 'إشعارات الدفع');
  String get reminderNotifications =>
      _t('Reminder Notifications', 'إشعارات التذكير');
  String get security => _t('Security', 'الأمان');
  String get biometricLogin => _t('Biometric Login', 'تسجيل الدخول البيومتري');
  String get changePassword => _t('Change Password', 'تغيير كلمة المرور');
  String get about => _t('About', 'حول التطبيق');
  String get appVersion => _t('App Version', 'إصدار التطبيق');
  String get helpSupport => _t('Help & Support', 'المساعدة والدعم');

  // ── Emergency ────────────────────────────────────────────────────────────
  String get emergencyServices => _t('Emergency Services', 'خدمات الطوارئ');
  String get call911 =>
      _t('Call 911 or local emergency number', 'اتصل بـ 911 أو رقم الطوارئ المحلي');
  String get callEmergency => _t('Call Emergency', 'اتصال طوارئ');
  String get warningSigns => _t('Warning Signs', 'علامات تحذيرية');
  String get myEmergencyContacts =>
      _t('My Emergency Contacts', 'جهات اتصال الطوارئ الخاصة بي');
  String get addContact => _t('Add Contact', 'إضافة جهة اتصال');
  String get noEmergencyContacts =>
      _t('No emergency contacts added', 'لم تُضف جهات اتصال طوارئ');
  String get thrombosisSymptoms =>
      _t('Thrombosis Symptoms', 'أعراض التخثر');
  String get whenToSeekHelp =>
      _t('When to Seek Help', 'متى تطلب المساعدة');

  // ── Reports ──────────────────────────────────────────────────────────────
  String get generateNewReport => _t('Generate New Report', 'إنشاء تقرير جديد');
  String get generatingAiReport =>
      _t('Generating AI Report...', 'جاري إنشاء التقرير الذكي...');
  String get noReportsYet => _t('No reports yet', 'لا توجد تقارير بعد');
  String get generateFirstReport =>
      _t('Generate your first AI medical report', 'أنشئ أول تقرير طبي ذكي');

  // ── Reminders ────────────────────────────────────────────────────────────
  String get addReminder => _t('Add Reminder', 'إضافة تذكير');
  String get noRemindersSet => _t('No reminders set', 'لا توجد تذكيرات');
  String get addMedicationReminders =>
      _t('Add medication or checkup reminders', 'أضف تذكيرات للأدوية أو الفحوصات');

  // ── Notifications ────────────────────────────────────────────────────────
  String get markAllRead => _t('Mark all read', 'تعليم الكل كمقروء');
  String get noNotifications => _t('No notifications', 'لا توجد إشعارات');

  // ── Health Log ───────────────────────────────────────────────────────────
  String get healthLog => _t('Health Log', 'السجل الصحي');
  String get logYourVitals => _t('Log Your Vitals', 'سجّل علاماتك الحيوية');
  String get saveHealthLog => _t('Save Health Log', 'حفظ السجل الصحي');
  String get healthLogSaved =>
      _t('Health log saved successfully! ✓', 'تم حفظ السجل الصحي بنجاح! ✓');
  String get healthLogFailed =>
      _t('Failed to save health log', 'فشل حفظ السجل الصحي');
  String get mood => _t('Mood', 'المزاج');
  String get notes => _t('Notes', 'ملاحظات');
  String get optionalNotes => _t('Optional notes...', 'ملاحظات اختيارية...');
  String get temperature => _t('Temperature (°C)', 'درجة الحرارة (°م)');
  String get bloodGlucose => _t('Blood Glucose (mg/dL)', 'سكر الدم (mg/dL)');
  String get steps => _t('Steps', 'الخطوات');
  String get sleepHours => _t('Sleep (hours)', 'النوم (ساعات)');

  String moodLabel(String mood) {
    switch (mood) {
      case 'excellent':
        return _t('Excellent', 'ممتاز');
      case 'good':
        return _t('Good', 'جيد');
      case 'fair':
        return _t('Fair', 'مقبول');
      case 'poor':
        return _t('Poor', 'سيء');
      case 'terrible':
        return _t('Terrible', 'سيء جداً');
      default:
        return mood;
    }
  }

  // ── AI Fallback messages ─────────────────────────────────────────────────
  String fallbackExplanation(String riskLevel, int score) {
    switch (riskLevel) {
      case 'low':
        return _t(
          'Your thrombosis risk score is $score%, which is in the LOW range. '
              'Your current health indicators are within acceptable ranges. '
              'Continue maintaining your healthy lifestyle habits, stay hydrated, and exercise regularly.',
          'درجة خطر التخثر لديك $score%، وهي في النطاق المنخفض. '
              'مؤشراتك الصحية الحالية ضمن المعدلات المقبولة. '
              'استمر في الحفاظ على نمط حياتك الصحي واشرب الماء بانتظام ومارس الرياضة.',
        );
      case 'moderate':
        return _t(
          'Your thrombosis risk score is $score%, which is MODERATE. '
              'Some health factors require attention. Several risk factors have been identified '
              'that could elevate your risk. Please consult your physician for a detailed evaluation '
              'and preventive measures.',
          'درجة خطر التخثر لديك $score%، وهي متوسطة. '
              'بعض العوامل الصحية تحتاج اهتماماً. تم تحديد عدة عوامل خطر قد ترفع مستوى الخطر. '
              'يرجى استشارة طبيبك للتقييم التفصيلي واتخاذ إجراءات وقائية.',
        );
      case 'high':
        return _t(
          'Your thrombosis risk score is $score%, which is HIGH. '
              'Multiple significant risk factors are present. You should consult a physician '
              'promptly for proper evaluation, possible blood tests, and preventive treatment. '
              'Do not ignore these warning signs.',
          'درجة خطر التخثر لديك $score%، وهي مرتفعة. '
              'توجد عدة عوامل خطر مهمة. يجب استشارة طبيب على الفور '
              'للتقييم المناسب وإجراء فحوصات الدم والعلاج الوقائي. '
              'لا تتجاهل هذه العلامات التحذيرية.',
        );
      case 'critical':
        return _t(
          '⚠️ CRITICAL RISK ALERT: Your thrombosis risk score is $score%.\n\n'
              'Multiple severe risk factors have been identified. You should seek immediate '
              'medical attention. Please contact your doctor or go to an emergency room if you '
              'experience any symptoms such as leg pain, swelling, chest pain, or difficulty breathing.',
          '⚠️ تنبيه خطر حرج: درجة خطر التخثر لديك $score%.\n\n'
              'تم تحديد عدة عوامل خطر شديدة. يجب طلب الرعاية الطبية فوراً. '
              'تواصل مع طبيبك أو اذهب إلى الطوارئ إذا شعرت بألم في الساق أو تورم أو ألم في الصدر أو صعوبة في التنفس.',
        );
      default:
        return _t(
          'Please consult your healthcare provider for a complete evaluation.',
          'يرجى استشارة مقدم الرعاية الصحية للتقييم الكامل.',
        );
    }
  }

  String get fallbackRecommendationsBase => _t(
        '''1. Stay well-hydrated - drink 8-10 glasses of water daily
2. Exercise regularly - at least 30 minutes of walking per day
3. Avoid prolonged sitting - take breaks every 1-2 hours
4. Maintain a healthy weight
5. Follow a heart-healthy diet (reduce salt, saturated fats)
6. Monitor your blood pressure regularly
7. Take prescribed medications as directed
8. Schedule regular medical check-ups''',
        '''1. حافظ على الترطيب - اشرب 8-10 أكواب ماء يومياً
2. مارس الرياضة بانتظام - 30 دقيقة مشي على الأقل يومياً
3. تجنب الجلوس لفترات طويلة - خذ استراحات كل 1-2 ساعة
4. حافظ على وزن صحي
5. اتبع نظاماً غذائياً صحياً للقلب (قلل الملح والدهون المشبعة)
6. راقب ضغط الدم بانتظام
7. تناول الأدوية الموصوفة حسب التوجيهات
8. حدد مواعيد فحوصات طبية دورية''',
      );

  String get fallbackRecommendationsHigh => _t(
        '''9. Consult a hematologist or vascular specialist
10. Consider compression stockings
11. Discuss anticoagulation therapy with your doctor''',
        '''9. استشر أخصائي أمراض الدم أو الأوعية الدموية
10. فكّر في الجوارب الضاغطة
11. ناقش العلاج المضاد للتخثر مع طبيبك''',
      );
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  bool isSupported(Locale locale) =>
      ['en', 'ar'].contains(locale.languageCode);

  @override
  Future<AppLocalizations> load(Locale locale) async {
    return AppLocalizations(locale);
  }

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}
