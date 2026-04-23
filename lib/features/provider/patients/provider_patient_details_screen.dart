import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import '../../../blocs/auth/auth_cubit.dart';
import '../../../blocs/health/health_cubit.dart';
import '../../../core/utils/health_classification.dart';
import '../../../blocs/medication/medication_cubit.dart';
import '../../../blocs/weekly_summary/weekly_summary_cubit.dart';
import '../../../blocs/provider/provider_patients_cubit.dart';
import '../../../core/localization/l10n/generated/app_localizations.dart';
import '../../../models/blood_pressure_entry_model.dart';
import '../../../models/blood_sugar_entry_model.dart';
import '../../../models/medication_plan_model.dart';

class ProviderPatientDetailsScreen extends StatefulWidget {
  final String patientId;

  const ProviderPatientDetailsScreen({super.key, required this.patientId});

  @override
  State<ProviderPatientDetailsScreen> createState() =>
      _ProviderPatientDetailsScreenState();
}

class _ProviderPatientDetailsScreenState
    extends State<ProviderPatientDetailsScreen> {
  @override
  void initState() {
    super.initState();
    context.read<MedicationCubit>().loadPlansForPatient(widget.patientId);
    context.read<WeeklySummaryCubit>().load(widget.patientId);
    context.read<HealthCubit>().loadBloodSugar(widget.patientId);
    context.read<HealthCubit>().loadBloodPressure(widget.patientId);
  }

  Future<void> _confirmUnlink(BuildContext context, String patientName) async {
    final l10n = AppLocalizations.of(context)!;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogCtx) => AlertDialog(
        title: Text('$patientName?',
            style: const TextStyle(fontWeight: FontWeight.bold)),
        content: Text(l10n.provRemovePatientBody),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogCtx).pop(false),
            child: Text(l10n.cancelLabel),
          ),
          TextButton(
            onPressed: () => Navigator.of(dialogCtx).pop(true),
            child: Text(
              l10n.provRemovePatient,
              style: TextStyle(color: Theme.of(context).colorScheme.error),
            ),
          ),
        ],
      ),
    );

    if (confirmed != true || !context.mounted) return;

    final providerId = context.read<AuthCubit>().state.user?.id ?? '';
    await context.read<ProviderPatientsCubit>().unlinkPatient(
          providerId: providerId,
          patientUserId: widget.patientId,
        );

    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(l10n.provPatientUnlinked)),
    );
    context.pop();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    // Resolve patient name from the already-loaded patients list.
    final patient = context
        .watch<ProviderPatientsCubit>()
        .state
        .patients
        .where((p) => p.id == widget.patientId)
        .firstOrNull;

    final l10n = AppLocalizations.of(context)!;
    final patientName = patient?.fullName.isNotEmpty == true
        ? patient!.fullName
        : l10n.patientLabel(widget.patientId.substring(0, 8));

    return Scaffold(
      appBar: AppBar(
        title: Text(patientName),
        actions: [
          PopupMenuButton<String>(
            onSelected: (value) {
              if (value == 'remove') {
                _confirmUnlink(context, patientName);
              }
            },
            itemBuilder: (_) => [
              PopupMenuItem(
                value: 'remove',
                child: Row(
                  children: [
                    Icon(Icons.link_off_rounded,
                        color: Theme.of(context).colorScheme.error, size: 20),
                    const SizedBox(width: 10),
                    Text(
                      l10n.provRemovePatient,
                      style: TextStyle(
                          color: Theme.of(context).colorScheme.error),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // ── Patient header ──────────────────────────────────
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: theme.colorScheme.primary.withValues(alpha: 0.08),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Row(
                children: [
                  CircleAvatar(
                    radius: 30,
                    backgroundColor:
                        theme.colorScheme.primary.withValues(alpha: 0.18),
                    child: Icon(Icons.person_rounded,
                        size: 32, color: theme.colorScheme.primary),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(patientName,
                            style: theme.textTheme.titleLarge
                                ?.copyWith(fontWeight: FontWeight.bold)),
                        if (patient?.patientIdentifier != null)
                          Text(
                            'ID: ${patient!.patientIdentifier}',
                            style: theme.textTheme.bodySmall?.copyWith(
                                color: theme.colorScheme.onSurface
                                    .withValues(alpha: 0.6)),
                          ),
                        const SizedBox(height: 6),
                        Wrap(
                          spacing: 12,
                          children: [
                            if (patient?.age != null)
                              _PatientChip(
                                icon: Icons.cake_outlined,
                                label: '${patient!.age} yrs',
                                theme: theme,
                              ),
                            if (patient?.weightKg != null)
                              _PatientChip(
                                icon: Icons.monitor_weight_outlined,
                                label: '${patient!.weightKg!.toStringAsFixed(patient.weightKg! % 1 == 0 ? 0 : 1)} kg',
                                theme: theme,
                              ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 28),

            // ── Action buttons ──────────────────────────────────
            Row(
              children: [
                Expanded(
                  child: _ActionButton(
                    icon: Icons.medication_rounded,
                    label: l10n.provAddMedication,
                    onTap: () => context.push(
                        '/provider/patients/${widget.patientId}/add_medication'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _ActionButton(
                    icon: Icons.calendar_month_rounded,
                    label: l10n.provAddAppointment,
                    onTap: () => context.push(
                        '/provider/patients/${widget.patientId}/add_appointment'),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 32),

            // ── Medication Plans ────────────────────────────────
            Text(l10n.provMedicationPlans,
                style: theme.textTheme.titleMedium
                    ?.copyWith(fontWeight: FontWeight.bold)),
            const SizedBox(height: 12),
            _MedicationSection(
              patientId: widget.patientId,
              currentProviderId:
                  context.read<AuthCubit>().state.user?.id ?? '',
            ),
            const SizedBox(height: 32),

            // ── Adherence – Last 7 Days ─────────────────────────
            Text(l10n.provAdherence7Days,
                style: theme.textTheme.titleMedium
                    ?.copyWith(fontWeight: FontWeight.bold)),
            const SizedBox(height: 12),
            _AdherenceSection(patientId: widget.patientId),
            const SizedBox(height: 32),

            // ── Blood Sugar Readings ────────────────────────────
            Text(
              l10n.bloodSugarReadings,
              style: theme.textTheme.titleMedium
                  ?.copyWith(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            const _ProviderBloodSugarSection(),
            const SizedBox(height: 32),

            // ── Blood Pressure Readings ─────────────────────────
            Text(
              l10n.bloodPressureReadings,
              style: theme.textTheme.titleMedium
                  ?.copyWith(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            const _ProviderBloodPressureSection(),
            const SizedBox(height: 32),
          ],
        ),
      ),
    );
  }
}

// ──────────────────────────────────────────────────────────────────
// PATIENT INFO CHIP
// ──────────────────────────────────────────────────────────────────
class _PatientChip extends StatelessWidget {
  final IconData icon;
  final String label;
  final ThemeData theme;

  const _PatientChip({
    required this.icon,
    required this.label,
    required this.theme,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon,
            size: 14,
            color: theme.colorScheme.onSurface.withValues(alpha: 0.55)),
        const SizedBox(width: 4),
        Text(
          label,
          style: theme.textTheme.bodySmall?.copyWith(
            color: theme.colorScheme.onSurface.withValues(alpha: 0.7),
          ),
        ),
      ],
    );
  }
}

// ──────────────────────────────────────────────────────────────────
// ACTION BUTTON CARD
// ──────────────────────────────────────────────────────────────────
class _ActionButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  const _ActionButton(
      {required this.icon, required this.label, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 20),
        decoration: BoxDecoration(
          color: theme.colorScheme.primary,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Column(
          children: [
            Icon(icon, color: Colors.white, size: 28),
            const SizedBox(height: 8),
            Text(
              label,
              textAlign: TextAlign.center,
              style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w600,
                  fontSize: 13),
            ),
          ],
        ),
      ),
    );
  }
}

// ──────────────────────────────────────────────────────────────────
// MEDICATION PLANS (inline)
// ──────────────────────────────────────────────────────────────────
class _MedicationSection extends StatelessWidget {
  final String patientId;
  final String currentProviderId;

  const _MedicationSection({
    required this.patientId,
    required this.currentProviderId,
  });

  Future<void> _confirmDelete(
    BuildContext context,
    MedicationPlanModel plan,
    AppLocalizations l10n,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogCtx) => AlertDialog(
        title: Text(plan.medicationName,
            style: const TextStyle(fontWeight: FontWeight.bold)),
        content: Text(l10n.provDeleteMedicationBody),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogCtx).pop(false),
            child: Text(l10n.cancelLabel),
          ),
          TextButton(
            onPressed: () => Navigator.of(dialogCtx).pop(true),
            child: Text(l10n.provDeleteMedication,
                style: TextStyle(
                    color: Theme.of(context).colorScheme.error)),
          ),
        ],
      ),
    );
    if (confirmed != true || !context.mounted) return;
    context.read<MedicationCubit>().deletePlan(
          planId: plan.id,
          patientId: patientId,
        );
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(l10n.provMedicationDeleted)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n  = AppLocalizations.of(context)!;

    return BlocBuilder<MedicationCubit, MedicationState>(
      builder: (context, state) {
        if (state.isLoading) {
          return const Center(child: CircularProgressIndicator());
        }

        if (state.plans.isEmpty) {
          return Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: theme.colorScheme.onSurface.withValues(alpha: 0.04),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Row(
              children: [
                Icon(Icons.medication_outlined,
                    color: theme.colorScheme.onSurface.withValues(alpha: 0.3)),
                const SizedBox(width: 12),
                Text(l10n.provNoMedicationPlans,
                    style: theme.textTheme.bodyMedium?.copyWith(
                        color: theme.colorScheme.onSurface
                            .withValues(alpha: 0.5))),
              ],
            ),
          );
        }

        return Column(
          children: state.plans.map((plan) {
            final isOwner = plan.providerId == currentProviderId;
            return Container(
              margin: const EdgeInsets.only(bottom: 10),
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: theme.cardTheme.color,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                    color: theme.colorScheme.onSurface.withValues(alpha: 0.08)),
              ),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: theme.colorScheme.primary.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(Icons.medication_rounded,
                        color: theme.colorScheme.primary),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(plan.medicationName,
                            style:
                                const TextStyle(fontWeight: FontWeight.bold)),
                        const SizedBox(height: 2),
                        Text(
                          '${plan.dosage} · ${plan.frequencyPerDay}x/day · ${plan.durationDays} days',
                          style: theme.textTheme.bodySmall?.copyWith(
                              color: theme.colorScheme.onSurface
                                  .withValues(alpha: 0.6)),
                        ),
                      ],
                    ),
                  ),
                  Text(
                    DateFormat('MMM dd').format(plan.startDate),
                    style: theme.textTheme.labelSmall?.copyWith(
                        color: theme.colorScheme.onSurface
                            .withValues(alpha: 0.4)),
                  ),
                  if (isOwner)
                    IconButton(
                      icon: Icon(Icons.delete_outline_rounded,
                          size: 20, color: theme.colorScheme.error),
                      tooltip: l10n.provDeleteMedication,
                      onPressed: state.isSaving
                          ? null
                          : () => _confirmDelete(context, plan, l10n),
                    ),
                ],
              ),
            );
          }).toList(),
        );
      },
    );
  }
}

