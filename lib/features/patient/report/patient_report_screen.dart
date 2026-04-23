import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import '../../../blocs/auth/auth_cubit.dart';
import '../../../blocs/health/health_cubit.dart';
import '../../../blocs/medication/medication_cubit.dart';
import '../../../core/utils/health_classification.dart';
import '../../../models/blood_pressure_entry_model.dart';
import '../../../blocs/weekly_summary/weekly_summary_cubit.dart';
import '../../../core/localization/l10n/generated/app_localizations.dart';
import '../../../models/blood_sugar_entry_model.dart';
import '../../../models/medication_plan_model.dart';
import '../../../models/weekly_summary_model.dart';
import '../../../core/theme/app_colors.dart';

class PatientReportScreen extends StatefulWidget {
  const PatientReportScreen({super.key});

  @override
  State<PatientReportScreen> createState() => _PatientReportScreenState();
}

class _PatientReportScreenState extends State<PatientReportScreen> {
  String? _selectedPlanId;
  late final String _patientId;

  @override
  void initState() {
    super.initState();
    _patientId = context.read<AuthCubit>().currentUser?.id ?? '';
    if (_patientId.isNotEmpty) {
      context.read<WeeklySummaryCubit>().load(_patientId);
      context.read<MedicationCubit>().loadPlansForPatient(_patientId);
      context.read<HealthCubit>().loadBloodSugar(_patientId);
      context.read<HealthCubit>().loadBloodPressure(_patientId);
    }
  }

