import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import '../../../blocs/auth/auth_cubit.dart';
import '../../../blocs/appointment/appointment_cubit.dart';
import '../../../core/localization/l10n/generated/app_localizations.dart';
import '../../../models/appointment_model.dart';

class ProviderAppointmentsScreen extends StatefulWidget {
  const ProviderAppointmentsScreen({super.key});

  @override
  State<ProviderAppointmentsScreen> createState() =>
      _ProviderAppointmentsScreenState();
}

class _ProviderAppointmentsScreenState
    extends State<ProviderAppointmentsScreen> {
  @override
  void initState() {
    super.initState();
    final user = context.read<AuthCubit>().currentUser;
    if (user != null) {
      context.read<AppointmentCubit>().loadForProvider(user.id);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context)!;

    return Scaffold(
      appBar: AppBar(title: Text(l10n.provNavAppointments)),
      body: BlocBuilder<AppointmentCubit, AppointmentState>(
        builder: (context, state) {
          if (state.isLoading) {
            return const Center(child: CircularProgressIndicator());
          }

          if (state.error != null) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.error_outline_rounded,
                      size: 48,
                      color: theme.colorScheme.error.withValues(alpha: 0.5)),
                  const SizedBox(height: 12),
                  Text(state.error!,
                      style: TextStyle(color: theme.colorScheme.error)),
                  const SizedBox(height: 16),
                  TextButton(
                    onPressed: () {
                      final user = context.read<AuthCubit>().currentUser;
                      if (user != null) {
                        context
                            .read<AppointmentCubit>()
                            .loadForProvider(user.id);
                      }
                    },
                    child: Text(l10n.provRetry),
                  ),
                ],
              ),
            );
          }

          if (state.appointments.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.calendar_month_rounded,
                      size: 72,
                      color:
                          theme.colorScheme.onSurface.withValues(alpha: 0.2)),
                  const SizedBox(height: 20),
                  Text(
                    l10n.provNoAppointments,
                    style: theme.textTheme.titleMedium?.copyWith(
                      color:
                          theme.colorScheme.onSurface.withValues(alpha: 0.6),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    l10n.provAppointmentsEmpty,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color:
                          theme.colorScheme.onSurface.withValues(alpha: 0.55),
                    ),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            );
          }

          final upcoming = state.upcoming;
          final past = state.past;
          final currentProviderId =
              context.read<AuthCubit>().currentUser?.id ?? '';

          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              if (upcoming.isNotEmpty) ...[
                _sectionHeader(context, l10n.provUpcoming),
                const SizedBox(height: 12),
                ...upcoming.map((appt) => _AppointmentCard(
                      appt: appt,
                      currentProviderId: currentProviderId,
                      isSaving: state.isSaving,
                    )),
                const SizedBox(height: 24),
              ],
              if (past.isNotEmpty) ...[
                _sectionHeader(context, l10n.provPast),
                const SizedBox(height: 12),
                ...past.map((appt) => _AppointmentCard(
                      appt: appt,
                      currentProviderId: currentProviderId,
                      isSaving: state.isSaving,
                      dimmed: true,
                    )),
              ],
            ],
          );
        },
      ),
    );
  }

  Widget _sectionHeader(BuildContext context, String title) {
    final theme = Theme.of(context);
    return Text(
      title,
      style: theme.textTheme.titleMedium
          ?.copyWith(fontWeight: FontWeight.bold),
    );
  }
}

class _AppointmentCard extends StatelessWidget {
  final AppointmentModel appt;
  final String currentProviderId;
  final bool isSaving;
  final bool dimmed;

  const _AppointmentCard({
    required this.appt,
    required this.currentProviderId,
    required this.isSaving,
    this.dimmed = false,
  });

  Future<void> _confirmDelete(
      BuildContext context, AppLocalizations l10n) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogCtx) => AlertDialog(
        title: Text(appt.appointmentType,
            style: const TextStyle(fontWeight: FontWeight.bold)),
        content: Text(l10n.provDeleteAppointmentBody),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogCtx).pop(false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.of(dialogCtx).pop(true),
            child: Text(l10n.provDeleteAppointment,
                style: TextStyle(
                    color: Theme.of(context).colorScheme.error)),
          ),
        ],
      ),
    );
    if (confirmed != true || !context.mounted) return;
    final providerId = context.read<AuthCubit>().currentUser?.id ?? '';
    context.read<AppointmentCubit>().deleteAppointment(
          appointmentId: appt.id,
          providerId: providerId,
        );
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(l10n.provAppointmentDeleted)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme   = Theme.of(context);
    final l10n    = AppLocalizations.of(context)!;
    final opacity = dimmed ? 0.55 : 1.0;
    final isOwner = appt.providerId == currentProviderId;

    return Opacity(
      opacity: opacity,
      child: Card(
        margin: const EdgeInsets.only(bottom: 12),
        shape:
            RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        child: ListTile(
          contentPadding:
              const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
          leading: CircleAvatar(
            backgroundColor: theme.colorScheme.primary
                .withValues(alpha: dimmed ? 0.07 : 0.12),
            child: Icon(Icons.calendar_today_rounded,
                color: theme.colorScheme.primary, size: 20),
          ),
          title: Text(
            appt.appointmentType,
            style: const TextStyle(fontWeight: FontWeight.bold),
          ),
          subtitle: Text(
            '${appt.providerName}\n'
            '${DateFormat('MMM dd, yyyy • hh:mm a').format(appt.dateTime)}',
          ),
          isThreeLine: true,
          trailing: isOwner
              ? Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    IconButton(
                      icon: Icon(Icons.edit_rounded,
                          size: 20, color: theme.colorScheme.primary),
                      tooltip: l10n.provEditAppointment,
                      onPressed: () => context.push(
                        '/provider/appointments/edit',
                        extra: appt,
                      ),
                    ),
                    IconButton(
                      icon: Icon(Icons.delete_outline_rounded,
                          size: 20, color: theme.colorScheme.error),
                      tooltip: l10n.provDeleteAppointment,
                      onPressed: isSaving
                          ? null
                          : () => _confirmDelete(context, l10n),
                    ),
                  ],
                )
              : null,
        ),
      ),
    );
  }
}
