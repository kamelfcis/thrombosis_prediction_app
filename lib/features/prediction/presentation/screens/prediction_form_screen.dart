import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/extensions/context_extensions.dart';
import '../../../../core/providers/locale_provider.dart';
import '../../../../shared/widgets/custom_text_field.dart';
import '../../../../shared/widgets/glass_card.dart';
import '../../../../shared/widgets/gradient_background.dart';
import '../../../../shared/widgets/premium_button.dart';
import '../providers/prediction_provider.dart';

class PredictionFormScreen extends ConsumerStatefulWidget {
  const PredictionFormScreen({super.key});

  @override
  ConsumerState<PredictionFormScreen> createState() =>
      _PredictionFormScreenState();
}

class _PredictionFormScreenState extends ConsumerState<PredictionFormScreen> {
  final _formKey = GlobalKey<FormState>();
  int _currentStep = 0;

  // Form data
  final _ageCtrl = TextEditingController();
  String _gender = 'male';
  final _heightCtrl = TextEditingController();
  final _weightCtrl = TextEditingController();
  String _smokingStatus = 'never';
  bool _diabetes = false;
  bool _hypertension = false;
  bool _heartDisease = false;
  bool _previousThrombosis = false;
  bool _familyHistory = false;
  final _bpSystolicCtrl = TextEditingController();
  final _bpDiastolicCtrl = TextEditingController();
  final _dDimerCtrl = TextEditingController();
  final _cholesterolCtrl = TextEditingController();
  final _oxygenCtrl = TextEditingController();
  final _heartRateCtrl = TextEditingController();

  @override
  void dispose() {
    _ageCtrl.dispose();
    _heightCtrl.dispose();
    _weightCtrl.dispose();
    _bpSystolicCtrl.dispose();
    _bpDiastolicCtrl.dispose();
    _dDimerCtrl.dispose();
    _cholesterolCtrl.dispose();
    _oxygenCtrl.dispose();
    _heartRateCtrl.dispose();
    super.dispose();
  }

