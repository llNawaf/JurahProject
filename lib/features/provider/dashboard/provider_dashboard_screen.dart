import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../../../blocs/auth/auth_cubit.dart';
import '../../../blocs/provider/provider_patients_cubit.dart';
import '../../../blocs/theme/theme_cubit.dart';
import '../../../core/localization/l10n/generated/app_localizations.dart';
import '../patients/provider_add_patient_modal.dart';

class ProviderDashboardScreen extends StatefulWidget {
  const ProviderDashboardScreen({super.key});

  @override
  State<ProviderDashboardScreen> createState() => _ProviderDashboardScreenState();
}

class _ProviderDashboardScreenState extends State<ProviderDashboardScreen> {
  @override
  void initState() {
    super.initState();
    final user = context.read<AuthCubit>().currentUser;
    if (user != null) {
      context.read<ProviderPatientsCubit>().loadPatients(user.id);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context)!;
    final user = context.watch<AuthCubit>().state.user;

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.provNavDashboard),
        actions: [
          IconButton(
            icon: Icon(
              theme.brightness == Brightness.light
                  ? Icons.dark_mode_rounded
                  : Icons.light_mode_rounded,
            ),
            onPressed: () {
              context.read<ThemeCubit>().toggleTheme(
                    theme.brightness == Brightness.light,
                  );
            },
          ),
        ],
      ),
      body: BlocBuilder<ProviderPatientsCubit, ProviderPatientsState>(
        builder: (context, state) {
          return CustomScrollView(
            slivers: [
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(24, 24, 24, 8),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        l10n.provWelcome(user?.fullName ?? 'Doctor'),
                        style: theme.textTheme.displayMedium,
                      ),
                      const SizedBox(height: 6),
                      Text(
                        l10n.provDailySummary,
                        style: theme.textTheme.bodyLarge?.copyWith(
                          color: theme.colorScheme.onSurface.withValues(alpha: 0.55),
                        ),
                      ),
                      const SizedBox(height: 28),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            l10n.provLinkedPatients,
                            style: theme.textTheme.titleLarge?.copyWith(
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          if (!state.isLoading)
                            Text(
                              l10n.provPatientsTotal(state.patients.length),
                              style: theme.textTheme.bodyMedium?.copyWith(
                                color: theme.colorScheme.onSurface.withValues(alpha: 0.5),
                              ),
                            ),
                        ],
                      ),
                      const SizedBox(height: 16),
                    ],
                  ),
                ),
              ),

              // Loading
              if (state.isLoading)
                const SliverFillRemaining(
                  child: Center(child: CircularProgressIndicator()),
                )

              // Error
              else if (state.error != null)
                SliverFillRemaining(
                  child: Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.error_outline_rounded,
                            size: 48,
                            color: theme.colorScheme.error.withValues(alpha: 0.5)),
                        const SizedBox(height: 12),
                        Text(state.error!,
                            style: TextStyle(color: theme.colorScheme.error)),
                      ],
                    ),
                  ),
                )

              // Empty state
              else if (state.patients.isEmpty)
                SliverFillRemaining(
                  child: Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.people_outline_rounded,
                          size: 72,
                          color: theme.colorScheme.primary.withValues(alpha: 0.25),
                        ),
                        const SizedBox(height: 20),
                        Text(
                          l10n.provNoLinkedPatients,
                          style: theme.textTheme.titleMedium?.copyWith(
                            color: theme.colorScheme.onSurface.withValues(alpha: 0.5),
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          l10n.provGoToPatients,
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: theme.colorScheme.onSurface.withValues(alpha: 0.4),
                          ),
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 28),
                        FilledButton.tonal(
                          onPressed: () => ProviderAddPatientModal.show(context),
                          child: Text(l10n.provAddPatient),
                        ),
                      ],
                    ),
                  ),
                )

              // Patient list
              else
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
                  sliver: SliverList(
                    delegate: SliverChildBuilderDelegate(
                      (context, index) {
                        final patient = state.patients[index];
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 12),
                          child: Card(
                            margin: EdgeInsets.zero,
                            shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(16)),
                            child: ListTile(
                              contentPadding: const EdgeInsets.symmetric(
                                  horizontal: 16, vertical: 8),
                              onTap: () => context.push(
                                  '/provider/patients/${patient.id}'),
                              leading: CircleAvatar(
                                backgroundColor:
                                    theme.colorScheme.primary.withValues(alpha: 0.1),
                                child: Text(
                                  patient.firstName.isNotEmpty
                                      ? patient.firstName[0].toUpperCase()
                                      : '?',
                                  style: TextStyle(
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
                              trailing: const Icon(Icons.chevron_right_rounded),
                            ),
                          ),
                        );
                      },
                      childCount: state.patients.length,
                    ),
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}