// ──────────────────────────────────────────────────────────────────
// ADHERENCE SECTION (inline)
// ──────────────────────────────────────────────────────────────────
class _AdherenceSection extends StatefulWidget {
  final String patientId;
  const _AdherenceSection({required this.patientId});

  @override
  State<_AdherenceSection> createState() => _AdherenceSectionState();
}

class _AdherenceSectionState extends State<_AdherenceSection> {
  String? _selectedPlanId;

  void _onPlanChanged(String? planId) {
    setState(() => _selectedPlanId = planId);
    context.read<WeeklySummaryCubit>().load(widget.patientId, planId: planId);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    const tealColor = Color(0xFF63918B);
    const redColor = Color(0xFFF06565);
    const yellowColor = Color(0xFFF9C03C);
    final plans = context.watch<MedicationCubit>().state.plans;

    return BlocBuilder<WeeklySummaryCubit, WeeklySummaryState>(
      builder: (context, state) {
        if (state.isLoading) {
          return const Center(child: CircularProgressIndicator());
        }

        if (state.error != null) {
          return Text(state.error!,
              style: TextStyle(color: theme.colorScheme.error));
        }

        final summary = state.summary;
        if (summary == null) {
          return Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: theme.colorScheme.onSurface.withValues(alpha: 0.04),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Text(AppLocalizations.of(context)!.noAdherenceData,
                style: theme.textTheme.bodyMedium?.copyWith(
                    color:
                        theme.colorScheme.onSurface.withValues(alpha: 0.5))),
          );
        }

        final statusColor = _statusColor(summary.adherenceStatus);

        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Medication filter
            if (plans.isNotEmpty) ...[
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                decoration: BoxDecoration(
                  color: theme.cardTheme.color ?? theme.colorScheme.surface,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: theme.colorScheme.onSurface.withValues(alpha: 0.1),
                  ),
                ),
                child: DropdownButtonHideUnderline(
                  child: DropdownButton<String?>(
                    value: _selectedPlanId,
                    isExpanded: true,
                    icon: const Icon(Icons.filter_list_rounded, size: 18),
                    items: [
                      DropdownMenuItem<String?>(
                        value: null,
                        child: Text(AppLocalizations.of(context)!.allMedications),
                      ),
                      ...plans.map(
                        (p) => DropdownMenuItem<String?>(
                          value: p.id,
                          child: Text(p.medicationName,
                              overflow: TextOverflow.ellipsis),
                        ),
                      ),
                    ],
                    onChanged: _onPlanChanged,
                  ),
                ),
              ),
              const SizedBox(height: 12),
            ],
            // Date range
            Text(
              '${DateFormat('MMM dd').format(summary.startDate)} – '
              '${DateFormat('MMM dd, yyyy').format(summary.endDate)}',
              style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurface.withValues(alpha: 0.5),
                  fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 12),

