import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/extensions/context_extensions.dart';
import '../../../services/supabase_service.dart';
import '../../../shared/widgets/glass_card.dart';
import '../../../shared/widgets/gradient_background.dart';
import '../../../shared/widgets/premium_button.dart';

class HealthLogScreen extends ConsumerStatefulWidget {
  const HealthLogScreen({super.key});

  @override
  ConsumerState<HealthLogScreen> createState() => _HealthLogScreenState();
}

class _HealthLogScreenState extends ConsumerState<HealthLogScreen> {
  final _bpSysCtrl = TextEditingController();
  final _bpDiaCtrl = TextEditingController();
  final _hrCtrl = TextEditingController();
  final _spo2Ctrl = TextEditingController();
  final _weightCtrl = TextEditingController();
  final _tempCtrl = TextEditingController();
  final _glucoseCtrl = TextEditingController();
  final _stepsCtrl = TextEditingController();
  final _sleepCtrl = TextEditingController();
  final _notesCtrl = TextEditingController();
  String _mood = 'good';
  bool _isSaving = false;

  final _moods = [
    ('excellent', '😄', AppColors.riskLow),
    ('good', '🙂', AppColors.secondary),
    ('fair', '😐', AppColors.riskModerate),
    ('poor', '😟', AppColors.riskHigh),
    ('terrible', '😰', AppColors.riskCritical),
  ];

  @override
  void dispose() {
    for (final ctrl in [
      _bpSysCtrl, _bpDiaCtrl, _hrCtrl, _spo2Ctrl,
      _weightCtrl, _tempCtrl, _glucoseCtrl, _stepsCtrl,
      _sleepCtrl, _notesCtrl,
    ]) {
      ctrl.dispose();
    }
    super.dispose();
  }