  double? _calculateBMI() {
    final h = double.tryParse(_heightCtrl.text);
    final w = double.tryParse(_weightCtrl.text);
    if (h == null || w == null || h == 0) return null;
    return w / ((h / 100) * (h / 100));
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    final bmi = _calculateBMI();
    final formData = {
      'age': int.tryParse(_ageCtrl.text),
      'gender': _gender,
      'bmi': bmi,
      'smoking_status': _smokingStatus,
      'diabetes': _diabetes,
      'hypertension': _hypertension,
      'heart_disease': _heartDisease,
      'previous_thrombosis': _previousThrombosis,
      'family_history': _familyHistory,
      'blood_pressure_systolic': int.tryParse(_bpSystolicCtrl.text),
      'blood_pressure_diastolic': int.tryParse(_bpDiastolicCtrl.text),
      'd_dimer': double.tryParse(_dDimerCtrl.text),
      'cholesterol': double.tryParse(_cholesterolCtrl.text),
      'oxygen_level': double.tryParse(_oxygenCtrl.text),
      'heart_rate': int.tryParse(_heartRateCtrl.text),
    };

    final l10n = context.l10n;
    final language = ref.read(languageCodeProvider);
    final result = await ref
        .read(predictionNotifierProvider.notifier)
        .runPrediction(formData, language: language, l10n: l10n);

    if (result != null && mounted) {
      context.push('/prediction-result', extra: result);
    } else if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(l10n.predictionFailed),
          backgroundColor: AppColors.riskCritical,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final predictionState = ref.watch(predictionNotifierProvider);
    final isLoading = predictionState.isLoading;

    return Scaffold(
      backgroundColor: AppColors.backgroundDark,
      body: GradientBackground(
        showOrbs: true,
        child: SafeArea(
          child: Form(
            key: _formKey,
            child: Column(
              children: [
                // Header
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
                  child: Row(
                    children: [
                      IconButton(
                        icon: const Icon(Icons.arrow_back_ios_rounded,
                            color: Colors.white),
                        onPressed: () => context.pop(),
                      ),
                      Expanded(
                        child: Text(
                          l10n.thrombosisAssessment,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 18,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      Text(
                        l10n.stepOf(_currentStep + 1, 3),
                        style: TextStyle(
                          color: AppColors.textSecondaryDark.withOpacity(0.7),
                          fontSize: 13,
                        ),
                      ),
                    ],
                  ),
                ),

                // Progress bar
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                  child: Row(
                    children: List.generate(3, (i) {
                      return Expanded(
                        child: Container(
                          height: 4,
                          margin: const EdgeInsets.symmetric(horizontal: 3),
                          decoration: BoxDecoration(
                            color: i <= _currentStep
                                ? AppColors.primary
                                : AppColors.glassBorder,
                            borderRadius: BorderRadius.circular(2),
                          ),
                        ),
                      );
                    }),
                  ),
                ),

                // Content
                Expanded(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: AnimatedSwitcher(
                      duration: const Duration(milliseconds: 350),
                      transitionBuilder: (child, anim) =>
                          FadeTransition(opacity: anim, child: child),
                      child: KeyedSubtree(
                        key: ValueKey(_currentStep),
                        child: [
                          _Step1PersonalInfo(
                            ageCtrl: _ageCtrl,
                            heightCtrl: _heightCtrl,
                            weightCtrl: _weightCtrl,
                            gender: _gender,
                            onGenderChange: (v) => setState(() => _gender = v),
                            smokingStatus: _smokingStatus,
                            onSmokingChange: (v) =>
                                setState(() => _smokingStatus = v),
                          ),
                          _Step2MedicalHistory(
                            diabetes: _diabetes,
                            hypertension: _hypertension,
                            heartDisease: _heartDisease,
                            previousThrombosis: _previousThrombosis,
                            familyHistory: _familyHistory,
                            onChanged: (key, val) => setState(() {
                              switch (key) {
                                case 'diabetes':
                                  _diabetes = val;
                                  break;
                                case 'hypertension':
                                  _hypertension = val;
                                  break;
                                case 'heart_disease':
                                  _heartDisease = val;
                                  break;
                                case 'previous_thrombosis':
                                  _previousThrombosis = val;
                                  break;
                                case 'family_history':
                                  _familyHistory = val;
                                  break;
                              }
                            }),
                          ),
                          _Step3LabValues(
                            bpSystolicCtrl: _bpSystolicCtrl,
                            bpDiastolicCtrl: _bpDiastolicCtrl,
                            dDimerCtrl: _dDimerCtrl,
                            cholesterolCtrl: _cholesterolCtrl,
                            oxygenCtrl: _oxygenCtrl,
                            heartRateCtrl: _heartRateCtrl,
                          ),
                        ][_currentStep],
                      ),
                    ),
                  ),
                ),

                // Navigation buttons
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 0, 20, 32),
                  child: Row(
                    children: [
                      if (_currentStep > 0)
                        Expanded(
                          child: PremiumButton(
                            text: l10n.back,
                            onPressed: () =>
                                setState(() => _currentStep--),
                            isOutlined: true,
                          ),
                        ),
                      if (_currentStep > 0) const SizedBox(width: 12),
                      Expanded(
                        flex: 2,
                        child: PremiumButton(
                          text: _currentStep == 2
                              ? l10n.runAiAnalysis
                              : l10n.continue_,
                          onPressed: isLoading
                              ? null
                              : () {
                                  if (_currentStep < 2) {
                                    setState(() => _currentStep++);
                                  } else {
                                    _submit();
                                  }
                                },
                          isLoading: isLoading,
                          prefixIcon: _currentStep == 2
                              ? const Icon(Icons.psychology_rounded,
                                  color: Colors.white, size: 20)
                              : null,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// Step 1: Personal Information
class _Step1PersonalInfo extends StatelessWidget {
  final TextEditingController ageCtrl;
  final TextEditingController heightCtrl;
  final TextEditingController weightCtrl;
  final String gender;
  final ValueChanged<String> onGenderChange;
  final String smokingStatus;
  final ValueChanged<String> onSmokingChange;

  const _Step1PersonalInfo({
    required this.ageCtrl,
    required this.heightCtrl,
    required this.weightCtrl,
    required this.gender,
    required this.onGenderChange,
    required this.smokingStatus,
    required this.onSmokingChange,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 8),
        _SectionTitle(
          icon: Icons.person_rounded,
          title: l10n.personalInformation,
          subtitle: l10n.basicDemographicData,
        ),
        const SizedBox(height: 20),

        CustomTextField(
          label: l10n.age,
          hint: '35',
          controller: ageCtrl,
          keyboardType: TextInputType.number,
          prefixIcon: const Icon(Icons.cake_rounded, color: AppColors.primary, size: 20),
          validator: (v) {
            if (v == null || v.isEmpty) return l10n.ageRequired;
            final age = int.tryParse(v);
            if (age == null || age < 1 || age > 120) return l10n.enterValidAge;
            return null;
          },
        ),

        const SizedBox(height: 16),

        // Gender
        GlassCard(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                l10n.gender,
                style: TextStyle(
                  color: AppColors.textSecondaryDark.withOpacity(0.8),
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  _GenderOption(
                    label: l10n.male,
                    icon: Icons.male_rounded,
                    selected: gender == 'male',
                    onTap: () => onGenderChange('male'),
                  ),
                  const SizedBox(width: 12),
                  _GenderOption(
                    label: l10n.female,
                    icon: Icons.female_rounded,
                    selected: gender == 'female',
                    onTap: () => onGenderChange('female'),
                  ),
                ],
              ),
            ],
          ),
        ),

        const SizedBox(height: 16),

        Row(
          children: [
            Expanded(
              child: CustomTextField(
                label: l10n.heightCm,
                hint: '170',
                controller: heightCtrl,
                keyboardType: TextInputType.number,
                prefixIcon: const Icon(Icons.height_rounded,
                    color: AppColors.primary, size: 20),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: CustomTextField(
                label: l10n.weightKg,
                hint: '70',
                controller: weightCtrl,
                keyboardType: TextInputType.number,
                prefixIcon: const Icon(Icons.monitor_weight_rounded,
                    color: AppColors.primary, size: 20),
              ),
            ),
          ],
        ),

        const SizedBox(height: 16),

        // Smoking status
        GlassCard(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                l10n.smokingStatus,
                style: TextStyle(
                  color: AppColors.textSecondaryDark.withOpacity(0.8),
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(height: 12),
              Row(
                children: ['never', 'former', 'current'].map((s) {
                  return Expanded(
                    child: GestureDetector(
                      onTap: () => onSmokingChange(s),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 200),
                        margin: const EdgeInsets.only(right: 8),
                        padding: const EdgeInsets.symmetric(vertical: 10),
                        decoration: BoxDecoration(
                          color: smokingStatus == s
                              ? AppColors.primary.withOpacity(0.2)
                              : Colors.transparent,
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(
                            color: smokingStatus == s
                                ? AppColors.primary
                                : AppColors.glassBorder,
                          ),
                        ),
                        child: Text(
                          l10n.smokingStatusLabel(s),
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: smokingStatus == s
                                ? AppColors.primary
                                : AppColors.textSecondaryDark,
                            fontSize: 12,
                            fontWeight: smokingStatus == s
                                ? FontWeight.w600
                                : FontWeight.w400,
                          ),
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ),
            ],
          ),
        ),

        const SizedBox(height: 24),
      ],
    );
  }
}

// Step 2: Medical History
class _Step2MedicalHistory extends StatelessWidget {
  final bool diabetes;
  final bool hypertension;
  final bool heartDisease;
  final bool previousThrombosis;
  final bool familyHistory;
  final void Function(String key, bool val) onChanged;

  const _Step2MedicalHistory({
    required this.diabetes,
    required this.hypertension,
    required this.heartDisease,
    required this.previousThrombosis,
    required this.familyHistory,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final conditions = [
      _ConditionItem(l10n.diabetes, Icons.bloodtype_rounded,
          AppColors.riskModerate, 'diabetes', diabetes),
      _ConditionItem(l10n.hypertension, Icons.monitor_heart_rounded,
          AppColors.riskHigh, 'hypertension', hypertension),
      _ConditionItem(l10n.heartDisease, Icons.favorite_rounded,
          AppColors.riskCritical, 'heart_disease', heartDisease),
      _ConditionItem(l10n.previousThrombosis, Icons.warning_rounded,
          AppColors.accent, 'previous_thrombosis', previousThrombosis),
      _ConditionItem(l10n.familyHistory, Icons.family_restroom_rounded,
          AppColors.secondary, 'family_history', familyHistory),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 8),
        _SectionTitle(
          icon: Icons.medical_information_rounded,
          title: l10n.medicalHistory,
          subtitle: l10n.selectAllThatApply,
        ),
        const SizedBox(height: 20),

        ...conditions.asMap().entries.map((e) {
          final item = e.value;
          return GestureDetector(
            onTap: () => onChanged(item.key, !item.value),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              margin: const EdgeInsets.only(bottom: 12),
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: item.value
                    ? item.color.withOpacity(0.12)
                    : AppColors.surfaceDark.withOpacity(0.5),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: item.value ? item.color : AppColors.glassBorder,
                  width: item.value ? 1.5 : 1,
                ),
              ),
              child: Row(
                children: [
                  Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      color: item.color.withOpacity(0.15),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(item.icon, color: item.color, size: 22),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Text(
                      item.label,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 15,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                  AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    width: 26,
                    height: 26,
                    decoration: BoxDecoration(
                      color: item.value ? item.color : Colors.transparent,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(
                        color: item.value ? item.color : AppColors.glassBorder,
                        width: 2,
                      ),
                    ),
                    child: item.value
                        ? const Icon(Icons.check_rounded,
                            color: Colors.white, size: 16)
                        : null,
                  ),
                ],
              ),
            ).animate(delay: Duration(milliseconds: e.key * 80)).fadeIn().slideX(begin: 0.2, end: 0),
          );
        }),

        const SizedBox(height: 24),
      ],
    );
  }
}

class _ConditionItem {
  final String label;
  final IconData icon;
  final Color color;
  final String key;
  final bool value;

  const _ConditionItem(
      this.label, this.icon, this.color, this.key, this.value);
}

// Step 3: Lab Values
class _Step3LabValues extends StatelessWidget {
  final TextEditingController bpSystolicCtrl;
  final TextEditingController bpDiastolicCtrl;
  final TextEditingController dDimerCtrl;
  final TextEditingController cholesterolCtrl;
  final TextEditingController oxygenCtrl;
  final TextEditingController heartRateCtrl;

  const _Step3LabValues({
    required this.bpSystolicCtrl,
    required this.bpDiastolicCtrl,
    required this.dDimerCtrl,
    required this.cholesterolCtrl,
    required this.oxygenCtrl,
    required this.heartRateCtrl,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 8),
        _SectionTitle(
          icon: Icons.science_rounded,
          title: l10n.labValuesVitals,
          subtitle: l10n.enterRecentTestResults,
        ),
        const SizedBox(height: 20),

        Row(
          children: [
            Expanded(
              child: CustomTextField(
                label: l10n.bpSystolic,
                hint: '120',
                controller: bpSystolicCtrl,
                keyboardType: TextInputType.number,
                prefixIcon: const Icon(Icons.water_drop_rounded,
                    color: AppColors.secondary, size: 20),
                validator: (v) {
                  if (v == null || v.isEmpty) return l10n.required;
                  final val = int.tryParse(v);
                  if (val == null || val < 60 || val > 250) return l10n.invalid;
                  return null;
                },
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: CustomTextField(
                label: l10n.bpDiastolic,
                hint: '80',
                controller: bpDiastolicCtrl,
                keyboardType: TextInputType.number,
                prefixIcon: const Icon(Icons.water_drop_outlined,
                    color: AppColors.secondary, size: 20),
                validator: (v) {
                  if (v == null || v.isEmpty) return l10n.required;
                  final val = int.tryParse(v);
                  if (val == null || val < 40 || val > 200) return l10n.invalid;
                  return null;
                },
              ),
            ),
          ],
        ),

        const SizedBox(height: 16),

        CustomTextField(
          label: l10n.dDimer,
          hint: '0.3',
          controller: dDimerCtrl,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          prefixIcon: const Icon(Icons.biotech_rounded,
              color: AppColors.accent, size: 20),
          validator: (v) {
            if (v == null || v.isEmpty) return l10n.required;
            final val = double.tryParse(v);
            if (val == null || val < 0) return l10n.invalidValue;
            return null;
          },
        ),

        const SizedBox(height: 16),

        CustomTextField(
          label: l10n.cholesterol,
          hint: '180',
          controller: cholesterolCtrl,
          keyboardType: TextInputType.number,
          prefixIcon: const Icon(Icons.opacity_rounded,
              color: AppColors.riskModerate, size: 20),
          validator: (v) {
            if (v == null || v.isEmpty) return l10n.required;
            final val = double.tryParse(v);
            if (val == null || val < 50 || val > 600) return l10n.invalid;
            return null;
          },
        ),

        const SizedBox(height: 16),

        Row(
          children: [
            Expanded(
              child: CustomTextField(
                label: l10n.spo2,
                hint: '98',
                controller: oxygenCtrl,
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                prefixIcon: const Icon(Icons.air_rounded,
                    color: AppColors.riskLow, size: 20),
                validator: (v) {
                  if (v == null || v.isEmpty) return l10n.required;
                  final val = double.tryParse(v);
                  if (val == null || val < 50 || val > 100) return l10n.invalid;
                  return null;
                },
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: CustomTextField(
                label: l10n.heartRateBpm,
                hint: '72',
                controller: heartRateCtrl,
                keyboardType: TextInputType.number,
                prefixIcon: const Icon(Icons.favorite_rounded,
                    color: AppColors.riskCritical, size: 20),
                validator: (v) {
                  if (v == null || v.isEmpty) return l10n.required;
                  final val = int.tryParse(v);
                  if (val == null || val < 20 || val > 250) return l10n.invalid;
                  return null;
                },
              ),
            ),
          ],
        ),

        const SizedBox(height: 16),

        // Info card
        GlassCard(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              const Icon(Icons.info_outline_rounded,
                  color: AppColors.secondary, size: 20),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  l10n.labInfoNote,
                  style: TextStyle(
                    color: AppColors.textSecondaryDark.withOpacity(0.8),
                    fontSize: 12,
                    height: 1.5,
                  ),
                ),
              ),
            ],
          ),
        ),

        const SizedBox(height: 24),
      ],
    );
  }
}

