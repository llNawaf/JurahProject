import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../../../blocs/auth/auth_cubit.dart';
import '../../../blocs/provider/provider_patients_cubit.dart';
import '../../../core/localization/l10n/generated/app_localizations.dart';
import '../../../models/patient_model.dart';
import 'provider_add_patient_modal.dart';

class ProviderPatientsScreen extends StatefulWidget {
  const ProviderPatientsScreen({super.key});

  @override
  State<ProviderPatientsScreen> createState() => _ProviderPatientsScreenState();
}

class _ProviderPatientsScreenState extends State<ProviderPatientsScreen> {
  @override
  void initState() {
    super.initState();
    final user = context.read<AuthCubit>().currentUser;
    if (user != null) {
      context.read<ProviderPatientsCubit>().loadPatients(user.id);
    }
  }

  Future<void> _confirmUnlink(
    BuildContext context,
    PatientModel patient,
    String providerId,
  ) async {
    final l10n = AppLocalizations.of(context)!;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogCtx) => AlertDialog(
        title: Text(
          patient.fullName,
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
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

    await context.read<ProviderPatientsCubit>().unlinkPatient(
          providerId: providerId,
          patientUserId: patient.id,
        );

    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(l10n.provPatientUnlinked)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context)!;
    final providerId =
        context.read<AuthCubit>().currentUser?.id ?? '';

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.provMyPatients),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => ProviderAddPatientModal.show(context),
        icon: const Icon(Icons.person_add_rounded),
        label: Text(l10n.provAddPatient),
      ),
      body: BlocBuilder<ProviderPatientsCubit, ProviderPatientsState>(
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
                  const SizedBox(height: 16),
                  Text(state.error!,
                      style: TextStyle(color: theme.colorScheme.error)),
                  const SizedBox(height: 16),
                  TextButton(
                    onPressed: () {
                      final user = context.read<AuthCubit>().currentUser;
                      if (user != null) {
                        context
                            .read<ProviderPatientsCubit>()
                            .loadPatients(user.id);
                      }
                    },
                    child: Text(l10n.provRetry),
                  ),
                ],
              ),
            );
          }

          if (state.patients.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.people_outline_rounded,
                      size: 64,
                      color: theme.colorScheme.primary.withValues(alpha: 0.3)),
                  const SizedBox(height: 16),
                  Text(l10n.provNoPatients,
                      style: theme.textTheme.bodyLarge?.copyWith(
                          color: theme.colorScheme.onSurface
                              .withValues(alpha: 0.5))),
                ],
              ),
            );
          }

          return ListView.separated(
            padding: const EdgeInsets.all(16.0),
            itemCount: state.patients.length,
            separatorBuilder: (context, index) => const SizedBox(height: 12),
            itemBuilder: (context, index) {
              final patient = state.patients[index];
              return Card(
                margin: EdgeInsets.zero,
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16)),
                child: ListTile(
                  contentPadding:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  leading: CircleAvatar(
                    radius: 24,
                    backgroundColor:
                        theme.colorScheme.primary.withValues(alpha: 0.1),
                    child: Text(
                      patient.firstName.isNotEmpty
                          ? patient.firstName[0].toUpperCase()
                          : '?',
                      style: theme.textTheme.titleMedium?.copyWith(
                        color: theme.colorScheme.primary,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  title: Text(patient.fullName,
                      style: const TextStyle(fontWeight: FontWeight.bold)),
                  subtitle: patient.patientIdentifier != null
                      ? Text('ID: ${patient.patientIdentifier}')
                      : null,
                  trailing: PopupMenuButton<String>(
                    icon: const Icon(Icons.more_vert_rounded),
                    onSelected: (value) {
                      if (value == 'remove') {
                        _confirmUnlink(context, patient, providerId);
                      }
                    },
                    itemBuilder: (_) => [
                      PopupMenuItem(
                        value: 'remove',
                        child: Row(
                          children: [
                            Icon(Icons.link_off_rounded,
                                color: theme.colorScheme.error, size: 20),
                            const SizedBox(width: 10),
                            Text(
                              l10n.provRemovePatient,
                              style:
                                  TextStyle(color: theme.colorScheme.error),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  onTap: () {
                    context.push('/provider/patients/${patient.id}');
                  },
                ),
              );
            },
          );
        },
      ),
    );
  }
}
