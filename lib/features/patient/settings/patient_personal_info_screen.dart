import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import '../../../blocs/auth/auth_cubit.dart';
import '../../../core/localization/l10n/generated/app_localizations.dart';
import '../../../core/utils/app_error_mapper.dart';
import '../../../widgets/jurah_button.dart';
import '../../../widgets/jurah_text_field.dart';

// Email change progresses through these steps in order.
enum _EmailStep {
  none,      // idle — show email row with Edit button
  enterNew,  // user enters new email
  linkSent,  // confirmation link sent — waiting for deep-link callback
}

class PatientPersonalInfoScreen extends StatefulWidget {
  const PatientPersonalInfoScreen({super.key});

  @override
  State<PatientPersonalInfoScreen> createState() =>
      _PatientPersonalInfoScreenState();
}

class _PatientPersonalInfoScreenState
    extends State<PatientPersonalInfoScreen> {
  final _newEmailController = TextEditingController();

  _EmailStep _emailStep = _EmailStep.none;
  String _pendingNewEmail = '';

  bool _isSavingName = false;
  bool _isSendingLink = false;

  @override
  void dispose() {
    _newEmailController.dispose();
    super.dispose();
  }

  void _cancelEmailChange(BuildContext context) {
    context.read<AuthCubit>().clearError();
    setState(() {
      _emailStep = _EmailStep.none;
      _newEmailController.clear();
      _pendingNewEmail = '';
      _isSendingLink = false;
    });
  }

  // ── Name edit dialog ──────────────────────────────────────────

  void _showEditNameDialog(BuildContext context, String currentName) {
    final controller = TextEditingController(text: currentName);
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context)!;

    showDialog<void>(
      context: context,
      builder: (dialogCtx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Text(l10n.fullName),
        content: TextField(
          controller: controller,
          autofocus: true,
          textCapitalization: TextCapitalization.words,
          decoration: InputDecoration(
            hintText: l10n.fullName,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogCtx).pop(),
            child: Text(l10n.cancelLabel),
          ),
          FilledButton(
            onPressed: () {
              final name = controller.text.trim();
              if (name.isEmpty) return;
              Navigator.of(dialogCtx).pop();
              setState(() => _isSavingName = true);
              context.read<AuthCubit>().updateProfile(fullName: name);
            },
            style: FilledButton.styleFrom(
              backgroundColor: theme.colorScheme.primary,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
            ),
            child: Text(l10n.saveChanges),
          ),
        ],
      ),
    );
  }

  // ── Listener ──────────────────────────────────────────────────

  void _onStateChange(BuildContext context, AuthState state) {
    if (state.isLoading) return;
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context)!;

    if (_isSavingName) {
      _isSavingName = false;
      if (state.error != null) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: Text(AppErrorMapper.mapNullable(state.error, AppLocalizations.of(context)!)),
          backgroundColor: theme.colorScheme.error,
        ));
        context.read<AuthCubit>().clearError();
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(l10n.nameUpdatedSuccess)),
        );
      }
    }

    if (_isSendingLink) {
      _isSendingLink = false;
      if (state.error == null) {
        setState(() {
          _pendingNewEmail = _newEmailController.text.trim();
          _emailStep = _EmailStep.linkSent;
        });
      }
    }

    if (_emailStep == _EmailStep.linkSent &&
        state.user?.email == _pendingNewEmail) {
      setState(() {
        _emailStep = _EmailStep.none;
        _newEmailController.clear();
        _pendingNewEmail = '';
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.emailUpdatedSuccess)),
      );
    }
  }

  // ── Build ─────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context)!;

    return BlocConsumer<AuthCubit, AuthState>(
      listener: _onStateChange,
      builder: (context, state) {
        final user = state.user;
        final currentName = user?.fullName ?? '';
        final currentEmail = user?.email ?? '';

        return Scaffold(
          appBar: AppBar(
            title: Text(l10n.personalInfo),
            centerTitle: true,
          ),
          body: SingleChildScrollView(
            padding: const EdgeInsets.all(24.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // ── Account details ────────────────────────────
                Text(
                  l10n.accountDetails,
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 12),

                // ── Full Name ──────────────────────────────────
                _InfoRow(
                  label: l10n.fullName,
                  value: currentName,
                  onEdit: state.isLoading
                      ? null
                      : () => _showEditNameDialog(context, currentName),
                  editLabel: l10n.editAction,
                ),
                const SizedBox(height: 12),

                // ── Email ──────────────────────────────────────
                _InfoRow(
                  label: l10n.email,
                  value: currentEmail,
                  onEdit: (_emailStep != _EmailStep.none || state.isLoading)
                      ? null
                      : () => setState(() {
                            _emailStep = _EmailStep.enterNew;
                            _newEmailController.clear();
                          }),
                  editLabel: _emailStep == _EmailStep.none
                      ? l10n.editAction
                      : null,
                ),

                // ── Email-change steps ─────────────────────────
                if (_emailStep != _EmailStep.none) ...[
                  const SizedBox(height: 20),
                  const Divider(),
                  const SizedBox(height: 20),

                  if (_emailStep == _EmailStep.enterNew) ...[
                    _StepHeader(step: '1', title: l10n.enterNewEmailTitle),
                    const SizedBox(height: 16),
                    JurahTextField(
                      label: l10n.newEmailAddress,
                      hint: l10n.newEmailAddress,
                      controller: _newEmailController,
                      keyboardType: TextInputType.emailAddress,
                    ),
                    if (state.error != null) ...[
                      const SizedBox(height: 8),
                      _ErrorText(message: state.error!),
                    ],
                    const SizedBox(height: 16),
                    Row(children: [
                      Expanded(
                        child: JurahButton(
                          text: l10n.changeEmail,
                          isLoading: state.isLoading && _isSendingLink,
                          onPressed: state.isLoading
                              ? null
                              : () {
                                  final email =
                                      _newEmailController.text.trim();
                                  if (email.isEmpty) return;
                                  setState(() => _isSendingLink = true);
                                  context
                                      .read<AuthCubit>()
                                      .initiateEmailChange(email);
                                },
                        ),
                      ),
                      const SizedBox(width: 12),
                      OutlinedButton(
                        onPressed: () => _cancelEmailChange(context),
                        child: Text(l10n.cancelLabel),
                      ),
                    ]),
                  ],

                  if (_emailStep == _EmailStep.linkSent) ...[
                    _InfoBanner(
                      text: l10n.emailChangeLinkSentDesc(_pendingNewEmail),
                    ),
                    const SizedBox(height: 16),
                    Align(
                      alignment: AlignmentDirectional.centerStart,
                      child: OutlinedButton(
                        onPressed: () => _cancelEmailChange(context),
                        child: Text(l10n.cancelLabel),
                      ),
                    ),
                  ],
                ],

                const SizedBox(height: 24),
                const Divider(),
                const SizedBox(height: 16),

                // ── Patient details section ────────────────────
                Text(
                  l10n.patientIdentifier,
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 12),

                // ── Patient ID ────────────────────────────────
                _InfoRow(
                  label: l10n.patientIdentifier,
                  value: user?.patientIdentifier ?? '—',
                ),
                const SizedBox(height: 12),

                // ── Date of Birth ─────────────────────────────
                _InfoRow(
                  label: l10n.dob,
                  value: user?.dateOfBirth != null
                      ? DateFormat('dd MMM yyyy').format(user!.dateOfBirth!)
                      : '—',
                ),
                const SizedBox(height: 12),

                // ── Age ───────────────────────────────────────
                _InfoRow(
                  label: l10n.age,
                  value: user?.age != null
                      ? '${user!.age} ${l10n.years}'
                      : '—',
                ),
                const SizedBox(height: 12),

                // ── Weight ────────────────────────────────────
                _InfoRow(
                  label: '${l10n.weight} (${l10n.kg})',
                  value: user?.weightKg != null
                      ? '${user!.weightKg!.toStringAsFixed(user.weightKg! % 1 == 0 ? 0 : 1)} ${l10n.kg}'
                      : '—',
                ),

                const SizedBox(height: 48),
              ],
            ),
          ),
        );
      },
    );
  }
}

