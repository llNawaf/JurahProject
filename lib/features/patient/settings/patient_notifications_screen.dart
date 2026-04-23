import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../blocs/appointment/appointment_cubit.dart';
import '../../../blocs/auth/auth_cubit.dart';
import '../../../blocs/dose/dose_cubit.dart';
import '../../../core/localization/l10n/generated/app_localizations.dart';
import '../../../services/notification_service.dart';

class PatientNotificationsScreen extends StatefulWidget {
  const PatientNotificationsScreen({super.key});

  @override
  State<PatientNotificationsScreen> createState() =>
      _PatientNotificationsScreenState();
}

class _PatientNotificationsScreenState
    extends State<PatientNotificationsScreen> {
  bool _push = true;
  bool _med  = true;
  bool _appt = true;

  @override
  void initState() {
    super.initState();
    _loadPrefs();
  }

  Future<void> _loadPrefs() async {
    final push = await NotificationService.isPushEnabled();
    final med  = await NotificationService.isMedEnabled();
    final appt = await NotificationService.isApptEnabled();
    if (mounted) {
      setState(() {
        _push = push;
        _med  = med;
        _appt = appt;
      });
    }
  }

  Future<void> _onPushChanged(bool val) async {
    setState(() => _push = val);
    await NotificationService.setPushEnabled(val);
    if (!val) {
      await NotificationService.cancelAll();
    } else {
      await _reloadAll();
    }
  }

  Future<void> _onMedChanged(bool val) async {
    setState(() => _med = val);
    await NotificationService.setMedEnabled(val);
    if (!val) {
      await NotificationService.cancelDoseReminders();
    } else {
      await _reloadDoses();
    }
  }

  Future<void> _onApptChanged(bool val) async {
    setState(() => _appt = val);
    await NotificationService.setApptEnabled(val);
    if (!val) {
      await NotificationService.cancelPatientApptReminders();
    } else {
      await _reloadAppts();
    }
  }

  Future<void> _reloadDoses() async {
    final uid = context.read<AuthCubit>().currentUser?.id ?? '';
    if (uid.isEmpty || !mounted) return;
    await context.read<DoseCubit>().loadDosesForToday(uid);
  }

  Future<void> _reloadAppts() async {
    final uid = context.read<AuthCubit>().currentUser?.id ?? '';
    if (uid.isEmpty || !mounted) return;
    await context.read<AppointmentCubit>().loadForPatient(uid);
  }

  Future<void> _reloadAll() async {
    await Future.wait([_reloadDoses(), _reloadAppts()]);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n  = AppLocalizations.of(context)!;

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.notifications),
        centerTitle: true,
      ),
      body: ListView(
        padding: const EdgeInsets.all(24.0),
        children: [
          Text(
            l10n.reminderTiming,
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.bold,
              color: theme.colorScheme.primary,
            ),
          ),
          const SizedBox(height: 16),
          _buildSwitch(
            context,
            title: l10n.pushNotifications,
            value: _push,
            onChanged: _onPushChanged,
            icon: Icons.notifications_active_rounded,
          ),
          _buildSwitch(
            context,
            title: l10n.medicationReminders,
            value: _med,
            onChanged: _push ? _onMedChanged : null,
            icon: Icons.medication_rounded,
          ),
          _buildSwitch(
            context,
            title: l10n.appointmentReminders,
            value: _appt,
            onChanged: _push ? _onApptChanged : null,
            icon: Icons.calendar_today_rounded,
          ),
        ],
      ),
    );
  }

  Widget _buildSwitch(
    BuildContext context, {
    required String title,
    required bool value,
    required ValueChanged<bool>? onChanged,
    required IconData icon,
  }) {
    final theme = Theme.of(context);
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: SwitchListTile(
        activeThumbColor: theme.colorScheme.primary,
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
        secondary: CircleAvatar(
          backgroundColor: theme.colorScheme.primary
              .withValues(alpha: onChanged != null ? 0.1 : 0.04),
          child: Icon(icon,
              color: theme.colorScheme.primary
                  .withValues(alpha: onChanged != null ? 1.0 : 0.3),
              size: 20),
        ),
        title: Text(
          title,
          style: theme.textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.w600,
            color: onChanged != null
                ? null
                : theme.colorScheme.onSurface.withValues(alpha: 0.4),
          ),
        ),
        value: value,
        onChanged: onChanged,
      ),
    );
  }
}
