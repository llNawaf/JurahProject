import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../../../blocs/auth/auth_cubit.dart';
import '../../../blocs/caregiver/caregiver_cubit.dart';
import '../../../core/localization/l10n/generated/app_localizations.dart';
import '../../../core/utils/app_error_mapper.dart';
import '../../../models/caregiver_link_model.dart';
import '../../../widgets/jurah_button.dart';
import '../../../widgets/jurah_text_field.dart';

class PatientManageCaregiverScreen extends StatefulWidget {
  const PatientManageCaregiverScreen({super.key});

  @override
  State<PatientManageCaregiverScreen> createState() =>
      _PatientManageCaregiverScreenState();
}

class _PatientManageCaregiverScreenState
    extends State<PatientManageCaregiverScreen> {
  @override
  void initState() {
    super.initState();
    final userId = context.read<AuthCubit>().currentUser?.id ?? '';
    if (userId.isNotEmpty) {
      context.read<CaregiverCubit>().loadStatus(userId);
    }
  }

  String get _userId => context.read<AuthCubit>().currentUser?.id ?? '';

  String _mapSuccessCode(String code, AppLocalizations l10n) {
    switch (code) {
      case CaregiverState.successRequestSentCaregiver:
        return l10n.successRequestSentCaregiver;
      case CaregiverState.successRequestSentPatient:
        return l10n.successRequestSentPatient;
      case CaregiverState.successCaregiverApproved:
        return l10n.successCaregiverApproved;
      case CaregiverState.successRequestRejected:
        return l10n.successRequestRejected;
      case CaregiverState.successLinkRemoved:
        return l10n.successLinkRemoved;
      default:
        return code;
    }
  }

  // ── Bottom sheet for Add Caregiver / Join Caregiver ─────────────

  void _showIdEntrySheet({required bool addCaregiver}) {
    final l10n = AppLocalizations.of(context)!;
    final controller = TextEditingController();

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (sheetCtx) {
        return Padding(
          padding: EdgeInsets.only(
            left: 24,
            right: 24,
            top: 24,
            bottom: MediaQuery.of(sheetCtx).viewInsets.bottom + 24,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                addCaregiver ? l10n.addCaregiver : l10n.joinCaregiver,
                style: Theme.of(sheetCtx)
                    .textTheme
                    .titleLarge
                    ?.copyWith(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              Text(
                addCaregiver ? l10n.addCaregiverDesc : l10n.joinCaregiverDesc,
                style: Theme.of(sheetCtx).textTheme.bodyMedium?.copyWith(
                    color: Theme.of(sheetCtx)
                        .colorScheme
                        .onSurface
                        .withValues(alpha: 0.6)),
              ),
              const SizedBox(height: 24),
              JurahTextField(
                controller: controller,
                label: l10n.enterPatientIdLabel,
                hint: l10n.enterPatientIdHint,
                keyboardType: TextInputType.number,
                isRequired: true,
                prefixIcon: const Icon(Icons.badge_rounded),
              ),
              const SizedBox(height: 24),
              BlocBuilder<CaregiverCubit, CaregiverState>(
                builder: (_, state) => JurahButton(
                  text: l10n.sendRequest,
                  isLoading: state.isSaving,
                  onPressed: state.isSaving
                      ? null
                      : () {
                          final id = controller.text.trim();
                          if (id.isEmpty) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(l10n.validIdentifierRequired),
                                backgroundColor:
                                    Theme.of(context).colorScheme.error,
                              ),
                            );
                            return;
                          }
                          Navigator.of(sheetCtx).pop();
                          final cubit = context.read<CaregiverCubit>();
                          if (addCaregiver) {
                            cubit.addCaregiverById(id);
                          } else {
                            cubit.joinAsCaregiverById(id);
                          }
                        },
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  // ── Build ────────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context)!;

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.manageCaregiver),
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh_rounded),
            tooltip: l10n.refreshStatus,
            onPressed: () =>
                context.read<CaregiverCubit>().loadStatus(_userId),
          ),
        ],
      ),
      body: BlocConsumer<CaregiverCubit, CaregiverState>(
        listener: (context, state) {
          if (state.successMessage != null) {
            final l10n = AppLocalizations.of(context)!;
            final msg = _mapSuccessCode(state.successMessage!, l10n);
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text(msg)),
            );
            context.read<CaregiverCubit>().clearMessages();
          }
          if (state.error != null) {
            final l10n = AppLocalizations.of(context)!;
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(AppErrorMapper.map(state.error!, l10n)),
                backgroundColor: theme.colorScheme.error,
              ),
            );
            context.read<CaregiverCubit>().clearMessages();
          }
        },
        builder: (context, state) {
          if (state.isLoading) {
            return const Center(child: CircularProgressIndicator());
          }
          return RefreshIndicator(
            onRefresh: () =>
                context.read<CaregiverCubit>().loadStatus(_userId),
            child: ListView(
              padding: const EdgeInsets.all(24),
              children: [
                // ── Top actions ────────────────────────────────────
                Row(
                  children: [
                    Expanded(
                      child: _ActionCard(
                        icon: Icons.person_add_rounded,
                        label: l10n.addCaregiver,
                        color: theme.colorScheme.primary,
                        onTap: () =>
                            _showIdEntrySheet(addCaregiver: true),
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: _ActionCard(
                        icon: Icons.volunteer_activism_rounded,
                        label: l10n.joinCaregiver,
                        color: Colors.teal,
                        onTap: () =>
                            _showIdEntrySheet(addCaregiver: false),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 32),

                // ── Incoming: requests I must respond to ──────────
                if (state.incomingPending.isNotEmpty) ...[
                  _SectionHeader(l10n.pendingRequests),
                  const SizedBox(height: 12),
                  ...state.incomingPending.map((link) {
                    final displayName = link.initiatedBy == 'caregiver'
                        ? link.caregiverName
                        : link.patientIdentifier != null
                            ? 'Patient #${link.patientIdentifier}'
                            : l10n.pendingRequests;
                    final subtitle = link.initiatedBy == 'caregiver'
                        ? l10n.someoneCaregiverRequest
                        : l10n.someoneCareForRequest;
                    return _PendingCard(
                      displayName: displayName,
                      subtitle: subtitle,
                      isSaving: state.isSaving,
                      onApprove: () =>
                          context.read<CaregiverCubit>().approveLink(link.id),
                      onReject: () =>
                          context.read<CaregiverCubit>().rejectLink(link.id),
                    );
                  }),
                  const SizedBox(height: 24),
                ],

                // ── Outgoing: requests waiting for the other party ─
                if (state.outgoingPending.isNotEmpty) ...[
                  _SectionHeader(l10n.caregiverPendingApproval),
                  const SizedBox(height: 12),
                  ...state.outgoingPending.map((link) {
                    final displayName = link.initiatedBy == 'patient'
                        ? link.caregiverName
                        : link.patientIdentifier != null
                            ? 'Patient #${link.patientIdentifier}'
                            : l10n.caregiverPendingApproval;
                    return _OutgoingPendingCard(
                      displayName: displayName,
                      isSaving: state.isSaving,
                      onCancel: () =>
                          context.read<CaregiverCubit>().rejectLink(link.id),
                    );
                  }),
                  const SizedBox(height: 24),
                ],

                // ── My caregivers ──────────────────────────────────
                _SectionHeader(l10n.myActiveLinks),
                const SizedBox(height: 12),
                if (state.myActiveLinks.isEmpty)
                  _EmptyHint(l10n.noLinkedCaregivers)
                else
                  ...state.myActiveLinks.map(
                    (link) => _ActiveCaregiverCard(
                      link: link,
                      isSaving: state.isSaving,
                      onRemove: () =>
                          context.read<CaregiverCubit>().removeLink(link.id),
                    ),
                  ),
                const SizedBox(height: 24),

                // ── Patients I care for ────────────────────────────
                _SectionHeader(l10n.caringForLinks),
                const SizedBox(height: 12),
                if (state.caringForLinks.isEmpty)
                  _EmptyHint(l10n.noLinkedPatients)
                else
                  ...state.caringForLinks.map(
                    (link) => _CaringForCard(
                      link: link,
                      isSaving: state.isSaving,
                      onRemove: () =>
                          context.read<CaregiverCubit>().removeLink(link.id),
                      onViewSummary: () => context.push(
                        '/patient/settings/manage_caregiver/caregiver_summary',
                        extra: link,
                      ),
                    ),
                  ),
              ],
            ),
          );
        },
      ),
    );
  }
}

