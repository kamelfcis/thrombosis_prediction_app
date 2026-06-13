import 'package:dio/dio.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import '../core/constants/app_constants.dart';

class GeminiService {
  late final Dio _dio;
  late final String _apiKey;

  GeminiService() {
    _apiKey = dotenv.env['GEMINI_API_KEY'] ?? '';
    _dio = Dio(BaseOptions(
      baseUrl: AppConstants.geminiBaseUrl,
      connectTimeout: const Duration(seconds: 30),
      receiveTimeout: const Duration(seconds: 60),
      headers: {'Content-Type': 'application/json'},
    ));
  }

  Future<String> _generateContent(String prompt, {int maxTokens = 2048}) async {
    try {
      final response = await _dio.post(
        '/models/${AppConstants.geminiModel}:generateContent?key=$_apiKey',
        data: {
          'contents': [
            {
              'parts': [
                {'text': prompt}
              ]
            }
          ],
          'generationConfig': {
            'temperature': 0.7,
            'topK': 40,
            'topP': 0.95,
            'maxOutputTokens': maxTokens,
          },
          'safetySettings': [
            {
              'category': 'HARM_CATEGORY_HARASSMENT',
              'threshold': 'BLOCK_MEDIUM_AND_ABOVE'
            },
            {
              'category': 'HARM_CATEGORY_HATE_SPEECH',
              'threshold': 'BLOCK_MEDIUM_AND_ABOVE'
            },
            {
              'category': 'HARM_CATEGORY_SEXUALLY_EXPLICIT',
              'threshold': 'BLOCK_MEDIUM_AND_ABOVE'
            },
            {
              'category': 'HARM_CATEGORY_DANGEROUS_CONTENT',
              'threshold': 'BLOCK_MEDIUM_AND_ABOVE'
            },
          ],
        },
      );

      final candidates = response.data['candidates'] as List?;
      if (candidates == null || candidates.isEmpty) {
        throw Exception('No response from Gemini API');
      }
      final content = candidates[0]['content'];
      final parts = content['parts'] as List;
      return parts[0]['text'] as String;
    } on DioException catch (e) {
      if (e.response?.statusCode == 429) {
        throw Exception('Rate limit exceeded. Please try again later.');
      } else if (e.response?.statusCode == 401) {
        throw Exception('Invalid API key. Please check your Gemini API key.');
      }
      throw Exception('Network error: ${e.message}');
    } catch (e) {
      throw Exception('AI service error: $e');
    }
  }

  /// Generate explanation for thrombosis risk prediction result
  Future<String> generateRiskExplanation({
    required double riskScore,
    required String riskLevel,
    required Map<String, dynamic> patientData,
    String language = 'en',
  }) async {
    final isArabic = language == 'ar';
    final prompt = isArabic
        ? '''
أنت طبيب متخصص في أمراض التخثر. قم بتحليل نتيجة التنبؤ التالية وشرحها للمريض بطريقة واضحة وبسيطة.

نتائج التحليل:
- درجة الخطر: ${riskScore.toStringAsFixed(1)}%
- مستوى الخطر: ${_translateRiskLevel(riskLevel)}
- بيانات المريض: $patientData

قدم:
1. شرحاً واضحاً لمستوى الخطر
2. الأسباب المحتملة المؤدية لهذا المستوى
3. التوصيات الطبية الفورية
4. نصائح الوقاية على المدى البعيد
5. متى يجب زيارة الطبيب

اكتب بلغة عربية واضحة ومفهومة للمريض العادي.
'''
        : '''
You are a specialist physician in thrombosis medicine. Analyze the following prediction result and explain it clearly to the patient.

Prediction Results:
- Risk Score: ${riskScore.toStringAsFixed(1)}%
- Risk Level: $riskLevel
- Patient Data: $patientData

Provide:
1. A clear explanation of the risk level
2. Possible contributing factors
3. Immediate medical recommendations
4. Long-term prevention tips
5. When to see a doctor urgently

Write in clear, accessible language for a non-medical patient. Use a caring, professional tone.
''';

    return _generateContent(prompt, maxTokens: 1500);
  }