  void _onPlanChanged(String? planId) {
    setState(() => _selectedPlanId = planId);
    context.read<WeeklySummaryCubit>().load(_patientId, planId: planId);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final Color tealColor = theme.colorScheme.primary;
    const Color redColor = AppColors.error;
    const Color yellowColor = AppColors.warning;

    final l10n = AppLocalizations.of(context)!;

    return Scaffold(
      appBar: AppBar(
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
        title: Text(
          l10n.weeklyReport,
          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 20),
          onPressed: () {
            if (context.canPop()) {
              context.pop();
            } else {
              context.go('/patient/home');
            }
          },
        ),
      ),
      body: BlocBuilder<MedicationCubit, MedicationState>(
        buildWhen: (prev, curr) => prev.plans != curr.plans,
        builder: (context, medState) {
          return BlocBuilder<HealthCubit, HealthState>(
            buildWhen: (prev, curr) =>
                prev.bloodSugarHistory != curr.bloodSugarHistory ||
                prev.isLoadingBloodSugar != curr.isLoadingBloodSugar ||
                prev.bloodPressureHistory != curr.bloodPressureHistory ||
                prev.isLoadingBloodPressure != curr.isLoadingBloodPressure,
            builder: (context, healthState) {
              return BlocBuilder<WeeklySummaryCubit, WeeklySummaryState>(
                builder: (context, state) {
                  if (state.isLoading) {
                    return const Center(child: CircularProgressIndicator());
                  }

                  if (state.error != null) {
                    return Center(
                      child: Text(state.error!,
                          style: TextStyle(color: theme.colorScheme.error)),
                    );
                  }

                  final summary = state.summary;
                  if (summary == null) {
                    return SingleChildScrollView(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 24.0, vertical: 16.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Padding(
                            padding: const EdgeInsets.symmetric(vertical: 32),
                            child: Center(
                              child: Text(l10n.noReportYet,
                                  style: theme.textTheme.bodyLarge),
                            ),
                          ),
                          _BloodSugarSection(
                            entries: healthState.bloodSugarHistory,
                            isLoading: healthState.isLoadingBloodSugar,
                            theme: theme,
                          ),
                          const SizedBox(height: 28),
                          _BloodPressureReportSection(
                            entries: healthState.bloodPressureHistory,
                            isLoading: healthState.isLoadingBloodPressure,
                            theme: theme,
                          ),
                          const SizedBox(height: 48),
                        ],
                      ),
                    );
                  }

                  return _buildReport(
                    context, theme, l10n, summary,
                    tealColor, redColor, yellowColor,
                    plans: medState.plans,
                    bloodSugar: healthState.bloodSugarHistory,
                    isLoadingBs: healthState.isLoadingBloodSugar,
                    bloodPressure: healthState.bloodPressureHistory,
                    isLoadingBp: healthState.isLoadingBloodPressure,
                  );
                },
              );
            },
          );
        },
      ),
    );
  }

  Widget _buildReport(
    BuildContext context,
    ThemeData theme,
    AppLocalizations l10n,
    WeeklySummaryModel summary,
    Color tealColor,
    Color redColor,
    Color yellowColor, {
    required List<MedicationPlanModel> plans,
    required List<BloodSugarEntryModel> bloodSugar,
    required bool isLoadingBs,
    required List<BloodPressureEntryModel> bloodPressure,
    required bool isLoadingBp,
  }) {
    final adherencePct =
        summary.totalDoses > 0 ? summary.adherencePercentage : 100.0;
    final dateRange =
        '${DateFormat('MMM dd').format(summary.startDate).toUpperCase()} - '
        '${DateFormat('MMM dd').format(summary.endDate).toUpperCase()}';

    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Medication filter
          if (plans.isNotEmpty) ...[
            _MedFilterBar(
              plans: plans,
              selectedPlanId: _selectedPlanId,
              onChanged: _onPlanChanged,
              theme: theme,
            ),
            const SizedBox(height: 16),
          ],
          // Stats grid
          Row(
            children: [
              Expanded(
                child: _buildStatCard(context,
                    title: l10n.taken,
                    value: '${summary.takenCount}',
                    icon: Icons.check_circle_rounded,
                    iconColor: tealColor),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: _buildStatCard(context,
                    title: l10n.missed,
                    value: '${summary.missedCount}',
                    icon: Icons.cancel_rounded,
                    iconColor: redColor),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: _buildStatCard(context,
                    title: l10n.skipped,
                    value: '${summary.skippedCount}',
                    icon: Icons.remove_circle_rounded,
                    iconColor: yellowColor,
                    isPillIcon: true),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: _buildStatCard(context,
                    title: l10n.adherence,
                    value: '${adherencePct.toStringAsFixed(0)}%',
                    icon: Icons.bar_chart_rounded,
                    iconColor: tealColor,
                    backgroundColor: tealColor.withValues(alpha: 0.1)),
              ),
            ],
          ),
          const SizedBox(height: 24),

          // Adherence status badge
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: BoxDecoration(
              color: _statusColor(summary.adherenceStatus, theme)
                  .withValues(alpha: 0.08),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                  color: _statusColor(summary.adherenceStatus, theme)
                      .withValues(alpha: 0.3)),
            ),
            child: Row(
              children: [
                Icon(Icons.insights_rounded,
                    color: _statusColor(summary.adherenceStatus, theme)),
                const SizedBox(width: 12),
                Text(
                  localizeAdherenceStatus(summary.adherenceStatus, l10n),
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: _statusColor(summary.adherenceStatus, theme),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 32),

          // Skipped reasons
          if (summary.skippedReasons.isNotEmpty) ...[
            Text(l10n.skippedReasons,
                style: theme.textTheme.titleMedium
                    ?.copyWith(fontWeight: FontWeight.bold)),
            const SizedBox(height: 12),
            ...summary.skippedReasons.map((reason) => Container(
                  margin: const EdgeInsets.only(bottom: 8),
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: theme.cardTheme.color,
                    borderRadius: BorderRadius.circular(16),
                    border:
                        Border.all(color: AppColors.warning.withValues(alpha: 0.3)),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.info_outline_rounded,
                          color: AppColors.warning),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(reason,
                            style: theme.textTheme.bodyMedium?.copyWith(
                                color: theme.colorScheme.onSurface
                                    .withValues(alpha: 0.8))),
                      ),
                    ],
                  ),
                )),
            const SizedBox(height: 32),
          ],

          // Date range header
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              Text(l10n.medicationLog,
                  style: theme.textTheme.titleMedium
                      ?.copyWith(fontWeight: FontWeight.bold)),
              Text(
                dateRange,
                style: theme.textTheme.labelMedium?.copyWith(
                  color: theme.colorScheme.onSurface.withValues(alpha: 0.6),
                  fontWeight: FontWeight.bold,
                  letterSpacing: 1.1,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),

          // Summary totals card
          Container(
            decoration: BoxDecoration(
              color: theme.cardTheme.color ?? theme.colorScheme.surface,
              borderRadius: BorderRadius.circular(24),
            ),
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${l10n.totalDosesThisWeek}: ${summary.totalDoses}',
                  style: theme.textTheme.bodyLarge
                      ?.copyWith(fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 8),
                _buildProgressBar(
                    context, l10n.takenLabel, summary.takenCount,
                    summary.totalDoses, tealColor),
                _buildProgressBar(
                    context, l10n.skippedLabel, summary.skippedCount,
                    summary.totalDoses, yellowColor),
                _buildProgressBar(
                    context, l10n.missedLabel, summary.missedCount,
                    summary.totalDoses, redColor),
              ],
            ),
          ),
          const SizedBox(height: 32),

          // Feedback box
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: tealColor.withValues(alpha: 0.05),
              borderRadius: BorderRadius.circular(24),
              border: Border.all(
                color: tealColor.withValues(alpha: 0.2),
                strokeAlign: BorderSide.strokeAlignInside,
              ),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(Icons.info_rounded, color: tealColor, size: 24),
                const SizedBox(width: 16),
                Expanded(
                  child: Text(
                    _adherenceFeedback(adherencePct, l10n),
                    style: theme.textTheme.bodyMedium?.copyWith(
                      fontStyle: FontStyle.italic,
                      color: theme.colorScheme.onSurface.withValues(alpha: 0.8),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 32),

          // ── Blood Sugar Readings ──────────────────────────────
          _BloodSugarSection(
            entries: bloodSugar,
            isLoading: isLoadingBs,
            theme: theme,
          ),
          const SizedBox(height: 28),

          // ── Blood Pressure Readings ───────────────────────────
          _BloodPressureReportSection(
            entries: bloodPressure,
            isLoading: isLoadingBp,
            theme: theme,
          ),
          const SizedBox(height: 48),
        ],
      ),
    );
  }

  Widget _buildProgressBar(BuildContext context, String label, int count,
      int total, Color color) {
    final theme = Theme.of(context);
    final pct = total > 0 ? count / total : 0.0;
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(label, style: theme.textTheme.bodySmall),
              Text('$count / $total',
                  style: theme.textTheme.bodySmall
                      ?.copyWith(fontWeight: FontWeight.bold)),
            ],
          ),
          const SizedBox(height: 4),
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(
              value: pct,
              color: color,
              backgroundColor: color.withValues(alpha: 0.15),
              minHeight: 8,
            ),
          ),
        ],
      ),
    );
  }

  String _adherenceFeedback(double pct, AppLocalizations l10n) {
    if (pct >= 80) return l10n.feedbackExcellent;
    if (pct >= 50) return l10n.feedbackMedium;
    return l10n.feedbackLow;
  }

  Color _statusColor(String status, ThemeData theme) {
    if (status == 'On Track') return theme.colorScheme.primary;
    if (status == 'Needs Attention') return AppColors.warning;
    return AppColors.error;
  }

  Widget _buildStatCard(
    BuildContext context, {
    required String title,
    required String value,
    required IconData icon,
    required Color iconColor,
    Color? backgroundColor,
    bool isPillIcon = false,
  }) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: backgroundColor ?? theme.cardTheme.color ?? theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(28),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: iconColor, size: 18),
              const SizedBox(width: 8),
              Text(
                title,
                style: theme.textTheme.labelMedium?.copyWith(
                  color: backgroundColor != null
                      ? iconColor
                      : theme.colorScheme.onSurface.withValues(alpha: 0.6),
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Text(
            value,
            style: theme.textTheme.headlineMedium?.copyWith(
              fontWeight: FontWeight.w800,
              color: backgroundColor != null
                  ? iconColor
                  : theme.colorScheme.onSurface,
            ),
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// BLOOD SUGAR SECTION
// ─────────────────────────────────────────────────────────────────────────────

class _BloodSugarSection extends StatelessWidget {
  final List<BloodSugarEntryModel> entries;
  final bool isLoading;
  final ThemeData theme;

  const _BloodSugarSection({
    required this.entries,
    required this.isLoading,
    required this.theme,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(Icons.water_drop_rounded,
                size: 18, color: Colors.redAccent.withValues(alpha: 0.8)),
            const SizedBox(width: 8),
            Text(
              AppLocalizations.of(context)!.bloodSugar,
              style: theme.textTheme.titleMedium
                  ?.copyWith(fontWeight: FontWeight.bold),
            ),
          ],
        ),
        const SizedBox(height: 12),
        if (isLoading)
          const Center(
              child: SizedBox(
                  height: 24,
                  width: 24,
                  child: CircularProgressIndicator(strokeWidth: 2)))
        else if (entries.isEmpty)
          Text(
            AppLocalizations.of(context)!.noBloodSugarReadings,
            style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurface.withValues(alpha: 0.5)),
          )
        else ...[
          _BsReadingTile(entry: entries.first, theme: theme, isFeatured: true),
          if (entries.length > 1) ...[
            const SizedBox(height: 8),
            Text(
              AppLocalizations.of(context)!.previousReadings,
              style: theme.textTheme.labelMedium?.copyWith(
                color: theme.colorScheme.onSurface.withValues(alpha: 0.55),
                fontWeight: FontWeight.w600,
                letterSpacing: 0.3,
              ),
            ),
            const SizedBox(height: 8),
            ...entries
                .skip(1)
                .map((e) => _BsReadingTile(entry: e, theme: theme)),
          ],
        ],
      ],
    );
  }
}

