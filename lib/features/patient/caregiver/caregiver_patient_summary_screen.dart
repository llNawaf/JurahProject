import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../../core/localization/l10n/generated/app_localizations.dart';
import '../../../models/blood_pressure_entry_model.dart';
import '../../../models/blood_sugar_entry_model.dart';
import '../../../models/caregiver_link_model.dart';
import '../../../models/dose_model.dart';
import '../../../core/utils/health_classification.dart';
import '../../../services/caregiver_service.dart';
import '../../../services/health_service.dart';

/// View-only page that a caregiver sees for the patient they are linked to.
/// No write actions are available on this screen — it is strictly read-only.
class CaregiverPatientSummaryScreen extends StatefulWidget {
  final CaregiverLinkModel link;

  const CaregiverPatientSummaryScreen({super.key, required this.link});

  @override
  State<CaregiverPatientSummaryScreen> createState() =>
      _CaregiverPatientSummaryScreenState();
}

class _CaregiverPatientSummaryScreenState
    extends State<CaregiverPatientSummaryScreen> {
  List<DoseModel> _doses = [];
  List<BloodSugarEntryModel> _bloodSugar = [];
  List<BloodPressureEntryModel> _bloodPressure = [];
  bool _loading = true;
  String? _error;
  String? _selectedPlanId;

  @override
  void initState() {
    super.initState();
    _loadDoses();
  }

  Future<void> _loadDoses() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final results = await Future.wait([
        CaregiverService().getTodaysDosesForPatient(widget.link.patientId),
        HealthService().getBloodSugarByInternalPatientId(widget.link.patientId),
        HealthService()
            .getBloodPressureByInternalPatientId(widget.link.patientId),
      ]);
      setState(() {
        _doses = results[0] as List<DoseModel>;
        _bloodSugar = results[1] as List<BloodSugarEntryModel>;
        _bloodPressure = results[2] as List<BloodPressureEntryModel>;
        _loading = false;
      });
    } catch (_) {
      setState(() {
        _loading = false;
        _error = 'Unable to load patient data.';
      });
    }
  }

  // ── Filter helpers ────────────────────────────────────────────────

  Map<String, String> get _planMap {
    final map = <String, String>{};
    for (final d in _doses) {
      map[d.medicationPlanId] = d.medicationName;
    }
    return map;
  }

  List<DoseModel> get _filteredDoses => _selectedPlanId == null
      ? _doses
      : _doses.where((d) => d.medicationPlanId == _selectedPlanId).toList();

  // ── Computed counts ──────────────────────────────────────────────

  int get _taken   => _filteredDoses.where((d) => d.isTaken).length;
  int get _skipped => _filteredDoses.where((d) => d.isSkipped).length;
  int get _missed  => _filteredDoses.where((d) => d.isMissed).length;
  int get _pending => _filteredDoses.where((d) => d.isPending).length;

  @override
  Widget build(BuildContext context) {
    final l10n  = AppLocalizations.of(context)!;
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.caregiverSummary),
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh_rounded),
            onPressed: _loadDoses,
          ),
        ],
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _error != null
              ? Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.error_outline,
                          color: theme.colorScheme.error, size: 48),
                      const SizedBox(height: 16),
                      Text(_error!),
                      const SizedBox(height: 16),
                      TextButton(
                        onPressed: _loadDoses,
                        child: Text(AppLocalizations.of(context)!.provRetry),
                      ),
                    ],
                  ),
                )
              : RefreshIndicator(
                  onRefresh: _loadDoses,
                  child: ListView(
                    padding: const EdgeInsets.all(24),
                    children: [
                      _buildPatientHeader(theme),
                      const SizedBox(height: 28),
                      _buildDaySummary(theme, l10n),
                      const SizedBox(height: 28),
                      _buildDoseList(theme, l10n),
                      const SizedBox(height: 28),
                      _buildBloodSugarSection(theme),
                      const SizedBox(height: 28),
                      _buildBloodPressureSection(theme),
                      const SizedBox(height: 24),
                    ],
                  ),
                ),
    );
  }

  Widget _buildPatientHeader(ThemeData theme) {
    return Row(
      children: [
        CircleAvatar(
          radius: 32,
          backgroundColor: theme.colorScheme.primary.withValues(alpha: 0.1),
          child: Icon(Icons.person,
              size: 32, color: theme.colorScheme.primary),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                AppLocalizations.of(context)!.patientLabel(widget.link.patientId.substring(0, 8)),
                style: theme.textTheme.titleLarge
                    ?.copyWith(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 4),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: Colors.green.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  AppLocalizations.of(context)!.linkedSince(widget.link.createdAt.toLocal().toString().substring(0, 10)),
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                    color: Colors.green[700],
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildDaySummary(ThemeData theme, AppLocalizations l10n) {
    final planMap = _planMap;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          l10n.todaysDoses,
          style: theme.textTheme.titleMedium
              ?.copyWith(fontWeight: FontWeight.bold),
        ),
        if (planMap.length > 1) ...[
          const SizedBox(height: 10),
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
                  ...planMap.entries.map(
                    (e) => DropdownMenuItem<String?>(
                      value: e.key,
                      child: Text(e.value, overflow: TextOverflow.ellipsis),
                    ),
                  ),
                ],
                onChanged: (v) => setState(() => _selectedPlanId = v),
              ),
            ),
          ),
        ],
        const SizedBox(height: 12),
        Row(
          children: [
            _StatCard(theme, l10n.taken,   '$_taken',   Icons.check_circle_rounded,   Colors.green),
            const SizedBox(width: 10),
            _StatCard(theme, l10n.skipped, '$_skipped', Icons.remove_circle_rounded,  Colors.orange),
            const SizedBox(width: 10),
            _StatCard(theme, l10n.missed,  '$_missed',  Icons.cancel_rounded,         Colors.red),
            const SizedBox(width: 10),
            _StatCard(theme, l10n.pending,  '$_pending', Icons.schedule_rounded,       Colors.grey),
          ],
        ),
      ],
    );
  }

  Widget _buildDoseList(ThemeData theme, AppLocalizations l10n) {
    final doses = _filteredDoses;
    if (doses.isEmpty) {
      return Center(
        child: Text(
          l10n.noDosesToday,
          style: TextStyle(
              color: theme.colorScheme.onSurface.withValues(alpha: 0.5)),
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          l10n.allDosesToday,
          style: theme.textTheme.titleMedium
              ?.copyWith(fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 12),
        ...doses.map((dose) => _DoseTile(dose: dose, theme: theme)),
      ],
    );
  }

  Widget _buildBloodSugarSection(ThemeData theme) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(Icons.water_drop_rounded,
                size: 18, color: Colors.redAccent.withValues(alpha: 0.8)),
            const SizedBox(width: 8),
            Text(
              AppLocalizations.of(context)!.bloodSugarReadings,
              style: theme.textTheme.titleMedium
                  ?.copyWith(fontWeight: FontWeight.bold),
            ),
          ],
        ),
        const SizedBox(height: 12),
        if (_bloodSugar.isEmpty)
          Text(
            AppLocalizations.of(context)!.noBloodSugarReadings,
            style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurface.withValues(alpha: 0.5)),
          )
        else
          ..._bloodSugar.map((e) => _BsReadingTile(entry: e, theme: theme)),
      ],
    );
  }

  Widget _buildBloodPressureSection(ThemeData theme) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(Icons.favorite_rounded,
                size: 18, color: Colors.purpleAccent.withValues(alpha: 0.8)),
            const SizedBox(width: 8),
            Text(
              AppLocalizations.of(context)!.bloodPressureReadings,
              style: theme.textTheme.titleMedium
                  ?.copyWith(fontWeight: FontWeight.bold),
            ),
          ],
        ),
        const SizedBox(height: 12),
        if (_bloodPressure.isEmpty)
          Text(
            AppLocalizations.of(context)!.noBloodPressureReadings,
            style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurface.withValues(alpha: 0.5)),
          )
        else
          ..._bloodPressure
              .map((e) => _BpReadingTile(entry: e, theme: theme)),
      ],
    );
  }
}