  /// Generate personalized health recommendations
  Future<String> generateHealthRecommendations({
    required Map<String, dynamic> userProfile,
    required Map<String, dynamic> latestHealthData,
    String language = 'en',
  }) async {
    final isArabic = language == 'ar';
    final prompt = isArabic
        ? '''
أنت مستشار صحي ذكي. بناءً على البيانات الصحية التالية، قدم توصيات صحية شخصية مفصلة.

الملف الصحي: $userProfile
آخر القياسات: $latestHealthData

قدم:
1. 5 نصائح صحية مخصصة لهذا الشخص
2. توصيات التغذية
3. تمارين موصى بها
4. نمط الحياة الصحي
5. مؤشرات يجب مراقبتها

اجعل التوصيات عملية وقابلة للتنفيذ.
'''
        : '''
You are an intelligent health advisor. Based on the following health data, provide detailed personalized health recommendations.

Health Profile: $userProfile
Latest Measurements: $latestHealthData

Provide:
1. 5 personalized health tips for this specific person
2. Nutrition recommendations
3. Recommended exercises
4. Healthy lifestyle adjustments
5. Key metrics to monitor

Make recommendations practical, specific, and actionable.
''';

    return _generateContent(prompt, maxTokens: 1500);
  }

  /// Chat with AI medical assistant
  Future<String> chatWithAI({
    required String userMessage,
    required List<Map<String, String>> conversationHistory,
    String language = 'en',
  }) async {
    final isArabic = language == 'ar';
    final systemPrompt = isArabic
        ? 'أنت مساعد طبي ذكي متخصص في صحة الدم والتخثر. أجب على أسئلة المريض بدقة ووضوح. تذكر دائماً أن تنصح بزيارة الطبيب للحالات الجدية. لا تقدم تشخيصاً طبياً حاسماً.'
        : 'You are an intelligent medical AI assistant specializing in blood health and thrombosis. Answer patient questions accurately and clearly. Always recommend seeing a doctor for serious conditions. Do not provide definitive medical diagnoses.';

    String conversationText = systemPrompt + '\n\n';
    for (final msg in conversationHistory.take(10)) {
      conversationText +=
          '${msg['role'] == 'user' ? 'Patient' : 'Assistant'}: ${msg['content']}\n';
    }
    conversationText += 'Patient: $userMessage\nAssistant:';

    return _generateContent(conversationText, maxTokens: 800);
  }

  /// Generate AI medical summary for reports
  Future<String> generateMedicalSummary({
    required Map<String, dynamic> patientData,
    required List<Map<String, dynamic>> recentPredictions,
    required List<Map<String, dynamic>> healthLogs,
    String language = 'en',
  }) async {
    final isArabic = language == 'ar';
    final prompt = isArabic
        ? '''
أنت طبيب متخصص يكتب تقريراً طبياً موجزاً. قم بكتابة ملخص طبي شامل للمريض.

بيانات المريض: $patientData
آخر التنبؤات (${recentPredictions.length}): ${recentPredictions.take(3).toList()}
السجلات الصحية الأخيرة: ${healthLogs.take(5).toList()}

اكتب تقريراً طبياً احترافياً يتضمن:
1. ملخص الحالة الصحية العامة
2. تحليل اتجاهات مستوى الخطر
3. المؤشرات التي تحتاج إلى اهتمام
4. التوصيات الطبية
5. الخطوات التالية المقترحة
'''
        : '''
You are a specialist physician writing a medical summary report. Write a comprehensive medical summary for this patient.

Patient Data: $patientData
Recent Predictions (${recentPredictions.length}): ${recentPredictions.take(3).toList()}
Recent Health Logs: ${healthLogs.take(5).toList()}

Write a professional medical report including:
1. General health status summary
2. Risk level trend analysis
3. Metrics requiring attention
4. Medical recommendations
5. Suggested next steps

Use professional medical language but keep it understandable.
''';

    return _generateContent(prompt, maxTokens: 2000);
  }

  /// Generate health insights based on trends
  Future<String> generateHealthInsights({
    required List<Map<String, dynamic>> weeklyData,
    String language = 'en',
  }) async {
    final isArabic = language == 'ar';
    final prompt = isArabic
        ? '''
حلل البيانات الصحية الأسبوعية التالية وقدم رؤى صحية مفيدة:

البيانات: $weeklyData

قدم:
1. ملاحظات عن الاتجاهات
2. نقاط القوة الصحية
3. المجالات التي تحتاج تحسيناً
4. نصيحة اليوم
'''
        : '''
Analyze the following weekly health data and provide valuable health insights:

Data: $weeklyData

Provide:
1. Trend observations
2. Health strengths
3. Areas needing improvement
4. Tip of the day
Keep it concise, motivating and actionable.
''';

    return _generateContent(prompt, maxTokens: 600);
  }

  String _translateRiskLevel(String level) {
    switch (level) {
      case 'low':
        return 'منخفض';
      case 'moderate':
        return 'متوسط';
      case 'high':
        return 'مرتفع';
      case 'critical':
        return 'حرج';
      default:
        return level;
    }
  }
}
