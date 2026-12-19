import 'package:flutter/foundation.dart' show kDebugMode;
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../../../widgets/jurah_button.dart';
import '../../../widgets/jurah_text_field.dart';
import '../../../blocs/auth/auth_cubit.dart';
import '../../../blocs/dose/dose_cubit.dart';
import '../../../blocs/theme/theme_cubit.dart';
import '../../../core/localization/l10n/generated/app_localizations.dart';
import '../../../models/dose_model.dart';
import '../../../services/notification_service.dart';

class PatientHomeScreen extends StatefulWidget {
  const PatientHomeScreen({super.key});

  @override
  State<PatientHomeScreen> createState() => _PatientHomeScreenState();
}

class _PatientHomeScreenState extends State<PatientHomeScreen> {
  final _correctingDoseIds = <String>{};

  bool _isWithinCorrectionWindow(DoseModel dose) {
    final now = DateTime.now();
    final dt = dose.scheduledTime;
    return dt.year == now.year && dt.month == now.month && dt.day == now.day;
  }

  @override
  void initState() {
    super.initState();
    final patientId = context.read<AuthCubit>().currentUser?.id ?? '';
    if (patientId.isNotEmpty) {
      context.read<DoseCubit>().loadDosesForToday(patientId);
    }
  }

  void _showSkippedReasonSheet(String doseId) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => _SkippedReasonSheet(
        onSubmit: (reason) {
          context.read<DoseCubit>().markSkipped(doseId, reason);
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final user = context.watch<AuthCubit>().currentUser;
    final l10n = AppLocalizations.of(context)!;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Jurah'),
        actions: [
          IconButton(
            icon: Icon(
              theme.brightness == Brightness.light
                  ? Icons.dark_mode_rounded
                  : Icons.light_mode_rounded,
            ),
            onPressed: () {
              final isDark = theme.brightness == Brightness.dark;
              context.read<ThemeCubit>().toggleTheme(!isDark);
            },
          ),
          IconButton(
            icon: const Icon(Icons.notifications_none_rounded),
            onPressed: () => context.push('/patient/settings/notifications'),
          ),
        ],
      ),
      body: BlocBuilder<DoseCubit, DoseState>(
        builder: (context, doseState) {
          return Column(
            children: [
              // Developer aid for checking notification delivery; not for release builds.
              if (kDebugMode) Padding(
                padding: const EdgeInsets.fromLTRB(24, 12, 24, 0),
                child: SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () async {
                      await NotificationService.testNotificationIn10Seconds();
                    },
                    child: Text(l10n.testNotification),
                  ),
                ),
              ),
              Expanded(
                child: CustomScrollView(
                  slivers: [
                    SliverToBoxAdapter(
                      child: Padding(
                        padding: const EdgeInsets.all(24.0),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              l10n.goodMorning,
                              style: theme.textTheme.bodyLarge?.copyWith(
                                color: theme.colorScheme.onSurface
                                    .withValues(alpha: 0.6),
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              user?.fullName ?? '',
                              style: theme.textTheme.displayMedium,
                            ),
                            const SizedBox(height: 20),
                            InkWell(
                              onTap: () => context.push('/patient/home/medications'),
                              borderRadius: BorderRadius.circular(14),
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 16,
                                  vertical: 14,
                                ),
                                decoration: BoxDecoration(
                                  color: theme.colorScheme.primary
                                      .withValues(alpha: 0.06),
                                  border: Border.all(
                                    color: theme.colorScheme.primary
                                        .withValues(alpha: 0.18),
                                  ),
                                  borderRadius: BorderRadius.circular(14),
                                ),
                                child: Row(
                                  children: [
                                    Icon(
                                      Icons.medication_rounded,
                                      color: theme.colorScheme.primary,
                                      size: 20,
                                    ),
                                    const SizedBox(width: 10),
                                    Expanded(
                                      child: Text(
                                        l10n.myMedications,
                                        style:
                                            theme.textTheme.bodyMedium?.copyWith(
                                          fontWeight: FontWeight.w600,
                                          color: theme.colorScheme.primary,
                                        ),
                                      ),
                                    ),
                                    Icon(
                                      Icons.chevron_right_rounded,
                                      color: theme.colorScheme.primary
                                          .withValues(alpha: 0.6),
                                      size: 20,
                                    ),
                                  ],
                                ),
                              ),
                            ),
                            const SizedBox(height: 28),
                            Text(
                              l10n.todaysSchedule,
                              style: theme.textTheme.titleLarge?.copyWith(
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 16),
                          ],
                        ),
                      ),
                    ),
                    if (doseState.isLoading)
                      const SliverFillRemaining(
                        child: Center(child: CircularProgressIndicator()),
                      )
                    else if (doseState.doses.isEmpty)
                      SliverFillRemaining(
                        child: Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                Icons.check_circle_outline_rounded,
                                size: 64,
                                color: theme.colorScheme.primary
                                    .withValues(alpha: 0.4),
                              ),
                              const SizedBox(height: 16),
                              Text(
                                l10n.noMedToday,
                                style: theme.textTheme.bodyLarge?.copyWith(
                                  color: theme.colorScheme.onSurface
                                      .withValues(alpha: 0.5),
                                ),
                              ),
                            ],
                          ),
                        ),
                      )
                    else
                      SliverPadding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 24.0,
                          vertical: 8.0,
                        ),
                        sliver: SliverList(
                          delegate: SliverChildBuilderDelegate(
                            (context, index) {
                              final dose = doseState.doses[index];
                              return Padding(
                                padding: const EdgeInsets.only(bottom: 24.0),
                                child: _buildDoseCard(dose, l10n, theme),
                              );
                            },
                            childCount: doseState.doses.length,
                          ),
                        ),
                      ),
                    if (doseState.error != null)
                      SliverToBoxAdapter(
                        child: Padding(
                          padding: const EdgeInsets.all(24),
                          child: Text(
                            doseState.error!,
                            style: TextStyle(color: theme.colorScheme.error),
                            textAlign: TextAlign.center,
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildDoseCard(
    DoseModel dose,
    AppLocalizations l10n,
    ThemeData theme,
  ) {
    final isHandled = dose.isHandled;

    Color statusColor = theme.colorScheme.primary;
    if (dose.isSkipped) statusColor = Colors.orange;
    if (dose.isMissed) statusColor = theme.colorScheme.error;
    if (dose.isTaken) statusColor = theme.colorScheme.primary;

    final timeLabel = DateFormat('h:mm a').format(dose.scheduledTime);
    final conditionLabel = _conditionLabel(dose.condition, l10n);

    return Card(
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(20.0),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: (isHandled ? statusColor : theme.colorScheme.primary)
                        .withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Icon(
                    Icons.medication_liquid_rounded,
                    color: isHandled ? statusColor : theme.colorScheme.primary,
                    size: 28,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                            child: Text(
                              dose.medicationName,
                              style: theme.textTheme.titleMedium?.copyWith(
                                fontWeight: FontWeight.bold,
                                decoration: isHandled
                                    ? TextDecoration.lineThrough
                                    : null,
                                color: isHandled
                                    ? theme.colorScheme.onSurface
                                        .withValues(alpha: 0.5)
                                    : null,
                              ),
                            ),
                          ),
                          Text(
                            timeLabel,
                            style: theme.textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.bold,
                              color: isHandled
                                  ? theme.colorScheme.onSurface
                                      .withValues(alpha: 0.5)
                                  : theme.colorScheme.primary,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '${dose.dosage} • $conditionLabel',
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: theme.colorScheme.onSurface
                              .withValues(alpha: 0.6),
                        ),
                      ),
                      if (dose.injectionSite != null &&
                          dose.injectionSite!.isNotEmpty) ...[
                        const SizedBox(height: 3),
                        Row(
                          children: [
                            Icon(
                              Icons.place_outlined,
                              size: 13,
                              color: theme.colorScheme.primary
                                  .withValues(alpha: 0.7),
                            ),
                            const SizedBox(width: 4),
                            Text(
                              '${l10n.medInjSiteLabel}: ${_localizeInjectionSite(dose.injectionSite!, l10n)}',
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: theme.colorScheme.primary
                                    .withValues(alpha: 0.8),
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ],
                  ),
                ),
              ],
            ),
          ),
          Divider(
            height: 1,
            color: theme.colorScheme.onSurface.withValues(alpha: 0.05),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
            decoration: BoxDecoration(
              color: theme.colorScheme.onSurface.withValues(alpha: 0.02),
              borderRadius:
                  const BorderRadius.vertical(bottom: Radius.circular(20)),
            ),
            child: isHandled && !_correctingDoseIds.contains(dose.id)
                ? Row(
                    children: [
                      Icon(
                        dose.isTaken
                            ? Icons.check_circle_rounded
                            : dose.isSkipped
                                ? Icons.skip_next_rounded
                                : Icons.cancel_rounded,
                        color: statusColor,
                        size: 20,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          dose.isTaken
                              ? l10n.markedAsTaken
                              : dose.isSkipped
                                  ? l10n.markedAsSkipped
                                  : l10n.markedAsMissed,
                          style: theme.textTheme.labelLarge?.copyWith(
                            color: statusColor,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      if (_isWithinCorrectionWindow(dose))
                        TextButton(
                          style: TextButton.styleFrom(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 4,
                            ),
                            minimumSize: Size.zero,
                            tapTargetSize:
                                MaterialTapTargetSize.shrinkWrap,
                          ),
                          onPressed: () =>
                              setState(() => _correctingDoseIds.add(dose.id)),
                          child: Text(l10n.changeStatus),
                        ),
                    ],
                  )
                : Row(
                    children: [
                      Expanded(
                        child: _ActionPill(
                          label: l10n.taken,
                          icon: Icons.check_rounded,
                          color: theme.colorScheme.primary,
                          onTap: () {
                            setState(() => _correctingDoseIds.remove(dose.id));
                            context.read<DoseCubit>().markTaken(dose.id);
                          },
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: _ActionPill(
                          label: l10n.skipped,
                          icon: Icons.skip_next_rounded,
                          color: Colors.orange,
                          onTap: () {
                            setState(() => _correctingDoseIds.remove(dose.id));
                            _showSkippedReasonSheet(dose.id);
                          },
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: _ActionPill(
                          label: l10n.missed,
                          icon: Icons.close_rounded,
                          color: theme.colorScheme.error,
                          onTap: () {
                            setState(() => _correctingDoseIds.remove(dose.id));
                            context.read<DoseCubit>().markMissed(dose.id);
                          },
                        ),
                      ),
                    ],
                  ),
          ),
        ],
      ),
    );
  }

  String _localizeInjectionSite(String site, AppLocalizations l10n) {
    switch (site) {
      case 'right_arm':  return l10n.medInjRightArm;
      case 'left_arm':   return l10n.medInjLeftArm;
      case 'right_leg':  return l10n.medInjRightLeg;
      case 'left_leg':   return l10n.medInjLeftLeg;
      case 'abdomen':    return l10n.medInjAbdomen;
      default:           return site;
    }
  }

  String _conditionLabel(String condition, AppLocalizations l10n) {
    switch (condition) {
      case 'before_meal':
        return l10n.provConditionBeforeMeal;
      case 'after_meal':
        return l10n.provConditionAfterMeal;
      case 'before_sleep':
        return l10n.provConditionBeforeSleep;
      case 'morning':
        return l10n.provConditionMorning;
      case 'evening':
        return l10n.provConditionEvening;
      default:
        return l10n.provConditionNone;
    }
  }
}

