import 'package:flutter/material.dart';
import '../localization/l10n/generated/app_localizations.dart';

// ─── Blood Sugar ──────────────────────────────────────────────────────────────

enum BloodSugarStatus { criticalLow, low, normal, elevated, high, criticalHigh }

class BloodSugarClassification {
  final BloodSugarStatus status;
  final String label;
  final String recommendation;
  final Color color;

  const BloodSugarClassification({
    required this.status,
    required this.label,
    required this.recommendation,
    required this.color,
  });
}

/// Classifies a blood sugar reading using context-aware ADA thresholds.
/// [unit] is 'mg/dL' or 'mmol/L'. [contextTag] is the DB value
/// ('Fasting', 'Before Breakfast', 'After Lunch', 'Bedtime', etc.).
BloodSugarClassification classifyBloodSugar(
  double value,
  String unit, {
  String? contextTag,
}) {
  final double mg = unit.toLowerCase().contains('mmol') ? value * 18.018 : value;

  // Universal low bounds apply regardless of context.
  if (mg < 54) {
    return BloodSugarClassification(
      status: BloodSugarStatus.criticalLow,
      label: 'Critical Low',
      recommendation: 'Critically low blood sugar. Seek immediate medical attention.',
      color: const Color(0xFFB71C1C),
    );
  }
  if (mg < 70) {
    return BloodSugarClassification(
      status: BloodSugarStatus.low,
      label: 'Low',
      recommendation: 'Blood sugar is low. Have a fast-acting carbohydrate and recheck soon.',
      color: const Color(0xFF1565C0),
    );
  }

  final tag = contextTag?.trim() ?? '';

  if (tag == 'Fasting') {
    if (mg <= 99) return _bs(BloodSugarStatus.normal, const Color(0xFF2E7D32));
    if (mg <= 125) return _bs(BloodSugarStatus.elevated, const Color(0xFFF57F17));
    if (mg <= 249) return _bs(BloodSugarStatus.high, const Color(0xFFE65100));
    return _bs(BloodSugarStatus.criticalHigh, const Color(0xFFB71C1C));
  }

  if (tag == 'Before Breakfast' || tag == 'Before Lunch' || tag == 'Before Dinner') {
    if (mg <= 130) return _bs(BloodSugarStatus.normal, const Color(0xFF2E7D32));
    if (mg <= 249) return _bs(BloodSugarStatus.high, const Color(0xFFE65100));
    return _bs(BloodSugarStatus.criticalHigh, const Color(0xFFB71C1C));
  }

  if (tag == 'After Breakfast' || tag == 'After Lunch' || tag == 'After Dinner') {
    if (mg <= 180) return _bs(BloodSugarStatus.normal, const Color(0xFF2E7D32));
    if (mg <= 249) return _bs(BloodSugarStatus.high, const Color(0xFFE65100));
    return _bs(BloodSugarStatus.criticalHigh, const Color(0xFFB71C1C));
  }

  if (tag == 'Bedtime') {
    if (mg <= 150) return _bs(BloodSugarStatus.normal, const Color(0xFF2E7D32));
    if (mg <= 249) return _bs(BloodSugarStatus.high, const Color(0xFFE65100));
    return _bs(BloodSugarStatus.criticalHigh, const Color(0xFFB71C1C));
  }

  // Random / null / unknown context
  if (mg <= 140) return _bs(BloodSugarStatus.normal, const Color(0xFF2E7D32));
  if (mg <= 199) return _bs(BloodSugarStatus.elevated, const Color(0xFFF57F17));
  if (mg <= 249) return _bs(BloodSugarStatus.high, const Color(0xFFE65100));
  return _bs(BloodSugarStatus.criticalHigh, const Color(0xFFB71C1C));
}

BloodSugarClassification _bs(BloodSugarStatus status, Color color) {
  return BloodSugarClassification(
    status: status,
    label: status.name,
    recommendation: '',
    color: color,
  );
}

// ─── Blood Pressure ───────────────────────────────────────────────────────────

enum BloodPressureStatus { low, normal, elevated, stage1, stage2, crisis }

class BloodPressureClassification {
  final BloodPressureStatus status;
  final String label;
  final String recommendation;
  final Color color;

  const BloodPressureClassification({
    required this.status,
    required this.label,
    required this.recommendation,
    required this.color,
  });
}

/// Classifies blood pressure using AHA/ACC 2017 guidelines.
BloodPressureClassification classifyBloodPressure(int systolic, int diastolic) {
  if (systolic >= 180 || diastolic >= 120) {
    return const BloodPressureClassification(
      status: BloodPressureStatus.crisis,
      label: 'Hypertensive Crisis',
      recommendation: 'Hypertensive crisis. Seek emergency medical care immediately.',
      color: Color(0xFFB71C1C),
    );
  }
  if (systolic < 90 || diastolic < 60) {
    return const BloodPressureClassification(
      status: BloodPressureStatus.low,
      label: 'Low',
      recommendation: 'Blood pressure is low. Stay hydrated and consult your provider if symptoms occur.',
      color: Color(0xFF1565C0),
    );
  }
  if (systolic < 120 && diastolic < 80) {
    return const BloodPressureClassification(
      status: BloodPressureStatus.normal,
      label: 'Normal',
      recommendation: 'Blood pressure is within the healthy range. Keep it up!',
      color: Color(0xFF2E7D32),
    );
  }
  if (systolic < 130 && diastolic < 80) {
    return const BloodPressureClassification(
      status: BloodPressureStatus.elevated,
      label: 'Elevated',
      recommendation: 'Blood pressure is slightly elevated. Reduce sodium and monitor regularly.',
      color: Color(0xFFF57F17),
    );
  }
  if (systolic >= 140 || diastolic >= 90) {
    return const BloodPressureClassification(
      status: BloodPressureStatus.stage2,
      label: 'High – Stage 2',
      recommendation: 'Stage 2 hypertension. Consult your provider promptly for treatment.',
      color: Color(0xFFBF360C),
    );
  }
  return const BloodPressureClassification(
    status: BloodPressureStatus.stage1,
    label: 'High – Stage 1',
    recommendation: 'Stage 1 hypertension. Lifestyle changes and medical consultation are recommended.',
    color: Color(0xFFE65100),
  );
}