            // Stats row
            Row(
              children: [
                _StatChip(label: AppLocalizations.of(context)!.takenLabel, value: summary.takenCount, color: tealColor),
                const SizedBox(width: 8),
                _StatChip(label: AppLocalizations.of(context)!.skippedLabel, value: summary.skippedCount, color: yellowColor),
                const SizedBox(width: 8),
                _StatChip(label: AppLocalizations.of(context)!.missedLabel, value: summary.missedCount, color: redColor),
              ],
            ),
            const SizedBox(height: 12),

            // Adherence status
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
              decoration: BoxDecoration(
                color: statusColor.withValues(alpha: 0.08),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: statusColor.withValues(alpha: 0.3)),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(localizeAdherenceStatus(summary.adherenceStatus, AppLocalizations.of(context)!),
                      style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.bold, color: statusColor)),
                  Text(
                    '${summary.adherencePercentage.toStringAsFixed(0)}%',
                    style: theme.textTheme.headlineSmall?.copyWith(
                        fontWeight: FontWeight.bold, color: statusColor),
                  ),
                ],
              ),
            ),

            // Skipped reasons
            if (summary.skippedReasons.isNotEmpty) ...[
              const SizedBox(height: 16),
              Text(AppLocalizations.of(context)!.skippedReasons,
                  style: theme.textTheme.bodyMedium
                      ?.copyWith(fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),
              ...summary.skippedReasons.map((r) => Container(
                    margin: const EdgeInsets.only(bottom: 8),
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: theme.cardTheme.color,
                      borderRadius: BorderRadius.circular(12),
                      border:
                          Border.all(color: Colors.orange.withValues(alpha: 0.3)),
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.info_outline_rounded,
                            color: Colors.orange, size: 18),
                        const SizedBox(width: 10),
                        Expanded(
                            child:
                                Text(r, style: theme.textTheme.bodyMedium)),
                      ],
                    ),
                  )),
            ],
          ],
        );
      },
    );
  }

  Color _statusColor(String status) {
    if (status == 'On Track') return const Color(0xFF63918B);
    if (status == 'Needs Attention') return Colors.orange;
    return Colors.red;
  }
}