class _ActionPill extends StatelessWidget {
  final String label;
  final IconData icon;
  final Color color;
  final VoidCallback onTap;

  const _ActionPill({
    required this.label,
    required this.icon,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 10),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 16, color: color),
            const SizedBox(width: 4),
            Text(
              label,
              style: TextStyle(
                color: color,
                fontWeight: FontWeight.bold,
                fontSize: 13,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SkippedReasonSheet extends StatefulWidget {
  final ValueChanged<String> onSubmit;

  const _SkippedReasonSheet({required this.onSubmit});

  @override
  State<_SkippedReasonSheet> createState() => _SkippedReasonSheetState();
}

class _SkippedReasonSheetState extends State<_SkippedReasonSheet> {
  String? _selectedReason;
  final _otherController = TextEditingController();

  List<String> _getLocalizedReasons(AppLocalizations l10n) {
    return [
      l10n.reasonFeltUnwell,
      l10n.reasonNoMed,
      l10n.reasonDoctorAdvised,
      l10n.reasonNotNeeded,
      l10n.reasonOther,
    ];
  }

  @override
  void dispose() {
    _otherController.dispose();
    super.dispose();
  }

  void _submit(AppLocalizations l10n) {
    if (_selectedReason == null) return;
    String finalReason = _selectedReason!;
    if (_selectedReason == l10n.reasonOther) {
      final text = _otherController.text.trim();
      if (text.isEmpty) return;
      finalReason = text;
    }
    widget.onSubmit(finalReason);
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context)!;
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;
    final reasons = _getLocalizedReasons(l10n);

    return Container(
      decoration: BoxDecoration(
        color: theme.scaffoldBackgroundColor,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
      ),
      padding: EdgeInsets.fromLTRB(24, 24, 24, 24 + bottomInset),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Center(
            child: Container(
              width: 40,
              height: 4,
              margin: const EdgeInsets.only(bottom: 24),
              decoration: BoxDecoration(
                color: theme.colorScheme.onSurface.withValues(alpha: 0.2),
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
          Text(
            l10n.whySkippingDose,
            style: theme.textTheme.titleLarge?.copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            l10n.monitorTreatmentHelp,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onSurface.withValues(alpha: 0.6),
            ),
          ),
          const SizedBox(height: 24),
          ...reasons.map((reason) {
            final isSelected = _selectedReason == reason;
            return Padding(
              padding: const EdgeInsets.only(bottom: 12.0),
              child: InkWell(
                onTap: () => setState(() => _selectedReason = reason),
                borderRadius: BorderRadius.circular(16),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 16,
                  ),
                  decoration: BoxDecoration(
                    color: isSelected
                        ? theme.colorScheme.primary.withValues(alpha: 0.1)
                        : theme.cardTheme.color,
                    border: Border.all(
                      color: isSelected
                          ? theme.colorScheme.primary
                          : theme.colorScheme.onSurface
                              .withValues(alpha: 0.1),
                    ),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        isSelected
                            ? Icons.radio_button_checked_rounded
                            : Icons.radio_button_off_rounded,
                        color: isSelected
                            ? theme.colorScheme.primary
                            : theme.colorScheme.onSurface
                                .withValues(alpha: 0.3),
                      ),
                      const SizedBox(width: 12),
                      Text(
                        reason,
                        style: theme.textTheme.bodyLarge?.copyWith(
                          fontWeight: isSelected
                              ? FontWeight.bold
                              : FontWeight.normal,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          }),
          AnimatedSize(
            duration: const Duration(milliseconds: 300),
            child: _selectedReason == l10n.reasonOther
                ? Padding(
                    padding: const EdgeInsets.only(bottom: 12.0, top: 8.0),
                    child: JurahTextField(
                      label: l10n.pleaseSpecify,
                      hint: l10n.enterReasonHere,
                      controller: _otherController,
                      maxLines: 2,
                      onChanged: (_) => setState(() {}),
                    ),
                  )
                : const SizedBox.shrink(),
          ),
          const SizedBox(height: 24),
          JurahButton(
            text: l10n.confirmSkip,
            onPressed: (_selectedReason != null &&
                    (_selectedReason != l10n.reasonOther ||
                        _otherController.text.trim().isNotEmpty))
                ? () => _submit(l10n)
                : null,
          ),
        ],
      ),
    );
  }
}