  Future<void> _save() async {
    setState(() => _isSaving = true);
    try {
      await SupabaseService.logHealthVitals(
        bpSystolic: int.tryParse(_bpSysCtrl.text),
        bpDiastolic: int.tryParse(_bpDiaCtrl.text),
        heartRate: int.tryParse(_hrCtrl.text),
        oxygen: double.tryParse(_spo2Ctrl.text),
        weight: double.tryParse(_weightCtrl.text),
        temperature: double.tryParse(_tempCtrl.text),
        bloodGlucose: double.tryParse(_glucoseCtrl.text),
        steps: int.tryParse(_stepsCtrl.text),
        sleepHours: double.tryParse(_sleepCtrl.text),
        mood: _mood,
        notes: _notesCtrl.text.trim().isNotEmpty ? _notesCtrl.text.trim() : null,
      );

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(context.l10n.healthLogSaved),
            backgroundColor: AppColors.riskLow,
            behavior: SnackBarBehavior.floating,
          ),
        );
        Navigator.of(context).pop();
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to save: $e'),
            backgroundColor: AppColors.riskCritical,
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.backgroundDark,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        title: const Text(
          'Log Health Vitals',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.w700),
        ),
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: GradientBackground(
        showOrbs: false,
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 100),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Blood Pressure
              _Section(
                title: 'Blood Pressure',
                icon: Icons.water_drop_rounded,
                color: AppColors.secondary,
                child: Row(
                  children: [
                    Expanded(
                      child: _VitalInput(
                        ctrl: _bpSysCtrl,
                        label: 'Systolic',
                        unit: 'mmHg',
                        hint: '120',
                        type: TextInputType.number,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _VitalInput(
                        ctrl: _bpDiaCtrl,
                        label: 'Diastolic',
                        unit: 'mmHg',
                        hint: '80',
                        type: TextInputType.number,
                      ),
                    ),
                  ],
                ),
              ).animate().fadeIn(delay: 100.ms),

              const SizedBox(height: 16),

              // Heart Rate & SpO2
              Row(
                children: [
                  Expanded(
                    child: _Section(
                      title: 'Heart Rate',
                      icon: Icons.favorite_rounded,
                      color: AppColors.riskCritical,
                      child: _VitalInput(
                        ctrl: _hrCtrl,
                        label: 'BPM',
                        unit: 'bpm',
                        hint: '72',
                        type: TextInputType.number,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _Section(
                      title: 'Oxygen SpO2',
                      icon: Icons.air_rounded,
                      color: AppColors.riskLow,
                      child: _VitalInput(
                        ctrl: _spo2Ctrl,
                        label: '%',
                        unit: '%',
                        hint: '98',
                        type: const TextInputType.numberWithOptions(decimal: true),
                      ),
                    ),
                  ),
                ],
              ).animate().fadeIn(delay: 150.ms),

              const SizedBox(height: 16),

              // Weight & Temperature
              Row(
                children: [
                  Expanded(
                    child: _Section(
                      title: 'Weight',
                      icon: Icons.monitor_weight_rounded,
                      color: AppColors.primary,
                      child: _VitalInput(
                        ctrl: _weightCtrl,
                        label: 'kg',
                        unit: 'kg',
                        hint: '70.0',
                        type: const TextInputType.numberWithOptions(decimal: true),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _Section(
                      title: 'Temperature',
                      icon: Icons.thermostat_rounded,
                      color: AppColors.riskModerate,
                      child: _VitalInput(
                        ctrl: _tempCtrl,
                        label: '°C',
                        unit: '°C',
                        hint: '36.6',
                        type: const TextInputType.numberWithOptions(decimal: true),
                      ),
                    ),
                  ),
                ],
              ).animate().fadeIn(delay: 200.ms),

              const SizedBox(height: 16),

              // Blood Glucose & Steps
              Row(
                children: [
                  Expanded(
                    child: _Section(
                      title: 'Blood Glucose',
                      icon: Icons.opacity_rounded,
                      color: AppColors.accent,
                      child: _VitalInput(
                        ctrl: _glucoseCtrl,
                        label: 'mg/dL',
                        unit: 'mg/dL',
                        hint: '90',
                        type: const TextInputType.numberWithOptions(decimal: true),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _Section(
                      title: 'Steps Today',
                      icon: Icons.directions_walk_rounded,
                      color: AppColors.riskLow,
                      child: _VitalInput(
                        ctrl: _stepsCtrl,
                        label: 'steps',
                        unit: '',
                        hint: '8000',
                        type: TextInputType.number,
                      ),
                    ),
                  ),
                ],
              ).animate().fadeIn(delay: 250.ms),

              const SizedBox(height: 16),

              // Sleep
              _Section(
                title: 'Sleep Hours',
                icon: Icons.bedtime_rounded,
                color: const Color(0xFF7C4DFF),
                child: _VitalInput(
                  ctrl: _sleepCtrl,
                  label: 'Hours',
                  unit: 'hrs',
                  hint: '7.5',
                  type: const TextInputType.numberWithOptions(decimal: true),
                ),
              ).animate().fadeIn(delay: 300.ms),

              const SizedBox(height: 16),

              // Mood
              GlassCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const Icon(Icons.emoji_emotions_rounded,
                            color: AppColors.riskModerate, size: 20),
                        const SizedBox(width: 10),
                        const Text(
                          'How are you feeling?',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceAround,
                      children: _moods.map((m) {
                        final isSelected = _mood == m.$1;
                        return GestureDetector(
                          onTap: () => setState(() => _mood = m.$1),
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 200),
                            padding: const EdgeInsets.symmetric(
                                horizontal: 12, vertical: 8),
                            decoration: BoxDecoration(
                              color: isSelected
                                  ? m.$3.withOpacity(0.2)
                                  : Colors.transparent,
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(
                                color: isSelected
                                    ? m.$3
                                    : AppColors.glassBorder,
                              ),
                            ),
                            child: Column(
                              children: [
                                Text(m.$2,
                                    style: const TextStyle(fontSize: 22)),
                                const SizedBox(height: 4),
                                Text(
                                  m.$1[0].toUpperCase() + m.$1.substring(1),
                                  style: TextStyle(
                                    color: isSelected ? m.$3 : AppColors.textSecondaryDark,
                                    fontSize: 10,
                                    fontWeight: isSelected
                                        ? FontWeight.w600
                                        : FontWeight.w400,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                  ],
                ),
              ).animate().fadeIn(delay: 350.ms),

              const SizedBox(height: 16),

              // Notes
              GlassCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const Icon(Icons.notes_rounded,
                            color: AppColors.primary, size: 20),
                        const SizedBox(width: 10),
                        const Text(
                          'Notes',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: _notesCtrl,
                      maxLines: 3,
                      style: const TextStyle(color: Colors.white, fontSize: 13),
                      decoration: InputDecoration(
                        hintText: 'Any symptoms, medications, or observations...',
                        hintStyle: TextStyle(
                          color: AppColors.textSecondaryDark.withOpacity(0.4),
                          fontSize: 13,
                        ),
                        border: InputBorder.none,
                        contentPadding: EdgeInsets.zero,
                      ),
                    ),
                  ],
                ),
              ).animate().fadeIn(delay: 400.ms),

              const SizedBox(height: 24),

              PremiumButton(
                text: 'Save Health Log',
                onPressed: _isSaving ? null : _save,
                isLoading: _isSaving,
                prefixIcon: const Icon(
                    Icons.save_alt_rounded, color: Colors.white, size: 18),
              ).animate().fadeIn(delay: 450.ms),
            ],
          ),
        ),
      ),
    );
  }
}

class _Section extends StatelessWidget {
  final String title;
  final IconData icon;
  final Color color;
  final Widget child;

  const _Section({
    required this.title,
    required this.icon,
    required this.color,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    return GlassCard(
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: color, size: 16),
              const SizedBox(width: 6),
              Text(
                title,
                style: TextStyle(
                  color: AppColors.textSecondaryDark.withOpacity(0.8),
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          child,
        ],
      ),
    );
  }
}

class _VitalInput extends StatelessWidget {
  final TextEditingController ctrl;
  final String label;
  final String unit;
  final String hint;
  final TextInputType type;

  const _VitalInput({
    required this.ctrl,
    required this.label,
    required this.unit,
    required this.hint,
    required this.type,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: TextField(
            controller: ctrl,
            keyboardType: type,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 20,
              fontWeight: FontWeight.w700,
            ),
            decoration: InputDecoration(
              hintText: hint,
              hintStyle: TextStyle(
                color: AppColors.textSecondaryDark.withOpacity(0.3),
                fontSize: 18,
                fontWeight: FontWeight.w400,
              ),
              border: InputBorder.none,
              contentPadding: EdgeInsets.zero,
              isDense: true,
            ),
          ),
        ),
        if (unit.isNotEmpty)
          Text(
            unit,
            style: TextStyle(
              color: AppColors.textSecondaryDark.withOpacity(0.5),
              fontSize: 11,
            ),
          ),
      ],
    );
  }
}