// ─── Localization Helpers ─────────────────────────────────────────────────────

String bsStatusLabel(BloodSugarStatus status, AppLocalizations l10n) {
  switch (status) {
    case BloodSugarStatus.criticalLow:
      return l10n.bsStatusCriticalLow;
    case BloodSugarStatus.low:
      return l10n.bsStatusLow;
    case BloodSugarStatus.normal:
      return l10n.bsStatusNormal;
    case BloodSugarStatus.elevated:
      return l10n.bsStatusElevated;
    case BloodSugarStatus.high:
      return l10n.bsStatusHigh;
    case BloodSugarStatus.criticalHigh:
      return l10n.bsStatusCriticalHigh;
  }
}

String bsStatusRec(BloodSugarStatus status, AppLocalizations l10n) {
  switch (status) {
    case BloodSugarStatus.criticalLow:
      return l10n.bsRecCriticalLow;
    case BloodSugarStatus.low:
      return l10n.bsRecLow;
    case BloodSugarStatus.normal:
      return l10n.bsRecNormal;
    case BloodSugarStatus.elevated:
      return l10n.bsRecElevated;
    case BloodSugarStatus.high:
      return l10n.bsRecHigh;
    case BloodSugarStatus.criticalHigh:
      return l10n.bsRecCriticalHigh;
  }
}

String bpStatusLabel(BloodPressureStatus status, AppLocalizations l10n) {
  switch (status) {
    case BloodPressureStatus.low:
      return l10n.bpStatusLow;
    case BloodPressureStatus.normal:
      return l10n.bpStatusNormal;
    case BloodPressureStatus.elevated:
      return l10n.bpStatusElevated;
    case BloodPressureStatus.stage1:
      return l10n.bpStatusStage1;
    case BloodPressureStatus.stage2:
      return l10n.bpStatusStage2;
    case BloodPressureStatus.crisis:
      return l10n.bpStatusCrisis;
  }
}

String bpStatusRec(BloodPressureStatus status, AppLocalizations l10n) {
  switch (status) {
    case BloodPressureStatus.low:
      return l10n.bpRecLow;
    case BloodPressureStatus.normal:
      return l10n.bpRecNormal;
    case BloodPressureStatus.elevated:
      return l10n.bpRecElevated;
    case BloodPressureStatus.stage1:
      return l10n.bpRecStage1;
    case BloodPressureStatus.stage2:
      return l10n.bpRecStage2;
    case BloodPressureStatus.crisis:
      return l10n.bpRecCrisis;
  }
}

String localizeBsMethod(String dbValue, AppLocalizations l10n) {
  switch (dbValue) {
    case 'Fingerstick':
      return l10n.bsMethodFingerstick;
    case 'CGM':
      return l10n.bsMethodCGM;
    case 'Lab Test':
      return l10n.bsMethodLabTest;
    default:
      return dbValue;
  }
}

String localizeBsContext(String dbValue, AppLocalizations l10n) {
  switch (dbValue) {
    case 'Fasting':
      return l10n.bsContextFasting;
    case 'Before Breakfast':
      return l10n.bsContextBeforeBreakfast;
    case 'After Breakfast':
      return l10n.bsContextAfterBreakfast;
    case 'Before Lunch':
      return l10n.bsContextBeforeLunch;
    case 'After Lunch':
      return l10n.bsContextAfterLunch;
    case 'Before Dinner':
      return l10n.bsContextBeforeDinner;
    case 'After Dinner':
      return l10n.bsContextAfterDinner;
    case 'Bedtime':
      return l10n.bsContextBedtime;
    case 'Random':
      return l10n.bsContextRandom;
    default:
      return dbValue;
  }
}

String localizeAdherenceStatus(String dbValue, AppLocalizations l10n) {
  switch (dbValue.toLowerCase()) {
    case 'on track':
      return l10n.adherenceOnTrack;
    case 'needs attention':
      return l10n.adherenceNeedsAttention;
    case 'below target':
      return l10n.adherenceBelowTarget;
    default:
      return dbValue;
  }
}

// ─── Shared UI Widgets ────────────────────────────────────────────────────────

/// Small pill-shaped badge showing the health status label.
class HealthStatusBadge extends StatelessWidget {
  final String label;
  final Color color;
  final bool compact;

  const HealthStatusBadge({
    super.key,
    required this.label,
    required this.color,
    this.compact = false,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(
          horizontal: compact ? 6 : 8, vertical: compact ? 2 : 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withValues(alpha: 0.4), width: 1),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: color,
          fontSize: compact ? 10 : 11,
          fontWeight: FontWeight.bold,
          letterSpacing: 0.3,
        ),
      ),
    );
  }
}

/// Small icon + italic recommendation text for a health reading.
class HealthRecommendationText extends StatelessWidget {
  final String text;
  final Color color;

  const HealthRecommendationText({
    super.key,
    required this.text,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(Icons.info_outline_rounded, size: 14, color: color),
        const SizedBox(width: 6),
        Expanded(
          child: Text(
            text,
            style: theme.textTheme.labelMedium?.copyWith(
              color: color,
              fontStyle: FontStyle.italic,
            ),
          ),
        ),
      ],
    );
  }
}