// ── Small reusable widgets ─────────────────────────────────────

class _InfoRow extends StatelessWidget {
  final String label;
  final String value;
  final String? editLabel;
  final VoidCallback? onEdit;

  const _InfoRow({
    required this.label,
    required this.value,
    this.editLabel,
    this.onEdit,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    label,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.onSurface
                          .withValues(alpha: 0.55),
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    value.isEmpty ? '—' : value,
                    style: theme.textTheme.bodyLarge
                        ?.copyWith(fontWeight: FontWeight.w500),
                  ),
                ],
              ),
            ),
            if (editLabel != null && onEdit != null)
              TextButton(
                onPressed: onEdit,
                style: TextButton.styleFrom(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 12, vertical: 6),
                ),
                child: Text(
                  editLabel!,
                  style: TextStyle(
                    color: theme.colorScheme.primary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _StepHeader extends StatelessWidget {
  final String step;
  final String title;

  const _StepHeader({required this.step, required this.title});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Row(
      children: [
        CircleAvatar(
          radius: 12,
          backgroundColor: theme.colorScheme.primary,
          child: Text(
            step,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 12,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
        const SizedBox(width: 10),
        Text(
          title,
          style: theme.textTheme.titleSmall?.copyWith(
            fontWeight: FontWeight.w600,
            color: const Color(0xFF8FB7B0),
          ),
        ),
      ],
    );
  }
}

class _InfoBanner extends StatelessWidget {
  final String text;

  const _InfoBanner({required this.text});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: theme.colorScheme.primary.withValues(alpha: 0.07),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(text, style: theme.textTheme.bodySmall),
    );
  }
}

class _ErrorText extends StatelessWidget {
  final String message;

  const _ErrorText({required this.message});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Text(
      message,
      style: TextStyle(color: theme.colorScheme.error, fontSize: 13),
    );
  }
}