// ── Reusable sub-widgets ─────────────────────────────────────────

class _ActionCard extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;

  const _ActionCard({
    required this.icon,
    required this.label,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 20),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.08),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: color.withValues(alpha: 0.25)),
        ),
        child: Column(
          children: [
            Icon(icon, color: color, size: 36),
            const SizedBox(height: 8),
            Text(
              label,
              style: TextStyle(
                  fontWeight: FontWeight.bold, color: color, fontSize: 13),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  final String text;
  const _SectionHeader(this.text);

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: Theme.of(context)
          .textTheme
          .titleMedium
          ?.copyWith(fontWeight: FontWeight.bold),
    );
  }
}

class _EmptyHint extends StatelessWidget {
  final String text;
  const _EmptyHint(this.text);

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 16),
      decoration: BoxDecoration(
        color: Theme.of(context)
            .colorScheme
            .onSurface
            .withValues(alpha: 0.04),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Text(
        text,
        style: TextStyle(
            color: Theme.of(context)
                .colorScheme
                .onSurface
                .withValues(alpha: 0.5)),
        textAlign: TextAlign.center,
      ),
    );
  }
}

class _PendingCard extends StatelessWidget {
  final String displayName;
  final String subtitle;
  final bool isSaving;
  final VoidCallback onApprove;
  final VoidCallback onReject;