class _StatChip extends StatelessWidget {
  final String label;
  final int value;
  final Color color;

  const _StatChip(
      {required this.label, required this.value, required this.color});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 14),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.08),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: color.withValues(alpha: 0.25)),
        ),
        child: Column(
          children: [
            Text('$value',
                style: theme.textTheme.headlineSmall
                    ?.copyWith(fontWeight: FontWeight.bold, color: color)),
            const SizedBox(height: 2),
            Text(label,
                style: theme.textTheme.labelSmall
                    ?.copyWith(color: color, fontWeight: FontWeight.w600)),
          ],
        ),
      ),
    );
  }
}

// ──────────────────────────────────────────────────────────────────
// BLOOD SUGAR SECTION (inline, provider view)
// ──────────────────────────────────────────────────────────────────
class _ProviderBloodSugarSection extends StatelessWidget {
  const _ProviderBloodSugarSection();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return BlocBuilder<HealthCubit, HealthState>(
      buildWhen: (prev, curr) =>
          prev.bloodSugarHistory != curr.bloodSugarHistory ||
          prev.isLoadingBloodSugar != curr.isLoadingBloodSugar,
      builder: (context, state) {
        if (state.isLoadingBloodSugar) {
          return const Center(
              child: SizedBox(
                  height: 24,
                  width: 24,
                  child: CircularProgressIndicator(strokeWidth: 2)));
        }

        if (state.bloodSugarHistory.isEmpty) {
          return Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: theme.colorScheme.onSurface.withValues(alpha: 0.04),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Text(
              AppLocalizations.of(context)!.noBloodSugarReadings,
              style: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.colorScheme.onSurface.withValues(alpha: 0.5)),
            ),
          );
        }