class _SectionTitle extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;

  const _SectionTitle(
      {required this.icon, required this.title, required this.subtitle});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 44,
          height: 44,
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [AppColors.primary, AppColors.secondary],
            ),
            borderRadius: BorderRadius.circular(14),
          ),
          child: Icon(icon, color: Colors.white, size: 22),
        ),
        const SizedBox(width: 14),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 18,
                fontWeight: FontWeight.w700,
              ),
            ),
            Text(
              subtitle,
              style: TextStyle(
                color: AppColors.textSecondaryDark.withOpacity(0.7),
                fontSize: 12,
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _GenderOption extends StatelessWidget {
  final String label;
  final IconData icon;
  final bool selected;
  final VoidCallback onTap;

  const _GenderOption({
    required this.label,
    required this.icon,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.symmetric(vertical: 12),
          decoration: BoxDecoration(
            color: selected
                ? AppColors.primary.withOpacity(0.2)
                : Colors.transparent,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: selected ? AppColors.primary : AppColors.glassBorder,
            ),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                icon,
                color: selected ? AppColors.primary : AppColors.textSecondaryDark,
                size: 20,
              ),
              const SizedBox(width: 8),
              Text(
                label,
                style: TextStyle(
                  color: selected ? AppColors.primary : AppColors.textSecondaryDark,
                  fontWeight: selected ? FontWeight.w600 : FontWeight.w400,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

extension StringCapExtension on String {
  String capitalize() {
    if (isEmpty) return this;
    return '${this[0].toUpperCase()}${substring(1)}';
  }
}
