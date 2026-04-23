import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import '../../../blocs/auth/auth_cubit.dart';
import '../../../blocs/appointment/appointment_cubit.dart';
import '../../../core/localization/l10n/generated/app_localizations.dart';
import '../../../models/appointment_model.dart';

class PatientAppointmentsScreen extends StatefulWidget {
  const PatientAppointmentsScreen({super.key});

  @override
  State<PatientAppointmentsScreen> createState() =>
      _PatientAppointmentsScreenState();
}

class _PatientAppointmentsScreenState
    extends State<PatientAppointmentsScreen> {
  @override
  void initState() {
    super.initState();
    final patientId = context.read<AuthCubit>().currentUser?.id ?? '';
    if (patientId.isNotEmpty) {
      context.read<AppointmentCubit>().loadForPatient(patientId);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    final l10n = AppLocalizations.of(context)!;

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.provNavAppointments),
      ),
      body: BlocBuilder<AppointmentCubit, AppointmentState>(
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

          if (state.appointments.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.event_available_rounded,
                      size: 64,
                      color: theme.colorScheme.primary.withValues(alpha: 0.3)),
                  const SizedBox(height: 16),
                  Text(l10n.noAppointmentsScheduled,
                      style: theme.textTheme.bodyLarge?.copyWith(
                          color: theme.colorScheme.onSurface
                              .withValues(alpha: 0.6))),
                ],
              ),
            );
          }

          final upcoming = state.upcoming;
          final past = state.past;

          return ListView(
            padding: const EdgeInsets.all(24.0),
            children: [
              if (upcoming.isNotEmpty) ...[
                _sectionHeader(context, l10n.provUpcoming),
                const SizedBox(height: 12),
                ...upcoming.map((a) =>
                    _buildAppointmentCard(context, a, isUpcoming: true)),
                const SizedBox(height: 24),
              ],
              if (past.isNotEmpty) ...[
                _sectionHeader(context, l10n.provPast),
                const SizedBox(height: 12),
                ...past.map((a) =>
                    _buildAppointmentCard(context, a, isUpcoming: false)),
              ],
            ],
          );
        },
      ),
    );
  }

  String _apptTypeLabel(String type, AppLocalizations l10n) {
    switch (type) {
      case 'General Checkup':  return l10n.apptTypeGeneral;
      case 'Follow-up':        return l10n.apptTypeFollowUp;
      case 'Consultation':     return l10n.apptTypeConsultation;
      case 'Lab Results':      return l10n.apptTypeLabResults;
      case 'Emergency':        return l10n.apptTypeEmergency;
      default:                 return type;
    }
  }

  Widget _sectionHeader(BuildContext context, String title) {
    final theme = Theme.of(context);
    return Text(title,
        style: theme.textTheme.titleMedium
            ?.copyWith(fontWeight: FontWeight.bold));
  }

  Future<void> _confirmDelete(
      BuildContext context, AppointmentModel appt) async {
    final l10n = AppLocalizations.of(context)!;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l10n.provDeleteAppointment),
        content: Text(l10n.provDeleteAppointmentBody),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: Text(l10n.cancelLabel),
          ),
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            child: Text(l10n.provDeleteAppointment,
                style: const TextStyle(color: Colors.redAccent)),
          ),
        ],
      ),
    );
    if (confirmed == true && context.mounted) {
      context
          .read<AppointmentCubit>()
          .deleteAppointmentForPatient(appointmentId: appt.id);
    }
  }

  Widget _buildAppointmentCard(
    BuildContext context,
    AppointmentModel appt, {
    required bool isUpcoming,
  }) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context)!;
    final color = isUpcoming
        ? theme.colorScheme.primary
        : theme.colorScheme.onSurface.withValues(alpha: 0.4);
    final dateStr = DateFormat('MMM dd, yyyy').format(appt.dateTime);
    final timeStr = DateFormat('hh:mm a').format(appt.dateTime);

    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Card(
        margin: EdgeInsets.zero,
        shape:
            RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        child: ListTile(
          contentPadding: const EdgeInsets.all(16),
          leading: Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(Icons.medical_services_rounded, color: color),
          ),
          title: Text(
            appt.providerName,
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.bold,
              color: isUpcoming
                  ? null
                  : theme.colorScheme.onSurface.withValues(alpha: 0.6),
            ),
          ),
          subtitle: Padding(
            padding: const EdgeInsets.only(top: 8.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(Icons.calendar_today_rounded,
                        size: 14,
                        color: theme.colorScheme.onSurface
                            .withValues(alpha: 0.5)),
                    const SizedBox(width: 4),
                    Text(dateStr,
                        style: theme.textTheme.bodyMedium?.copyWith(
                            color: theme.colorScheme.onSurface
                                .withValues(alpha: 0.6))),
                    const SizedBox(width: 12),
                    Icon(Icons.access_time_rounded,
                        size: 14,
                        color: theme.colorScheme.onSurface
                            .withValues(alpha: 0.5)),
                    const SizedBox(width: 4),
                    Text(timeStr,
                        style: theme.textTheme.bodyMedium?.copyWith(
                            color: theme.colorScheme.onSurface
                                .withValues(alpha: 0.6))),
                  ],
                ),
                if (appt.appointmentType.isNotEmpty) ...[
                  const SizedBox(height: 4),
                  Text(_apptTypeLabel(appt.appointmentType, l10n),
                      style: theme.textTheme.labelSmall?.copyWith(
                          color: theme.colorScheme.primary)),
                ],
              ],
            ),
          ),
          trailing: isUpcoming
              ? null
              : IconButton(
                  icon: const Icon(Icons.delete_outline_rounded),
                  color: theme.colorScheme.onSurface.withValues(alpha: 0.4),
                  onPressed: () => _confirmDelete(context, appt),
                ),
        ),
      ),
    );
  }
}