class _BsReadingTile extends StatelessWidget {
  final BloodSugarEntryModel entry;
  final ThemeData theme;
  final bool isFeatured;

  const _BsReadingTile({
    required this.entry,
    required this.theme,
    this.isFeatured = false,
  });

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
        color: isFeatured
            ? cls.color.withValues(alpha: 0.05)
            : theme.cardTheme.color ?? theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
            color: isFeatured
                ? cls.color.withValues(alpha: 0.25)
                : theme.colorScheme.onSurface.withValues(alpha: 0.07)),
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
                    style: theme.textTheme.titleMedium
                        ?.copyWith(fontWeight: FontWeight.bold),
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
                      label: bsStatusLabel(cls.status, l10n),
                      color: cls.color,
                      compact: !isFeatured),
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
          if (isFeatured) ...[
            const SizedBox(height: 8),
            HealthRecommendationText(text: bsStatusRec(cls.status, l10n), color: cls.color),
          ],
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// BLOOD PRESSURE SECTION (patient report)
// ─────────────────────────────────────────────────────────────────────────────

class _BloodPressureReportSection extends StatelessWidget {
  final List<BloodPressureEntryModel> entries;
  final bool isLoading;
  final ThemeData theme;

  const _BloodPressureReportSection({
    required this.entries,
    required this.isLoading,
    required this.theme,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(Icons.favorite_rounded,
                size: 18, color: Colors.purpleAccent.withValues(alpha: 0.8)),
            const SizedBox(width: 8),
            Text(
              AppLocalizations.of(context)!.bloodPressure,
              style: theme.textTheme.titleMedium
                  ?.copyWith(fontWeight: FontWeight.bold),
            ),
          ],
        ),
        const SizedBox(height: 12),
        if (isLoading)
          const Center(
              child: SizedBox(
                  height: 24,
                  width: 24,
                  child: CircularProgressIndicator(strokeWidth: 2)))
        else if (entries.isEmpty)
          Text(
            AppLocalizations.of(context)!.noBloodPressureReadings,
            style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurface.withValues(alpha: 0.5)),
          )
        else ...[
          _BpReadingTile(entry: entries.first, theme: theme, isFeatured: true),
          if (entries.length > 1) ...[
            const SizedBox(height: 8),
            Text(
              AppLocalizations.of(context)!.previousReadings,
              style: theme.textTheme.labelMedium?.copyWith(
                color: theme.colorScheme.onSurface.withValues(alpha: 0.55),
                fontWeight: FontWeight.w600,
                letterSpacing: 0.3,
              ),
            ),
            const SizedBox(height: 8),
            ...entries
                .skip(1)
                .map((e) => _BpReadingTile(entry: e, theme: theme)),
          ],
        ],
      ],
    );
  }
}