        return Column(
          children: state.bloodSugarHistory
              .map((e) => _ProviderBsReadingTile(entry: e, theme: theme))
              .toList(),
        );
      },
    );
  }
}

// ──────────────────────────────────────────────────────────────────
// BLOOD PRESSURE SECTION (inline, provider view)
// ──────────────────────────────────────────────────────────────────
class _ProviderBloodPressureSection extends StatelessWidget {
  const _ProviderBloodPressureSection();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return BlocBuilder<HealthCubit, HealthState>(
      buildWhen: (prev, curr) =>
          prev.bloodPressureHistory != curr.bloodPressureHistory ||
          prev.isLoadingBloodPressure != curr.isLoadingBloodPressure,
      builder: (context, state) {
        if (state.isLoadingBloodPressure) {
          return const Center(
              child: SizedBox(
                  height: 24,
                  width: 24,
                  child: CircularProgressIndicator(strokeWidth: 2)));
        }

        if (state.bloodPressureHistory.isEmpty) {
          return Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: theme.colorScheme.onSurface.withValues(alpha: 0.04),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Text(
              AppLocalizations.of(context)!.noBloodPressureReadings,
              style: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.colorScheme.onSurface.withValues(alpha: 0.5)),
            ),
          );
        }

        return Column(
          children: state.bloodPressureHistory
              .map((e) => _ProviderBpReadingTile(entry: e, theme: theme))
              .toList(),
        );
      },
    );
  }
}

class _ProviderBpReadingTile extends StatelessWidget {
  final BloodPressureEntryModel entry;
  final ThemeData theme;

