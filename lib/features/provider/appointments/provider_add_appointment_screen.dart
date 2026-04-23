import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import '../../../blocs/auth/auth_cubit.dart';
import '../../../blocs/appointment/appointment_cubit.dart';
import '../../../blocs/provider/provider_patients_cubit.dart';
import '../../../core/localization/l10n/generated/app_localizations.dart';
import '../../../core/utils/app_error_mapper.dart';
import '../../../models/appointment_model.dart';
import '../../../widgets/jurah_button.dart';
import '../../../widgets/jurah_text_field.dart';

class ProviderAddAppointmentScreen extends StatefulWidget {
  final String patientId;
  final AppointmentModel? appointment;

  const ProviderAddAppointmentScreen({
    super.key,
    required this.patientId,
    this.appointment,
  });

  @override
  State<ProviderAddAppointmentScreen> createState() =>
      _ProviderAddAppointmentScreenState();
}

class _ProviderAddAppointmentScreenState
    extends State<ProviderAddAppointmentScreen> {
  late final TextEditingController _notesController;
  bool get _isEditMode => widget.appointment != null;

  late String _selectedAppointmentType;
  DateTime? _selectedDate;
  TimeOfDay? _selectedTime;
  bool _setReminder = false;
  TimeOfDay? _reminderTime;

  String? _dateError;
  String? _timeError;

  @override
  void initState() {
    super.initState();
    final appt = widget.appointment;
    _notesController = TextEditingController(text: appt?.notes ?? '');
    if (appt != null) {
      // appointmentType may have been stored as a localised label in older data;
      // fall back to the first type if the value is not in the raw list.
      _selectedAppointmentType = _rawTypes.contains(appt.appointmentType)
          ? appt.appointmentType
          : _rawTypes.first;
      _selectedDate = appt.dateTime;
      _selectedTime = TimeOfDay.fromDateTime(appt.dateTime);
    } else {
      _selectedAppointmentType = _rawTypes.first;
    }
  }

  // Raw English values stored in the database.
  static const _rawTypes = [
    'General Checkup',
    'Follow-up',
    'Consultation',
    'Lab Results',
    'Emergency',
  ];

  String _localizeType(String raw, AppLocalizations l10n) {
    switch (raw) {
      case 'Follow-up':
        return l10n.apptTypeFollowUp;
      case 'Consultation':
        return l10n.apptTypeConsultation;
      case 'Lab Results':
        return l10n.apptTypeLabResults;
      case 'Emergency':
        return l10n.apptTypeEmergency;
      default:
        return l10n.apptTypeGeneral;
    }
  }

  @override
  void dispose() {
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _selectDate(BuildContext context) async {
    final theme = Theme.of(context);
    final pickedDate = await showDatePicker(
      context: context,
      initialDate: _selectedDate ?? DateTime.now(),
      firstDate: _isEditMode
          ? DateTime.now().subtract(const Duration(days: 365 * 5))
          : DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 365)),
      builder: (context, child) => Theme(
        data: theme.copyWith(
          datePickerTheme: DatePickerThemeData(
            shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(24)),
          ),
        ),
        child: child!,
      ),
    );
    if (pickedDate != null) {
      setState(() {
        _selectedDate = pickedDate;
        _dateError = null;
      });
    }
  }

  Future<void> _selectTime(BuildContext context,
      {required bool isReminder}) async {
    final theme = Theme.of(context);
    final initialTime = isReminder
        ? (_reminderTime ?? TimeOfDay.now())
        : (_selectedTime ?? TimeOfDay.now());

    final pickedTime = await showTimePicker(
      context: context,
      initialTime: initialTime,
      builder: (context, child) => Theme(
        data: theme.copyWith(
          timePickerTheme: TimePickerThemeData(
            shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(24)),
          ),
        ),
        child: child!,
      ),
    );
    if (pickedTime != null) {
      setState(() {
        if (isReminder) {
          _reminderTime = pickedTime;
        } else {
          _selectedTime = pickedTime;
          _timeError = null;
        }
      });
    }
  }

  bool _validate(AppLocalizations l10n) {
    final dateErr =
        _selectedDate == null ? l10n.validDateRequired : null;
    final timeErr =
        _selectedTime == null ? l10n.validTimeRequired : null;
    setState(() {
      _dateError = dateErr;
      _timeError = timeErr;
    });
    return dateErr == null && timeErr == null;
  }

  Widget _buildDateTimeCard({
    required BuildContext context,
    required String label,
    required String value,
    required IconData icon,
    required VoidCallback onTap,
    String? errorText,
    bool isActive = true,
  }) {
    final theme = Theme.of(context);
    final hasError = errorText != null;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        InkWell(
          onTap: isActive ? onTap : null,
          borderRadius: BorderRadius.circular(16),
          child: Container(
            padding:
                const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
            decoration: BoxDecoration(
              color: isActive
                  ? theme.cardTheme.color
                  : theme.colorScheme.onSurface.withValues(alpha: 0.05),
              border: Border.all(
                color: hasError
                    ? theme.colorScheme.error
                    : isActive
                        ? theme.colorScheme.onSurface.withValues(alpha: 0.1)
                        : Colors.transparent,
                width: hasError ? 1.5 : 1,
              ),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Row(
              children: [
                Icon(icon,
                    color: hasError
                        ? theme.colorScheme.error
                        : isActive
                            ? theme.colorScheme.primary
                            : theme.colorScheme.onSurface
                                .withValues(alpha: 0.3)),
                const SizedBox(width: 12),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      label,
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: hasError
                            ? theme.colorScheme.error
                            : theme.colorScheme.onSurface
                                .withValues(alpha: 0.6),
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      value,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        fontWeight: value != AppLocalizations.of(context)!.apptSelectPlaceholder
                            ? FontWeight.bold
                            : FontWeight.normal,
                        color: isActive
                            ? theme.colorScheme.onSurface
                            : theme.colorScheme.onSurface
                                .withValues(alpha: 0.3),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
        if (hasError)
          Padding(
            padding: const EdgeInsets.only(top: 6, left: 4),
            child: Text(
              errorText,
              style: theme.textTheme.bodySmall
                  ?.copyWith(color: theme.colorScheme.error),
            ),
          ),
      ],
    );
  }

  // Required-label helper
  Widget _requiredLabel(String text, ThemeData theme) => RichText(
        text: TextSpan(
          text: text,
          style: theme.textTheme.bodyMedium
              ?.copyWith(fontWeight: FontWeight.w600),
          children: [
            TextSpan(
              text: ' *',
              style: TextStyle(
                  color: theme.colorScheme.error,
                  fontWeight: FontWeight.bold),
            ),
          ],
        ),
      );

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context)!;

    final patient = context
        .watch<ProviderPatientsCubit>()
        .state
        .patients
        .where((p) => p.id == widget.patientId)
        .firstOrNull;
    final patientLabel = patient?.fullName.isNotEmpty == true
        ? patient!.fullName
        : 'Patient #${patient?.patientIdentifier ?? widget.patientId.substring(0, 8)}';

    return Scaffold(
      appBar: AppBar(
        title: Text(_isEditMode
            ? l10n.editAppointmentTitle
            : l10n.addAppointmentTitle),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Patient Context Banner
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: theme.colorScheme.primary.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Row(
                children: [
                  CircleAvatar(
                    backgroundColor:
                        theme.colorScheme.primary.withValues(alpha: 0.2),
                    child:
                        Icon(Icons.person, color: theme.colorScheme.primary),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(l10n.schedulingFor,
                            style: theme.textTheme.labelSmall),
                        Text(patientLabel,
                            style: theme.textTheme.titleMedium
                                ?.copyWith(fontWeight: FontWeight.bold)),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 32),

            // Appointment Type
            _requiredLabel(l10n.apptTypeSectionTitle, theme),
            const SizedBox(height: 8),
            DropdownButtonFormField<String>(
              value: _selectedAppointmentType,
              decoration: InputDecoration(
                filled: true,
                fillColor: theme.cardTheme.color,
                contentPadding: const EdgeInsets.symmetric(
                    horizontal: 16, vertical: 16),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(16),
                  borderSide: BorderSide(
                      color: theme.colorScheme.onSurface
                          .withValues(alpha: 0.1)),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(16),
                  borderSide: BorderSide(
                      color: theme.colorScheme.onSurface
                          .withValues(alpha: 0.1)),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(16),
                  borderSide: BorderSide(
                      color: theme.colorScheme.primary, width: 2),
                ),
              ),
              items: _rawTypes
                  .map((raw) => DropdownMenuItem(
                        value: raw,
                        child: Text(_localizeType(raw, l10n)),
                      ))
                  .toList(),
              onChanged: (val) {
                if (val != null) {
                  setState(() => _selectedAppointmentType = val);
                }
              },
            ),
            const SizedBox(height: 24),

            // Date and Time
            Row(
              children: [
                Expanded(
                  child: _buildDateTimeCard(
                    context: context,
                    label: l10n.apptDate,
                    value: _selectedDate != null
                        ? DateFormat('MMM dd, yyyy').format(_selectedDate!)
                        : l10n.apptSelectPlaceholder,
                    icon: Icons.calendar_today_rounded,
                    onTap: () => _selectDate(context),
                    errorText: _dateError,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _buildDateTimeCard(
                    context: context,
                    label: l10n.apptTime,
                    value: _selectedTime?.format(context) ??
                        l10n.apptSelectPlaceholder,
                    icon: Icons.access_time_rounded,
                    onTap: () =>
                        _selectTime(context, isReminder: false),
                    errorText: _timeError,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 32),

            // Reminder Section
            Container(
              padding:
                  const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              decoration: BoxDecoration(
                color: theme.cardTheme.color,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                    color: theme.colorScheme.onSurface
                        .withValues(alpha: 0.1)),
              ),
              child: SwitchListTile(
                title: Text(l10n.setReminder,
                    style:
                        const TextStyle(fontWeight: FontWeight.w600)),
                subtitle: Text(l10n.setReminderSubtitle),
                value: _setReminder,
                activeThumbColor: theme.colorScheme.primary,
                contentPadding: EdgeInsets.zero,
                onChanged: (val) => setState(() => _setReminder = val),
              ),
            ),

            AnimatedSize(
              duration: const Duration(milliseconds: 300),
              child: _setReminder
                  ? Padding(
                      padding: const EdgeInsets.only(top: 16.0),
                      child: _buildDateTimeCard(
                        context: context,
                        label: l10n.reminderTime,
                        value: _reminderTime?.format(context) ??
                            l10n.selectTimePlaceholder,
                        icon: Icons.notifications_active_rounded,
                        onTap: () =>
                            _selectTime(context, isReminder: true),
                      ),
                    )
                  : const SizedBox.shrink(),
            ),
            const SizedBox(height: 24),

            // Notes
            JurahTextField(
              label: l10n.medNotesOpt,
              hint: l10n.apptNotesHint,
              controller: _notesController,
              maxLines: 3,
            ),
            const SizedBox(height: 48),

            BlocConsumer<AppointmentCubit, AppointmentState>(
              listener: (context, state) {
                if (state.saved) {
                  context.read<AppointmentCubit>().resetSaved();
                  Navigator.of(context).pop();
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(_isEditMode
                          ? l10n.apptUpdatedSuccess
                          : l10n.apptSavedSuccess),
                    ),
                  );
                }
                if (state.error != null) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(
                          AppErrorMapper.map(state.error!, l10n)),
                      backgroundColor: theme.colorScheme.error,
                    ),
                  );
                }
              },
              builder: (context, state) => JurahButton(
                text: _isEditMode
                    ? l10n.updateAppointment
                    : l10n.saveAppointment,
                isLoading: state.isSaving,
                onPressed: state.isSaving
                    ? null
                    : () {
                        if (!_validate(l10n)) return;
                        final providerId = context
                                .read<AuthCubit>()
                                .currentUser
                                ?.id ??
                            '';
                        final dt = DateTime(
                          _selectedDate!.year,
                          _selectedDate!.month,
                          _selectedDate!.day,
                          _selectedTime!.hour,
                          _selectedTime!.minute,
                        );
                        final notes =
                            _notesController.text.trim().isEmpty
                                ? null
                                : _notesController.text.trim();

                        if (_isEditMode) {
                          context
                              .read<AppointmentCubit>()
                              .updateAppointment(
                                appointmentId:
                                    widget.appointment!.id,
                                appointmentType:
                                    _selectedAppointmentType,
                                dateTime: dt,
                                notes: notes,
                                providerId: providerId,
                              );
                        } else {
                          context
                              .read<AppointmentCubit>()
                              .scheduleAppointment(
                                patientId: widget.patientId,
                                providerId: providerId,
                                appointmentType:
                                    _selectedAppointmentType,
                                dateTime: dt,
                                notes: notes,
                              );
                        }
                      },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