  const _PendingCard({
    required this.displayName,
    required this.subtitle,
    required this.isSaving,
    required this.onApprove,
    required this.onReject,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context)!;
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.orange.withValues(alpha: 0.05),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.orange.withValues(alpha: 0.3)),
      ),
      child: Row(
        children: [
          CircleAvatar(
            backgroundColor: Colors.orange.withValues(alpha: 0.1),
            child: const Icon(Icons.person, color: Colors.orange),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(displayName,
                    style:
                        const TextStyle(fontWeight: FontWeight.bold)),
                Text(subtitle,
                    style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onSurface
                            .withValues(alpha: 0.6))),
              ],
            ),
          ),
          IconButton(
            icon: const Icon(Icons.check_circle_rounded,
                color: Colors.green),
            tooltip: l10n.approveRequest,
            onPressed: isSaving ? null : onApprove,
          ),
          IconButton(
            icon: Icon(Icons.cancel_rounded,
                color: theme.colorScheme.error),
            tooltip: l10n.rejectRequest,
            onPressed: isSaving ? null : onReject,
          ),
        ],
      ),
    );
  }
}

class _OutgoingPendingCard extends StatelessWidget {
  final String displayName;
  final bool isSaving;
  final VoidCallback onCancel;

  const _OutgoingPendingCard({
    required this.displayName,
    required this.isSaving,
    required this.onCancel,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context)!;
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: theme.colorScheme.onSurface.withValues(alpha: 0.04),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: theme.colorScheme.onSurface.withValues(alpha: 0.12)),
      ),
      child: Row(
        children: [
          CircleAvatar(
            backgroundColor: theme.colorScheme.onSurface.withValues(alpha: 0.08),
            child: Icon(Icons.hourglass_top_rounded,
                color: theme.colorScheme.onSurface.withValues(alpha: 0.4)),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(displayName,
                    style: const TextStyle(fontWeight: FontWeight.bold)),
                Text(l10n.caregiverPendingApproval,
                    style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onSurface
                            .withValues(alpha: 0.5))),
              ],
            ),
          ),
          TextButton(
            onPressed: isSaving ? null : onCancel,
            child: Text(l10n.removeLink,
                style: TextStyle(color: theme.colorScheme.error)),
          ),
        ],
      ),
    );
  }
}

class _ActiveCaregiverCard extends StatelessWidget {
  final CaregiverLinkModel link;
  final bool isSaving;
  final VoidCallback onRemove;

  const _ActiveCaregiverCard({
    required this.link,
    required this.isSaving,
    required this.onRemove,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context)!;
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.green.withValues(alpha: 0.04),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.green.withValues(alpha: 0.25)),
      ),
      child: Row(
        children: [
          CircleAvatar(
            backgroundColor:
                theme.colorScheme.primary.withValues(alpha: 0.1),
            child: Icon(Icons.favorite_rounded,
                color: theme.colorScheme.primary),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(link.caregiverName,
                    style:
                        const TextStyle(fontWeight: FontWeight.bold)),
                Text(l10n.primaryCaregiver,
                    style: theme.textTheme.bodySmall?.copyWith(
                        color: Colors.green[700])),
              ],
            ),
          ),
          TextButton(
            onPressed: isSaving ? null : onRemove,
            child: Text(l10n.removeLink,
                style: TextStyle(color: theme.colorScheme.error)),
          ),
        ],
      ),
    );
  }
}

class _CaringForCard extends StatelessWidget {
  final CaregiverLinkModel link;
  final bool isSaving;
  final VoidCallback onRemove;
  final VoidCallback onViewSummary;

  const _CaringForCard({
    required this.link,
    required this.isSaving,
    required this.onRemove,
    required this.onViewSummary,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context)!;
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.teal.withValues(alpha: 0.04),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.teal.withValues(alpha: 0.25)),
      ),
      child: Row(
        children: [
          CircleAvatar(
            backgroundColor: Colors.teal.withValues(alpha: 0.1),
            child: const Icon(Icons.monitor_heart_rounded,
                color: Colors.teal),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  link.patientIdentifier != null
                      ? 'Patient #${link.patientIdentifier}'
                      : 'Patient #${link.patientId.substring(0, 8)}',
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
                Text(
                  'Since ${link.createdAt.toLocal().toString().substring(0, 10)}',
                  style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.onSurface
                          .withValues(alpha: 0.6)),
                ),
              ],
            ),
          ),
          TextButton(
            onPressed: onViewSummary,
            child: Text(l10n.viewSummary),
          ),
          IconButton(
            icon: Icon(Icons.link_off_rounded,
                color: theme.colorScheme.error, size: 20),
            tooltip: l10n.removeLink,
            onPressed: isSaving ? null : onRemove,
          ),
        ],
      ),
    );
  }
}