  const _ProviderBpReadingTile({required this.entry, required this.theme});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final cls = classifyBloodPressure(entry.systolic, entry.diastolic);
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: theme.cardTheme.color ?? theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
            color: theme.colorScheme.onSurface.withValues(alpha: 0.08)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.baseline,
                textBaseline: TextBaseline.alphabetic,
                children: [
                  Text(
                    '${entry.systolic}/${entry.diastolic}',
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(width: 4),
                  Text(
                    entry.unit,
                    style: theme.textTheme.labelSmall?.copyWith(
                        color: theme.colorScheme.onSurface
                            .withValues(alpha: 0.6)),
                  ),
                  const SizedBox(width: 8),
                  HealthStatusBadge(
                      label: bpStatusLabel(cls.status, l10n), color: cls.color, compact: true),
                ],
              ),
              Text(
                DateFormat('MMM dd, HH:mm').format(entry.timestamp),
                style: theme.textTheme.labelSmall?.copyWith(
                    color: theme.colorScheme.onSurface.withValues(alpha: 0.5)),
              ),
            ],
          ),
          if (entry.nextMeasurement != null) ...[
            const SizedBox(height: 4),
            Text(
              l10n.nextCheckLabel(DateFormat('MMM dd, HH:mm').format(entry.nextMeasurement!)),
              style: theme.textTheme.labelSmall?.copyWith(
                  color: theme.colorScheme.onSurface.withValues(alpha: 0.5)),
            ),
          ],
          if (entry.notes != null && entry.notes!.isNotEmpty) ...[
            const SizedBox(height: 4),
            Text(
              entry.notes!,
              style: theme.textTheme.bodySmall?.copyWith(
                fontStyle: FontStyle.italic,
                color: theme.colorScheme.onSurface.withValues(alpha: 0.6),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _ProviderBsReadingTile extends StatelessWidget {
  final BloodSugarEntryModel entry;
  final ThemeData theme;

  const _ProviderBsReadingTile({required this.entry, required this.theme});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final cls = classifyBloodSugar(entry.value, entry.unit, contextTag: entry.contextTag);
    final parts = [
      if (entry.method != null && entry.method!.isNotEmpty)
        localizeBsMethod(entry.method!, l10n),
      if (entry.contextTag != null && entry.contextTag!.isNotEmpty)
        localizeBsContext(entry.contextTag!, l10n),
    ];

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: theme.cardTheme.color ?? theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
            color: theme.colorScheme.onSurface.withValues(alpha: 0.08)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.baseline,
                textBaseline: TextBaseline.alphabetic,
                children: [
                  Text(
                    entry.value.toStringAsFixed(1),
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(width: 4),
                  Text(
                    entry.unit,
                    style: theme.textTheme.labelSmall?.copyWith(
                        color: theme.colorScheme.onSurface
                            .withValues(alpha: 0.6)),
                  ),
                  const SizedBox(width: 8),
                  HealthStatusBadge(
                      label: bsStatusLabel(cls.status, l10n), color: cls.color, compact: true),
                ],
              ),
              Text(
                DateFormat('MMM dd, HH:mm').format(entry.timestamp),
                style: theme.textTheme.labelSmall?.copyWith(
                    color: theme.colorScheme.onSurface.withValues(alpha: 0.5)),
              ),
            ],
          ),
          if (parts.isNotEmpty) ...[
            const SizedBox(height: 4),
            Text(
              parts.join(' · '),
              style: theme.textTheme.labelMedium?.copyWith(
                color: Colors.redAccent.withValues(alpha: 0.8),
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
          if (entry.nextMeasurement != null) ...[
            const SizedBox(height: 4),
            Text(
              l10n.nextCheckLabel(DateFormat('MMM dd, HH:mm').format(entry.nextMeasurement!)),
              style: theme.textTheme.labelSmall?.copyWith(
                  color: theme.colorScheme.onSurface.withValues(alpha: 0.5)),
            ),
          ],
        ],
      ),
    );
  }
}