// ── Stat card ─────────────────────────────────────────────────────

class _StatCard extends StatelessWidget {
  final ThemeData theme;
  final String label;
  final String value;
  final IconData icon;
  final Color color;

  const _StatCard(this.theme, this.label, this.value, this.icon, this.color);

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 4),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.05),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: color.withValues(alpha: 0.2)),
        ),
        child: Column(
          children: [
            Icon(icon, color: color, size: 22),
            const SizedBox(height: 6),
            Text(value,
                style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold, color: color)),
            Text(label,
                style: theme.textTheme.labelSmall
                    ?.copyWith(color: color),
                textAlign: TextAlign.center),
          ],
        ),
      ),
    );
  }
}

// ── Single dose tile (read-only) ──────────────────────────────────

class _DoseTile extends StatelessWidget {
  final DoseModel dose;
  final ThemeData theme;

  const _DoseTile({required this.dose, required this.theme});

  Color get _statusColor {
    if (dose.isTaken)   return Colors.green;
    if (dose.isSkipped) return Colors.orange;
    if (dose.isMissed)  return Colors.red;
    return Colors.grey;
  }

  IconData get _statusIcon {
    if (dose.isTaken)   return Icons.check_circle_rounded;
    if (dose.isSkipped) return Icons.remove_circle_rounded;
    if (dose.isMissed)  return Icons.cancel_rounded;
    return Icons.schedule_rounded;
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
            color: theme.colorScheme.onSurface.withValues(alpha: 0.08)),
      ),
      child: Row(
        children: [
          Icon(_statusIcon, color: _statusColor, size: 24),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  dose.medicationName,
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
                if (dose.dosage.isNotEmpty)
                  Text(
                    dose.dosage,
                    style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onSurface
                            .withValues(alpha: 0.6)),
                  ),
              ],
            ),
          ),
          Text(
            '${dose.scheduledTime.hour.toString().padLeft(2, '0')}:${dose.scheduledTime.minute.toString().padLeft(2, '0')}',
            style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurface.withValues(alpha: 0.5)),
          ),
        ],
      ),
    );
  }
}

// ── Blood sugar reading tile ───────────────────────────────────────

class _BsReadingTile extends StatelessWidget {
  final BloodSugarEntryModel entry;
  final ThemeData theme;

  const _BsReadingTile({required this.entry, required this.theme});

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
        color: theme.colorScheme.surface,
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

// ── Blood pressure reading tile ────────────────────────────────────

class _BpReadingTile extends StatelessWidget {
  final BloodPressureEntryModel entry;
  final ThemeData theme;

  const _BpReadingTile({required this.entry, required this.theme});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final cls = classifyBloodPressure(entry.systolic, entry.diastolic);
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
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
