import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../blocs/auth/auth_cubit.dart';
import '../../../blocs/medication/medication_cubit.dart';
import '../../../core/localization/l10n/generated/app_localizations.dart';
import '../../../models/medication_plan_model.dart';

class PatientMedicationsScreen extends StatefulWidget {
  const PatientMedicationsScreen({super.key});

  @override
  State<PatientMedicationsScreen> createState() =>
      _PatientMedicationsScreenState();
}

class _PatientMedicationsScreenState extends State<PatientMedicationsScreen> {
  @override
  void initState() {
    super.initState();
    // Always refresh when the patient opens this screen.
    final patientId = context.read<AuthCubit>().currentUser?.id ?? '';
    if (patientId.isNotEmpty) {
      context.read<MedicationCubit>().loadPlansForPatient(patientId);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context)!;

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.myMedications),
      ),
      body: BlocBuilder<MedicationCubit, MedicationState>(
        builder: (context, state) {
          if (state.isLoading) {
            return const Center(child: CircularProgressIndicator());
          }

          if (state.error != null) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Text(
                  state.error!,
                  style: TextStyle(color: theme.colorScheme.error),
                  textAlign: TextAlign.center,
                ),
              ),
            );
          }

          if (state.plans.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.medication_outlined,
                    size: 64,
                    color: theme.colorScheme.primary.withValues(alpha: 0.4),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    l10n.noMedicationPlansYet,
                    style: theme.textTheme.bodyLarge?.copyWith(
                      color:
                          theme.colorScheme.onSurface.withValues(alpha: 0.5),
                    ),
                  ),
                ],
              ),
            );
          }

          return ListView.separated(
            padding: const EdgeInsets.all(24.0),
            itemCount: state.plans.length,
            separatorBuilder: (_, __) => const SizedBox(height: 16),
            itemBuilder: (context, index) {
              return _buildMedicationCard(context, state.plans[index], l10n);
            },
          );
        },
      ),
    );
  }

  Widget _buildMedicationCard(
      BuildContext context, MedicationPlanModel plan, AppLocalizations l10n) {
    final theme = Theme.of(context);
    final now = DateTime.now();
    final isActive = plan.endDate == null || plan.endDate!.isAfter(now);
    final color = isActive
        ? theme.colorScheme.primary
        : theme.colorScheme.onSurface.withValues(alpha: 0.3);

    final frequencyLabel = plan.frequencyPerDay == 1
        ? l10n.oncePerDay
        : l10n.medTimesPerDay(plan.frequencyPerDay);

    // scheduleTimes is injected by the service from dose_schedules.
    // Plans that had no schedule times selected will have an empty list.
    final timeLabel = plan.scheduleTimes.isNotEmpty
        ? plan.scheduleTimes.join(' • ')
        : l10n.flexibleTime;

    String durationLabel;
    if (plan.endDate == null) {
      durationLabel = l10n.medicationOngoing;
    } else if (!isActive) {
      durationLabel = l10n.medicationCompleted;
    } else {
      final daysLeft = plan.endDate!.difference(now).inDays;
      durationLabel = daysLeft <= 1 ? l10n.endsToday : l10n.endsInDays(daysLeft);
    }

    // Localize units stored in the dosage string (e.g. "500 mg" → "500 ملغ").
    final localizedDosage = plan.dosage.replaceAll('mg', l10n.mgUnit);

    return Card(
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(Icons.medication_rounded, color: color),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    plan.medicationName,
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: isActive
                          ? null
                          : theme.colorScheme.onSurface
                              .withValues(alpha: 0.5),
                      decoration:
                          isActive ? null : TextDecoration.lineThrough,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '$localizedDosage • $frequencyLabel',
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: theme.colorScheme.onSurface
                          .withValues(alpha: 0.6),
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    timeLabel,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.onSurface
                          .withValues(alpha: 0.45),
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    durationLabel,
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: isActive
                          ? theme.colorScheme.secondary
                          : theme.colorScheme.onSurface
                              .withValues(alpha: 0.4),
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  if (plan.providerName != null &&
                      plan.providerName!.isNotEmpty) ...[
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        Icon(
                          Icons.person_outline_rounded,
                          size: 14,
                          color: theme.colorScheme.onSurface
                              .withValues(alpha: 0.45),
                        ),
                        const SizedBox(width: 4),
                        Text(
                          plan.providerName!.replaceFirst('Dr. ', '${l10n.doctorPrefix} '),
                          style: theme.textTheme.labelSmall?.copyWith(
                            color: theme.colorScheme.onSurface
                                .withValues(alpha: 0.55),
                          ),
                        ),
                      ],
                    ),
                  ],
                  if (plan.notes != null && plan.notes!.isNotEmpty) ...[
                    const SizedBox(height: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 10, vertical: 8),
                      decoration: BoxDecoration(
                        color: theme.colorScheme.onSurface
                            .withValues(alpha: 0.04),
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(
                          color: theme.colorScheme.onSurface
                              .withValues(alpha: 0.08),
                        ),
                      ),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Icon(
                            Icons.notes_rounded,
                            size: 14,
                            color: theme.colorScheme.onSurface
                                .withValues(alpha: 0.45),
                          ),
                          const SizedBox(width: 6),
                          Expanded(
                            child: Text(
                              plan.notes!,
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: theme.colorScheme.onSurface
                                    .withValues(alpha: 0.65),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
