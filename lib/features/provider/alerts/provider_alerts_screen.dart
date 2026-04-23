import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../blocs/alerts/provider_alerts_cubit.dart';
import '../../../blocs/auth/auth_cubit.dart';
import '../../../core/localization/l10n/generated/app_localizations.dart';
import '../../../models/provider_alert_model.dart';
import '../../../services/provider_alerts_service.dart';

class ProviderAlertsScreen extends StatefulWidget {
  const ProviderAlertsScreen({super.key});

  @override
  State<ProviderAlertsScreen> createState() => _ProviderAlertsScreenState();
}

class _ProviderAlertsScreenState extends State<ProviderAlertsScreen> {
  void _showDetail(BuildContext context, ProviderAlertModel alert) {
    final providerUid = context.read<AuthCubit>().currentUser?.id ?? '';
    final theme = Theme.of(context);
    final l10n  = AppLocalizations.of(context)!;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => Container(
        decoration: BoxDecoration(
          color: theme.scaffoldBackgroundColor,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
        ),
        padding: const EdgeInsets.fromLTRB(24, 16, 24, 32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 40, height: 4,
                margin: const EdgeInsets.only(bottom: 20),
                decoration: BoxDecoration(
                  color: theme.colorScheme.onSurface.withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            Text(alert.patientName,
                style: theme.textTheme.titleLarge
                    ?.copyWith(fontWeight: FontWeight.bold)),
            const SizedBox(height: 4),
            Text(l10n.alertSkipCount(alert.skipCount),
                style: TextStyle(color: theme.colorScheme.error)),
            const SizedBox(height: 20),
            FutureBuilder<List<SkippedDoseDetail>>(
              future: ProviderAlertsService()
                  .getSkippedDosesToday(providerUid, alert.patientId),
              builder: (ctx, snap) {
                if (snap.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }
                if (snap.hasError || snap.data == null || snap.data!.isEmpty) {
                  return const SizedBox.shrink();
                }
                return Column(
                  children: snap.data!.map((d) => Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Icon(Icons.medication_rounded,
                            size: 18,
                            color: theme.colorScheme.error.withValues(alpha: 0.7)),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(d.medicationName,
                                  style: theme.textTheme.bodyMedium
                                      ?.copyWith(fontWeight: FontWeight.w600)),
                              if (d.skipReason != null)
                                Text(d.skipReason!,
                                    style: theme.textTheme.bodySmall?.copyWith(
                                      color: theme.colorScheme.onSurface
                                          .withValues(alpha: 0.6),
                                    )),
                            ],
                          ),
                        ),
                      ],
                    ),
                  )).toList(),
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  @override
  void initState() {
    super.initState();
    final uid = context.read<AuthCubit>().currentUser?.id ?? '';
    if (uid.isNotEmpty) {
      context.read<ProviderAlertsCubit>().load(uid);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n  = AppLocalizations.of(context)!;

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.provNavAlerts),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh_rounded),
            onPressed: () {
              final uid = context.read<AuthCubit>().currentUser?.id ?? '';
              if (uid.isNotEmpty) {
                context.read<ProviderAlertsCubit>().load(uid);
              }
            },
          ),
        ],
      ),
      body: BlocBuilder<ProviderAlertsCubit, ProviderAlertsState>(
        builder: (context, state) {
          if (state.isLoading) {
            return const Center(child: CircularProgressIndicator());
          }

          if (state.error != null) {
            return Center(
              child: Text(
                state.error!,
                style: TextStyle(color: theme.colorScheme.error),
                textAlign: TextAlign.center,
              ),
            );
          }

          if (state.alerts.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.notifications_none_rounded,
                    size: 72,
                    color: theme.colorScheme.onSurface.withValues(alpha: 0.2),
                  ),
                  const SizedBox(height: 20),
                  Text(
                    l10n.provNoAlerts,
                    style: theme.textTheme.titleMedium?.copyWith(
                      color: theme.colorScheme.onSurface.withValues(alpha: 0.45),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    l10n.provMissedDoseAlerts,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: theme.colorScheme.onSurface.withValues(alpha: 0.35),
                    ),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            );
          }

          return ListView.separated(
            padding: const EdgeInsets.all(24),
            itemCount: state.alerts.length,
            separatorBuilder: (_, __) => const SizedBox(height: 12),
            itemBuilder: (context, index) {
              final alert = state.alerts[index];
              return Card(
                margin: EdgeInsets.zero,
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16)),
                child: ListTile(
                  contentPadding:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  onTap: () => _showDetail(context, alert),
                  trailing: Icon(Icons.chevron_right_rounded,
                      color: theme.colorScheme.onSurface.withValues(alpha: 0.3)),
                  leading: CircleAvatar(
                    backgroundColor:
                        theme.colorScheme.error.withValues(alpha: 0.1),
                    child: Icon(Icons.warning_amber_rounded,
                        color: theme.colorScheme.error),
                  ),
                  title: Text(
                    alert.patientName,
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  subtitle: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        l10n.alertSkipCount(alert.skipCount),
                        style: TextStyle(color: theme.colorScheme.error),
                      ),
                      if (alert.skipReasons != null) ...[
                        const SizedBox(height: 2),
                        Text(
                          alert.skipReasons!,
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: theme.colorScheme.onSurface
                                .withValues(alpha: 0.6),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
