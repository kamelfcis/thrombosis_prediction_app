import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/localization/app_localizations.dart';
import '../../../../services/supabase_service.dart';
import '../../../../services/gemini_service.dart';

final geminiServiceProvider = Provider<GeminiService>((ref) => GeminiService());

class PredictionNotifier
    extends StateNotifier<AsyncValue<Map<String, dynamic>?>> {
  PredictionNotifier(this._gemini) : super(const AsyncValue.data(null));

  final GeminiService _gemini;

  /// Calculate thrombosis risk score using evidence-based scoring
  double _calculateRiskScore(Map<String, dynamic> data) {
    double score = 0;

    // Age factor (Caprini score basis)
    final age = (data['age'] as num?)?.toInt() ?? 0;
    if (age >= 75) {
      score += 30;
    } else if (age >= 61) {
      score += 25;
    } else if (age >= 45) {
      score += 15;
    } else if (age >= 35) {
      score += 8;
    }

    // Gender factor
    if (data['gender'] == 'male') score += 5;

    // BMI factor
    final bmi = (data['bmi'] as num?)?.toDouble() ?? 0;
    if (bmi >= 35) {
      score += 18;
    } else if (bmi >= 30) {
      score += 12;
    } else if (bmi >= 25) {
      score += 6;
    }

    // Smoking factor
    final smoking = data['smoking_status'] as String? ?? 'never';
    if (smoking == 'current') {
      score += 20;
    } else if (smoking == 'former') {
      score += 10;
    }

    // Medical conditions
    if (data['diabetes'] == true) score += 15;
    if (data['hypertension'] == true) score += 12;
    if (data['heart_disease'] == true) score += 20;
    if (data['previous_thrombosis'] == true) score += 35; // Highest risk factor
    if (data['family_history'] == true) score += 12;

    // D-Dimer (normal < 0.5 μg/mL)
    final dDimer = (data['d_dimer'] as num?)?.toDouble() ?? 0;
    if (dDimer > 2.0) {
      score += 25;
    } else if (dDimer > 1.0) {
      score += 18;
    } else if (dDimer > 0.5) {
      score += 10;
    }

    // Cholesterol (normal < 200 mg/dL)
    final cholesterol = (data['cholesterol'] as num?)?.toDouble() ?? 0;
    if (cholesterol > 280) {
      score += 12;
    } else if (cholesterol > 240) {
      score += 8;
    } else if (cholesterol > 200) {
      score += 4;
    }

    // Oxygen level (normal 95-100%)
    final oxygenLevel = (data['oxygen_level'] as num?)?.toDouble() ?? 100;
    if (oxygenLevel < 88) {
      score += 25;
    } else if (oxygenLevel < 92) {
      score += 15;
    } else if (oxygenLevel < 95) {
      score += 8;
    }

    // Heart rate (normal 60-100 bpm)
    final heartRate = (data['heart_rate'] as num?)?.toInt() ?? 70;
    if (heartRate > 120 || heartRate < 45) {
      score += 15;
    } else if (heartRate > 100 || heartRate < 55) {
      score += 8;
    }

    // Blood pressure
    final bpSystolic = (data['blood_pressure_systolic'] as num?)?.toInt() ?? 120;
    if (bpSystolic >= 180) {
      score += 18;
    } else if (bpSystolic >= 160) {
      score += 12;
    } else if (bpSystolic >= 140) {
      score += 8;
    } else if (bpSystolic >= 130) {
      score += 4;
    }

    return score.clamp(0, 100).toDouble();
  }

  String _getRiskLevel(double score) {
    if (score >= 70) return 'critical';
    if (score >= 50) return 'high';
    if (score >= 25) return 'moderate';
    return 'low';
  }

  Future<Map<String, dynamic>?> runPrediction(
    Map<String, dynamic> formData, {
    String language = 'en',
    AppLocalizations? l10n,
  }) async {
    state = const AsyncValue.loading();
    try {
      final riskScore = _calculateRiskScore(formData);
      final riskLevel = _getRiskLevel(riskScore);
      // Confidence scales with data completeness
      final filledFields = formData.values.where((v) => v != null).length;
      final aiConfidence = (70.0 + (filledFields / formData.length * 20)).clamp(70, 95);

      // Try to get AI explanation
      String aiExplanation = '';
      String recommendations = '';
      try {
        final futures = await Future.wait([
          _gemini.generateRiskExplanation(
            riskScore: riskScore,
            riskLevel: riskLevel,
            patientData: formData,
            language: language,
          ),
          _gemini.generateHealthRecommendations(
            userProfile: formData,
            latestHealthData: formData,
            language: language,
          ),
        ]);
        aiExplanation = futures[0];
        recommendations = futures[1];
      } catch (_) {
        aiExplanation = _getFallbackExplanation(riskLevel, riskScore, l10n);
        recommendations = _getFallbackRecommendations(riskLevel, l10n);
      }

      final userId = SupabaseService.currentUserId;

      final predictionData = {
        'user_id': userId,
        'risk_score': riskScore,
        'risk_level': riskLevel,
        'ai_confidence': aiConfidence.clamp(0, 100),
        'blood_pressure_systolic': formData['blood_pressure_systolic'],
        'blood_pressure_diastolic': formData['blood_pressure_diastolic'],
        'd_dimer': formData['d_dimer'],
        'cholesterol': formData['cholesterol'],
        'oxygen_level': formData['oxygen_level'],
        'heart_rate': formData['heart_rate'],
        'age': formData['age'],
        'gender': formData['gender'],
        'bmi': formData['bmi'],
        'smoking_status': formData['smoking_status'],
        'diabetes': formData['diabetes'] ?? false,
        'hypertension': formData['hypertension'] ?? false,
        'heart_disease': formData['heart_disease'] ?? false,
        'previous_thrombosis': formData['previous_thrombosis'] ?? false,
        'family_history': formData['family_history'] ?? false,
        'prediction_result': riskLevel,
        'recommendations': recommendations,
        'ai_explanation': aiExplanation,
        'is_emergency': riskLevel == 'critical',
      };

      // Save to Supabase (RLS ensures user can only insert own data)
      if (userId != null) {
        final saved = await SupabaseService.predictionsTable
            .insert(predictionData)
            .select()
            .single();

        // Also save vitals as health log
        await SupabaseService.logHealthVitals(
          bpSystolic: formData['blood_pressure_systolic'] as int?,
          bpDiastolic: formData['blood_pressure_diastolic'] as int?,
          heartRate: formData['heart_rate'] as int?,
          oxygen: formData['oxygen_level'] as double?,
        );

        final result = Map<String, dynamic>.from(saved);
        state = AsyncValue.data(result);
        return result;
      }

      state = AsyncValue.data(predictionData);
      return predictionData;
    } catch (e, stack) {
      state = AsyncValue.error(e, stack);
      return null;
    }
  }

  String _getFallbackExplanation(
    String riskLevel,
    double score,
    AppLocalizations? l10n,
  ) {
    final loc = l10n ?? AppLocalizations(const Locale('en'));
    return loc.fallbackExplanation(riskLevel, score.toInt());
  }

  String _getFallbackRecommendations(
    String riskLevel,
    AppLocalizations? l10n,
  ) {
    final loc = l10n ?? AppLocalizations(const Locale('en'));
    final base = loc.fallbackRecommendationsBase;
    if (riskLevel == 'high' || riskLevel == 'critical') {
      return '$base\n${loc.fallbackRecommendationsHigh}';
    }
    return base;
  }
}

final predictionNotifierProvider =
    StateNotifierProvider<PredictionNotifier, AsyncValue<Map<String, dynamic>?>>(
  (ref) => PredictionNotifier(ref.read(geminiServiceProvider)),
);