class _BpReadingTile extends StatelessWidget {
  final BloodPressureEntryModel entry;
  final ThemeData theme;
  final bool isFeatured;

  const _BpReadingTile({
    required this.entry,
    required this.theme,
    this.isFeatured = false,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final cls = classifyBloodPressure(entry.systolic, entry.diastolic);

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: isFeatured
            ? cls.color.withValues(alpha: 0.05)
            : theme.cardTheme.color ?? theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
            color: isFeatured
                ? cls.color.withValues(alpha: 0.25)
                : theme.colorScheme.onSurface.withValues(alpha: 0.07)),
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
                    style: theme.textTheme.titleMedium
                        ?.copyWith(fontWeight: FontWeight.bold),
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
                      label: bpStatusLabel(cls.status, l10n),
                      color: cls.color,
                      compact: !isFeatured),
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
          if (isFeatured) ...[
            const SizedBox(height: 8),
            HealthRecommendationText(text: bpStatusRec(cls.status, l10n), color: cls.color),
          ],
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// SHARED MEDICATION FILTER BAR
// ─────────────────────────────────────────────────────────────────────────────

class _MedFilterBar extends StatelessWidget {
  final List<MedicationPlanModel> plans;
  final String? selectedPlanId;
  final ValueChanged<String?> onChanged;
  final ThemeData theme;

  const _MedFilterBar({
    required this.plans,
    required this.selectedPlanId,
    required this.onChanged,
    required this.theme,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      decoration: BoxDecoration(
        color: theme.cardTheme.color ?? theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: theme.colorScheme.onSurface.withValues(alpha: 0.1),
        ),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String?>(
          value: selectedPlanId,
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
                child: Text(p.medicationName, overflow: TextOverflow.ellipsis),
              ),
            ),
          ],
          onChanged: onChanged,
        ),
      ),
    );
  }
}
