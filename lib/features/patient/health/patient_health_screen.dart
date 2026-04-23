import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../widgets/jurah_button.dart';
import '../../../widgets/jurah_text_field.dart';
import '../../../blocs/auth/auth_cubit.dart';
import '../../../blocs/health/health_cubit.dart';
import '../../../core/localization/l10n/generated/app_localizations.dart';
import '../../../core/utils/app_error_mapper.dart';
import '../../../core/utils/health_classification.dart';
import 'package:intl/intl.dart';

// Blood sugar measurement method options (clinical terms, English only)
const _kBsMethods = ['Fingerstick', 'CGM', 'Lab Test'];

// Blood sugar reading context options
const _kBsContexts = [
  'Fasting',
  'Before Breakfast',
  'After Breakfast',
  'Before Lunch',
  'After Lunch',
  'Before Dinner',
  'After Dinner',
  'Bedtime',
  'Random',
];

// ─────────────────────────────────────────────────────────────────────────────
// SCREEN
// ─────────────────────────────────────────────────────────────────────────────

class PatientHealthScreen extends StatelessWidget {
  const PatientHealthScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context)!;
    final patientId = context.read<AuthCubit>().currentUser?.id ?? '';

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.myHealth),
        centerTitle: true,
      ),
      body: ListView(
        padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 16.0),
        children: [
          Text(
            l10n.recordVitals,
            style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 16),
          _BloodSugarSection(l10n: l10n, patientId: patientId),
          _BloodPressureSection(l10n: l10n, patientId: patientId),
          _WeightSection(l10n: l10n, patientId: patientId),
          const SizedBox(height: 48),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// BASE METRIC CARD  (unchanged from Stage 1)
// ─────────────────────────────────────────────────────────────────────────────

class _BaseMetricCard extends StatefulWidget {
  final String title;
  final IconData icon;
  final Color color;
  final Widget inputArea;
  final List<Widget> historyItems;
  final bool isSaving;
  final VoidCallback onSave;
  final AppLocalizations l10n;
  final ValueChanged<DateTime?> onNextMeasurementChanged;
  final ValueChanged<String> onNotesChanged;
  final Widget? latestStatusBadge;

  const _BaseMetricCard({
    super.key,
    required this.title,
    required this.icon,
    required this.color,
    required this.inputArea,
    required this.historyItems,
    required this.isSaving,
    required this.onSave,
    required this.l10n,
    required this.onNextMeasurementChanged,
    required this.onNotesChanged,
    this.latestStatusBadge,
  });

  @override
  State<_BaseMetricCard> createState() => _BaseMetricCardState();
}

class _BaseMetricCardState extends State<_BaseMetricCard> {
  DateTime? _nextMeasurement;
  final TextEditingController _notesController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _notesController.addListener(
      () => widget.onNotesChanged(_notesController.text.trim()),
    );
  }

  @override
  void dispose() {
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _pickNextDate() async {
    final date = await showDatePicker(
      context: context,
      initialDate: DateTime.now().add(const Duration(days: 1)),
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );
    if (date != null) {
      if (!mounted) return;
      final time = await showTimePicker(
        context: context,
        initialTime: TimeOfDay.now(),
      );
      if (time != null) {
        final dt = DateTime(date.year, date.month, date.day, time.hour, time.minute);
        setState(() => _nextMeasurement = dt);
        widget.onNextMeasurementChanged(dt);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = widget.l10n;

    final latestValue = widget.historyItems.isNotEmpty
        ? (widget.historyItems.first as _HistoryItem).value
        : '--';
    final latestUnit = widget.historyItems.isNotEmpty
        ? (widget.historyItems.first as _HistoryItem).unit
        : '';

    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      clipBehavior: Clip.antiAlias,
      elevation: 0,
      color: theme.cardTheme.color ?? Colors.white,
      child: Theme(
        data: theme.copyWith(dividerColor: Colors.transparent),
        child: ExpansionTile(
          tilePadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
          childrenPadding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
          iconColor: theme.colorScheme.onSurface.withValues(alpha: 0.5),
          collapsedIconColor: theme.colorScheme.onSurface.withValues(alpha: 0.5),
          title: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: widget.color.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Icon(widget.icon, color: widget.color, size: 24),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      widget.title,
                      style: theme.textTheme.headlineSmall
                          ?.copyWith(fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      '${l10n.latest}: $latestValue $latestUnit',
                      style: theme.textTheme.titleMedium?.copyWith(
                        color: theme.colorScheme.onSurface.withValues(alpha: 0.6),
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    if (widget.latestStatusBadge != null) ...[
                      const SizedBox(height: 6),
                      widget.latestStatusBadge!,
                    ],
                  ],
                ),
              ),
            ],
          ),
          children: [
            const SizedBox(height: 8),
            widget.inputArea,
            const SizedBox(height: 16),
            // Next measurement picker
            InkWell(
              onTap: _pickNextDate,
              borderRadius: BorderRadius.circular(16),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                decoration: BoxDecoration(
                  border: Border.all(
                    color: theme.colorScheme.onSurface.withValues(alpha: 0.1),
                  ),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Row(
                  children: [
                    Icon(Icons.calendar_month_rounded,
                        size: 20, color: theme.colorScheme.primary),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        _nextMeasurement != null
                            ? DateFormat('MMM dd, yyyy • HH:mm')
                                .format(_nextMeasurement!)
                            : l10n.scheduleNextOpt,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: _nextMeasurement != null
                              ? theme.colorScheme.onSurface
                              : theme.colorScheme.onSurface.withValues(alpha: 0.5),
                        ),
                      ),
                    ),
                    if (_nextMeasurement != null)
                      IconButton(
                        icon: const Icon(Icons.close_rounded, size: 16),
                        padding: EdgeInsets.zero,
                        constraints: const BoxConstraints(),
                        onPressed: () {
                          setState(() => _nextMeasurement = null);
                          widget.onNextMeasurementChanged(null);
                        },
                      ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 12),
            JurahTextField(
              label: l10n.notes,
              hint: l10n.addNoteOpt,
              controller: _notesController,
              maxLines: 2,
            ),
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              child: JurahButton(
                text: '${l10n.savePrefix} ${widget.title}',
                isLoading: widget.isSaving,
                onPressed: widget.isSaving ? null : widget.onSave,
              ),
            ),
            const SizedBox(height: 24),
            Divider(
              height: 1,
              color: theme.colorScheme.onSurface.withValues(alpha: 0.05),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Icon(Icons.history_rounded,
                    size: 18,
                    color: theme.colorScheme.onSurface.withValues(alpha: 0.5)),
                const SizedBox(width: 8),
                Text(
                  l10n.pastReadings,
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: theme.colorScheme.onSurface.withValues(alpha: 0.7),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            if (widget.historyItems.isEmpty)
              Padding(
                padding: const EdgeInsets.only(bottom: 8.0),
                child: Text(
                  l10n.noHistory,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: theme.colorScheme.onSurface.withValues(alpha: 0.5),
                  ),
                ),
              )
            else
              ...widget.historyItems,
          ],
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// HISTORY ITEM
// ─────────────────────────────────────────────────────────────────────────────

class _HistoryItem extends StatelessWidget {
  final String value;
  final String unit;
  final String date;
  final String? subtitle; // e.g. "Fingerstick • Fasting"
  final String? note;

  const _HistoryItem({
    required this.value,
    required this.unit,
    required this.date,
    this.subtitle,
    this.note,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: theme.colorScheme.onSurface.withValues(alpha: 0.03),
        borderRadius: BorderRadius.circular(16),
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
                  Text(value,
                      style: theme.textTheme.titleMedium
                          ?.copyWith(fontWeight: FontWeight.bold)),
                  const SizedBox(width: 4),
                  Text(unit,
                      style: theme.textTheme.labelMedium?.copyWith(
                        color: theme.colorScheme.onSurface.withValues(alpha: 0.6),
                      )),
                ],
              ),
              Text(date,
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: theme.colorScheme.onSurface.withValues(alpha: 0.5),
                  )),
            ],
          ),
          if (subtitle != null && subtitle!.isNotEmpty) ...[
            const SizedBox(height: 6),
            Text(
              subtitle!,
              style: theme.textTheme.labelMedium?.copyWith(
                color: theme.colorScheme.primary.withValues(alpha: 0.8),
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
          if (note != null && note!.isNotEmpty) ...[
            const SizedBox(height: 6),
            Text(
              note!,
              style: theme.textTheme.bodyMedium?.copyWith(
                fontStyle: FontStyle.italic,
                color: theme.colorScheme.onSurface.withValues(alpha: 0.7),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// SHARED HELPER — inline labeled dropdown
// ─────────────────────────────────────────────────────────────────────────────

Widget _buildLabeledDropdown({
  required BuildContext context,
  required String label,
  required String value,
  required List<String> options,
  required ValueChanged<String?> onChanged,
  List<String>? displayLabels,
}) {
  final theme = Theme.of(context);
  final effectiveValue = options.contains(value) ? value : options.first;
  return Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(label,
          style: theme.textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w600)),
      const SizedBox(height: 8),
      Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
        decoration: BoxDecoration(
          color: theme.cardTheme.color,
          border: Border.all(
            color: theme.colorScheme.onSurface.withValues(alpha: 0.1),
          ),
          borderRadius: BorderRadius.circular(16),
        ),
        child: DropdownButtonHideUnderline(
          child: DropdownButton<String>(
            value: effectiveValue,
            isExpanded: true,
            items: options.asMap().entries
                .map((entry) => DropdownMenuItem(
                      value: entry.value,
                      child: Text(displayLabels != null &&
                              entry.key < displayLabels.length
                          ? displayLabels[entry.key]
                          : entry.value),
                    ))
                .toList(),
            onChanged: onChanged,
          ),
        ),
      ),
    ],
  );
}

// ─────────────────────────────────────────────────────────────────────────────
// BLOOD SUGAR SECTION
// ─────────────────────────────────────────────────────────────────────────────

class _BloodSugarSection extends StatefulWidget {
  final AppLocalizations l10n;
  final String patientId;

  const _BloodSugarSection({required this.l10n, required this.patientId});

  @override
  State<_BloodSugarSection> createState() => _BloodSugarSectionState();
}

class _BloodSugarSectionState extends State<_BloodSugarSection> {
  final _valCtrl = TextEditingController();
  String _unit = 'mg/dL';
  String _method = _kBsMethods.first;
  String _context = _kBsContexts.first;
  DateTime? _nextMeasurement;
  String _notes = '';
  int _saveCount = 0;

  @override
  void initState() {
    super.initState();
    context.read<HealthCubit>().loadBloodSugar(widget.patientId);
  }

  @override
  void dispose() {
    _valCtrl.dispose();
    super.dispose();
  }

  void _save() {
    final val = double.tryParse(_valCtrl.text.trim());
    if (val == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(widget.l10n.enterValidNumber)),
      );
      return;
    }
    context.read<HealthCubit>().saveBloodSugar(
          patientId: widget.patientId,
          value: val,
          unit: _unit,
          method: _method,
          contextTag: _context,
          nextMeasurement: _nextMeasurement,
          notes: _notes.isEmpty ? null : _notes,
        );
    _valCtrl.clear();
    setState(() {
      _nextMeasurement = null;
      _notes = '';
    });
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<HealthCubit, HealthState>(
      listenWhen: (prev, curr) =>
          prev.isSavingBloodSugar && !curr.isSavingBloodSugar,
      listener: (context, state) {
        if (state.error != null) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(AppErrorMapper.mapNullable(state.error, AppLocalizations.of(context)!))),
          );
        } else {
          setState(() => _saveCount++);
        }
      },
      builder: (context, state) {
        final l10n = widget.l10n;
        final historyItems = state.bloodSugarHistory.map((e) {
          final parts = [
            if (e.method != null && e.method!.isNotEmpty)
              localizeBsMethod(e.method!, l10n),
            if (e.contextTag != null && e.contextTag!.isNotEmpty)
              localizeBsContext(e.contextTag!, l10n),
          ];
          return _HistoryItem(
            value: e.value.toStringAsFixed(1),
            unit: e.unit,
            date: DateFormat('MMM dd, HH:mm').format(e.timestamp),
            subtitle: parts.isEmpty ? null : parts.join(' • '),
            note: e.notes,
          );
        }).toList();

        Widget? latestBsBadge;
        if (state.bloodSugarHistory.isNotEmpty) {
          final cls = classifyBloodSugar(
            state.bloodSugarHistory.first.value,
            state.bloodSugarHistory.first.unit,
            contextTag: state.bloodSugarHistory.first.contextTag,
          );
          latestBsBadge = HealthStatusBadge(label: bsStatusLabel(cls.status, l10n), color: cls.color);
        }

        return _BaseMetricCard(
          key: ValueKey(_saveCount),
          l10n: l10n,
          title: l10n.bloodSugar,
          icon: Icons.water_drop_rounded,
          color: Colors.redAccent,
          isSaving: state.isSavingBloodSugar,
          onNextMeasurementChanged: (dt) => setState(() => _nextMeasurement = dt),
          onNotesChanged: (v) => _notes = v,
          latestStatusBadge: latestBsBadge,
          inputArea: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Value + unit row
              Row(
                children: [
                  Expanded(
                    flex: 2,
                    child: JurahTextField(
                      label: l10n.measurementValue,
                      hint: l10n.valueValue,
                      controller: _valCtrl,
                      keyboardType: TextInputType.number,
                      onChanged: (_) => setState(() {}),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    flex: 1,
                    child: _buildLabeledDropdown(
                      context: context,
                      label: l10n.unit,
                      value: _unit,
                      options: const ['mg/dL', 'mmol/L'],
                      displayLabels: [l10n.mgdl, l10n.mmoll],
                      onChanged: (v) => setState(() => _unit = v!),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              // Method + context row
              Row(
                children: [
                  Expanded(
                    child: _buildLabeledDropdown(
                      context: context,
                      label: l10n.bsMethod,
                      value: _method,
                      options: _kBsMethods,
                      displayLabels: [l10n.bsMethodFingerstick, l10n.bsMethodCGM, l10n.bsMethodLabTest],
                      onChanged: (v) => setState(() => _method = v!),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _buildLabeledDropdown(
                      context: context,
                      label: l10n.bsContext,
                      value: _context,
                      options: _kBsContexts,
                      displayLabels: [
                        l10n.bsContextFasting,
                        l10n.bsContextBeforeBreakfast,
                        l10n.bsContextAfterBreakfast,
                        l10n.bsContextBeforeLunch,
                        l10n.bsContextAfterLunch,
                        l10n.bsContextBeforeDinner,
                        l10n.bsContextAfterDinner,
                        l10n.bsContextBedtime,
                        l10n.bsContextRandom,
                      ],
                      onChanged: (v) => setState(() => _context = v!),
                    ),
                  ),
                ],
              ),
            ],
          ),
          historyItems: historyItems,
          onSave: _save,
        );
      },
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// BLOOD PRESSURE SECTION
// ─────────────────────────────────────────────────────────────────────────────

class _BloodPressureSection extends StatefulWidget {
  final AppLocalizations l10n;
  final String patientId;

  const _BloodPressureSection({required this.l10n, required this.patientId});

  @override
  State<_BloodPressureSection> createState() => _BloodPressureSectionState();
}

class _BloodPressureSectionState extends State<_BloodPressureSection> {
  final _systolicCtrl = TextEditingController();
  final _diastolicCtrl = TextEditingController();
  DateTime? _nextMeasurement;
  String _notes = '';
  int _saveCount = 0;

  @override
  void initState() {
    super.initState();
    context.read<HealthCubit>().loadBloodPressure(widget.patientId);
  }

  @override
  void dispose() {
    _systolicCtrl.dispose();
    _diastolicCtrl.dispose();
    super.dispose();
  }

  void _save() {
    final sys = int.tryParse(_systolicCtrl.text.trim());
    final dia = int.tryParse(_diastolicCtrl.text.trim());
    if (sys == null || dia == null || sys <= 0 || dia <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(widget.l10n.enterValidBpValues)),
      );
      return;
    }
    context.read<HealthCubit>().saveBloodPressure(
          patientId: widget.patientId,
          systolic: sys,
          diastolic: dia,
          nextMeasurement: _nextMeasurement,
          notes: _notes.isEmpty ? null : _notes,
        );
    _systolicCtrl.clear();
    _diastolicCtrl.clear();
    setState(() {
      _nextMeasurement = null;
      _notes = '';
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = widget.l10n;

    return BlocConsumer<HealthCubit, HealthState>(
      listenWhen: (prev, curr) =>
          prev.isSavingBloodPressure && !curr.isSavingBloodPressure,
      listener: (context, state) {
        if (state.error != null) {
          ScaffoldMessenger.of(context)
              .showSnackBar(SnackBar(content: Text(AppErrorMapper.mapNullable(state.error, AppLocalizations.of(context)!))));
        } else {
          setState(() => _saveCount++);
        }
      },
      builder: (context, state) {
        final historyItems = state.bloodPressureHistory.map((e) {
          return _HistoryItem(
            value: '${e.systolic}/${e.diastolic}',
            unit: e.unit,
            date: DateFormat('MMM dd, HH:mm').format(e.timestamp),
            note: e.notes,
          );
        }).toList();

        Widget? latestBpBadge;
        if (state.bloodPressureHistory.isNotEmpty) {
          final cls = classifyBloodPressure(
            state.bloodPressureHistory.first.systolic,
            state.bloodPressureHistory.first.diastolic,
          );
          latestBpBadge = HealthStatusBadge(label: bpStatusLabel(cls.status, l10n), color: cls.color);
        }

        return _BaseMetricCard(
          key: ValueKey('bp_$_saveCount'),
          l10n: l10n,
          title: l10n.bloodPressure,
          icon: Icons.favorite_rounded,
          color: Colors.purpleAccent,
          isSaving: state.isSavingBloodPressure,
          onNextMeasurementChanged: (dt) =>
              setState(() => _nextMeasurement = dt),
          onNotesChanged: (v) => _notes = v,
          latestStatusBadge: latestBpBadge,
          inputArea: Row(
            children: [
              Expanded(
                child: JurahTextField(
                  label: l10n.systolic,
                  hint: l10n.systolicHint,
                  controller: _systolicCtrl,
                  keyboardType: TextInputType.number,
                  onChanged: (_) => setState(() {}),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: JurahTextField(
                  label: l10n.diastolic,
                  hint: l10n.diastolicHint,
                  controller: _diastolicCtrl,
                  keyboardType: TextInputType.number,
                  onChanged: (_) => setState(() {}),
                ),
              ),
            ],
          ),
          historyItems: historyItems,
          onSave: _save,
        );
      },
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// WEIGHT GOAL CARD
// ─────────────────────────────────────────────────────────────────────────────

class _WeightGoalCard extends StatefulWidget {
  final AppLocalizations l10n;
  final String patientId;

  const _WeightGoalCard({required this.l10n, required this.patientId});

  @override
  State<_WeightGoalCard> createState() => _WeightGoalCardState();
}

class _WeightGoalCardState extends State<_WeightGoalCard> {
  final _goalCtrl = TextEditingController();
  String _unit = 'kg';
  bool _isEditing = false;

  @override
  void initState() {
    super.initState();
    context.read<HealthCubit>().loadWeightGoal(widget.patientId);
  }

  @override
  void dispose() {
    _goalCtrl.dispose();
    super.dispose();
  }

  void _saveGoal() {
    final val = double.tryParse(_goalCtrl.text.trim());
    if (val == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(widget.l10n.enterValidNumber)),
      );
      return;
    }
    context.read<HealthCubit>().saveWeightGoal(
          patientId: widget.patientId,
          goalValue: val,
          unit: _unit,
        );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = widget.l10n;

    return BlocConsumer<HealthCubit, HealthState>(
      listenWhen: (prev, curr) =>
          prev.isSavingWeightGoal && !curr.isSavingWeightGoal,
      listener: (context, state) {
        if (state.error != null) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(AppErrorMapper.mapNullable(state.error, AppLocalizations.of(context)!))),
          );
        } else {
          setState(() {
            _isEditing = false;
            _goalCtrl.clear();
          });
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(l10n.weightGoalSaved)),
          );
        }
      },
      builder: (context, state) {
        final goal = state.weightGoal;
        final latest = state.weightHistory.isEmpty
            ? null
            : state.weightHistory.first;

        return Card(
          margin: const EdgeInsets.only(bottom: 16),
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
          elevation: 0,
          color: theme.cardTheme.color ?? Colors.white,
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Header row
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Colors.blueAccent.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: const Icon(Icons.flag_rounded,
                          color: Colors.blueAccent, size: 24),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Text(
                        l10n.weightGoalTitle,
                        style: theme.textTheme.headlineSmall
                            ?.copyWith(fontWeight: FontWeight.bold),
                      ),
                    ),
                    if (!_isEditing && !state.isSavingWeightGoal)
                      IconButton(
                        icon: Icon(
                          goal != null
                              ? Icons.edit_rounded
                              : Icons.add_rounded,
                          size: 20,
                          color: theme.colorScheme.primary,
                        ),
                        tooltip: goal != null ? l10n.editGoalTooltip : l10n.setGoalTooltip,
                        onPressed: () {
                          setState(() {
                            _isEditing = true;
                            if (goal != null) {
                              _goalCtrl.text = goal.toStringAsFixed(1);
                              _unit = state.weightGoalUnit;
                            } else {
                              _unit = state.weightHistory.isEmpty
                                  ? 'kg'
                                  : state.weightHistory.first.unit;
                            }
                          });
                        },
                      ),
                  ],
                ),

                // Loading state
                if (state.isLoadingWeightGoal) ...[
                  const SizedBox(height: 12),
                  const Center(
                    child: SizedBox(
                      height: 20,
                      width: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    ),
                  ),
                ]

                // No goal set
                else if (!_isEditing && goal == null) ...[
                  const SizedBox(height: 10),
                  Text(
                    l10n.weightGoalNotSet,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: theme.colorScheme.onSurface.withValues(alpha: 0.5),
                    ),
                  ),
                ]

                // Goal display with progress
                else if (!_isEditing && goal != null) ...[
                  const SizedBox(height: 16),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      _GoalStat(
                        label: l10n.currentWeight,
                        value: latest != null
                            ? '${latest.value.toStringAsFixed(1)} ${latest.unit}'
                            : '--',
                        theme: theme,
                      ),
                      _GoalStat(
                        label: l10n.targetWeight,
                        value:
                            '${goal.toStringAsFixed(1)} ${state.weightGoalUnit}',
                        theme: theme,
                        highlight: true,
                      ),
                      _GoalStat(
                        label: l10n.weightRemaining,
                        value: latest != null
                            ? '${(latest.value - goal).abs().toStringAsFixed(1)} ${state.weightGoalUnit}'
                            : '--',
                        theme: theme,
                      ),
                    ],
                  ),
                  if (latest != null) ...[
                    const SizedBox(height: 14),
                    _buildProgressBar(state, latest.value, goal, theme),
                  ],
                ],

                // Edit form
                if (_isEditing) ...[
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(
                        flex: 2,
                        child: JurahTextField(
                          label: l10n.targetWeight,
                          hint: l10n.optional,
                          controller: _goalCtrl,
                          keyboardType: TextInputType.number,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        flex: 1,
                        child: _buildLabeledDropdown(
                          context: context,
                          label: l10n.unit,
                          value: _unit,
                          options: const ['kg', 'lb'],
                          displayLabels: [l10n.kg, l10n.unitLb],
                          onChanged: (v) => setState(() => _unit = v!),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: JurahButton(
                          text: l10n.saveGoal,
                          isLoading: state.isSavingWeightGoal,
                          onPressed:
                              state.isSavingWeightGoal ? null : _saveGoal,
                        ),
                      ),
                      const SizedBox(width: 12),
                      TextButton(
                        onPressed: () => setState(() {
                          _isEditing = false;
                          _goalCtrl.clear();
                        }),
                        child: Text(l10n.cancelLabel),
                      ),
                    ],
                  ),
                ],
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildProgressBar(
      HealthState state, double current, double goal, ThemeData theme) {
    double progress = 0.0;
    if (state.weightHistory.length > 1) {
      final oldest = state.weightHistory.last.value;
      if (oldest != goal) {
        if (goal < oldest) {
          progress = ((oldest - current) / (oldest - goal)).clamp(0.0, 1.0);
        } else {
          progress = ((current - oldest) / (goal - oldest)).clamp(0.0, 1.0);
        }
      }
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        LinearProgressIndicator(
          value: progress,
          backgroundColor:
              theme.colorScheme.onSurface.withValues(alpha: 0.1),
          color: progress >= 1.0 ? Colors.green : theme.colorScheme.primary,
          borderRadius: BorderRadius.circular(4),
          minHeight: 8,
        ),
        if (progress >= 1.0) ...[
          const SizedBox(height: 8),
          Text(
            AppLocalizations.of(context)!.goalReached,
            style: theme.textTheme.bodySmall?.copyWith(
              color: Colors.green,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ],
    );
  }
}

class _GoalStat extends StatelessWidget {
  final String label;
  final String value;
  final ThemeData theme;
  final bool highlight;

  const _GoalStat({
    required this.label,
    required this.value,
    required this.theme,
    this.highlight = false,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Text(
          label,
          style: theme.textTheme.labelSmall?.copyWith(
            color: theme.colorScheme.onSurface.withValues(alpha: 0.6),
          ),
        ),
        const SizedBox(height: 4),
        Text(
          value,
          style: theme.textTheme.titleSmall?.copyWith(
            fontWeight: FontWeight.bold,
            color: highlight ? theme.colorScheme.primary : null,
          ),
        ),
      ],
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// WEIGHT SECTION
// ─────────────────────────────────────────────────────────────────────────────

class _WeightSection extends StatefulWidget {
  final AppLocalizations l10n;
  final String patientId;

  const _WeightSection({required this.l10n, required this.patientId});

  @override
  State<_WeightSection> createState() => _WeightSectionState();
}

class _WeightSectionState extends State<_WeightSection> {
  final _currentCtrl = TextEditingController();
  String _unit = 'kg';
  DateTime? _nextMeasurement;
  String _notes = '';
  int _saveCount = 0;

  @override
  void initState() {
    super.initState();
    context.read<HealthCubit>().loadWeight(widget.patientId);
  }

  @override
  void dispose() {
    _currentCtrl.dispose();
    super.dispose();
  }

  void _save() {
    final val = double.tryParse(_currentCtrl.text.trim());
    if (val == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(widget.l10n.enterValidNumber)),
      );
      return;
    }
    context.read<HealthCubit>().saveWeight(
          patientId: widget.patientId,
          value: val,
          unit: _unit,
          nextMeasurement: _nextMeasurement,
          notes: _notes.isEmpty ? null : _notes,
        );
    _currentCtrl.clear();
    setState(() {
      _nextMeasurement = null;
      _notes = '';
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = widget.l10n;

    return BlocConsumer<HealthCubit, HealthState>(
      listenWhen: (prev, curr) => prev.isSavingWeight && !curr.isSavingWeight,
      listener: (context, state) {
        if (state.error != null) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(AppErrorMapper.mapNullable(state.error, AppLocalizations.of(context)!))),
          );
        } else {
          setState(() => _saveCount++);
        }
      },
      builder: (context, state) {
        final historyItems = state.weightHistory
            .map((e) => _HistoryItem(
                  value: e.value.toStringAsFixed(1),
                  unit: e.unit,
                  date: DateFormat('MMM dd, HH:mm').format(e.timestamp),
                  note: e.notes,
                ))
            .toList();

        return _BaseMetricCard(
          key: ValueKey(_saveCount),
          l10n: l10n,
          title: l10n.weight,
          icon: Icons.monitor_weight_rounded,
          color: Colors.blueAccent,
          isSaving: state.isSavingWeight,
          onNextMeasurementChanged: (dt) => setState(() => _nextMeasurement = dt),
          onNotesChanged: (v) => _notes = v,
          inputArea: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Value + unit row
              Row(
                children: [
                  Expanded(
                    flex: 2,
                    child: JurahTextField(
                      label: l10n.currentWeight,
                      hint: l10n.weightHint,
                      controller: _currentCtrl,
                      keyboardType: TextInputType.number,
                      onChanged: (_) => setState(() {}),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    flex: 1,
                    child: _buildLabeledDropdown(
                      context: context,
                      label: l10n.unit,
                      value: _unit,
                      options: const ['kg', 'lb'],
                      displayLabels: [l10n.kg, l10n.unitLb],
                      onChanged: (v) => setState(() => _unit = v!),
                    ),
                  ),
                ],
              ),
            ],
          ),
          historyItems: historyItems,
          onSave: _save,
        );
      },
    );
  }
}
