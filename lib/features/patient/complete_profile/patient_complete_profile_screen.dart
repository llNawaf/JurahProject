import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import '../../../blocs/auth/auth_cubit.dart';
import '../../../core/localization/l10n/generated/app_localizations.dart';
import '../../../core/utils/app_error_mapper.dart';
import '../../../widgets/jurah_button.dart';

class PatientCompleteProfileScreen extends StatefulWidget {
  const PatientCompleteProfileScreen({super.key});

  @override
  State<PatientCompleteProfileScreen> createState() =>
      _PatientCompleteProfileScreenState();
}

class _PatientCompleteProfileScreenState
    extends State<PatientCompleteProfileScreen> {
  DateTime? _dateOfBirth;
  final _weightController = TextEditingController();
  final _formKey = GlobalKey<FormState>();
  bool _saving = false;

  @override
  void dispose() {
    _weightController.dispose();
    super.dispose();
  }

  Future<void> _pickDateOfBirth() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _dateOfBirth ?? DateTime(now.year - 25),
      firstDate: DateTime(now.year - 120),
      lastDate: now,
    );
    if (picked != null) {
      setState(() => _dateOfBirth = picked);
    }
  }

  void _onStateChange(BuildContext context, AuthState state) {
    if (!state.isLoading && _saving) {
      _saving = false;
      if (state.error != null) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: Text(AppErrorMapper.mapNullable(state.error, AppLocalizations.of(context)!)),
          backgroundColor: Theme.of(context).colorScheme.error,
        ));
        context.read<AuthCubit>().clearError();
      } else if (state.user?.isPatientProfileComplete == true) {
        context.go('/patient/home');
      }
    }
  }

  void _submit(BuildContext context, AuthState state) {
    if (!_formKey.currentState!.validate()) return;
    if (_dateOfBirth == null) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text(AppLocalizations.of(context)!.dob),
        backgroundColor: Theme.of(context).colorScheme.error,
      ));
      return;
    }
    final weight = double.tryParse(_weightController.text.trim());
    if (weight == null || weight <= 0) return;

    setState(() => _saving = true);
    context.read<AuthCubit>().updatePatientProfile(
          dateOfBirth: _dateOfBirth!,
          weightKg: weight,
        );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context)!;

    return BlocConsumer<AuthCubit, AuthState>(
      listener: _onStateChange,
      builder: (context, state) {
        return Scaffold(
          appBar: AppBar(
            title: Text(l10n.completeProfile),
            centerTitle: true,
            automaticallyImplyLeading: false,
          ),
          body: SingleChildScrollView(
            padding: const EdgeInsets.all(24.0),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    l10n.completeProfileSubtitle,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: theme.colorScheme.onSurface.withValues(alpha: 0.6),
                    ),
                  ),
                  const SizedBox(height: 32),

                  // ── Date of Birth ──────────────────────────────
                  Text(
                    l10n.dob,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.onSurface.withValues(alpha: 0.55),
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 8),
                  GestureDetector(
                    onTap: state.isLoading ? null : _pickDateOfBirth,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 16, vertical: 16),
                      decoration: BoxDecoration(
                        border: Border.all(
                          color: theme.colorScheme.outline.withValues(alpha: 0.5),
                        ),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Row(
                        children: [
                          Icon(Icons.calendar_today_rounded,
                              size: 18,
                              color: theme.colorScheme.primary),
                          const SizedBox(width: 12),
                          Text(
                            _dateOfBirth != null
                                ? DateFormat('dd MMM yyyy').format(_dateOfBirth!)
                                : l10n.dob,
                            style: theme.textTheme.bodyLarge?.copyWith(
                              color: _dateOfBirth != null
                                  ? null
                                  : theme.colorScheme.onSurface
                                      .withValues(alpha: 0.4),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),

                  // ── Weight ────────────────────────────────────
                  Text(
                    '${l10n.weight} (${l10n.kg})',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.onSurface.withValues(alpha: 0.55),
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 8),
                  TextFormField(
                    controller: _weightController,
                    keyboardType: const TextInputType.numberWithOptions(
                        decimal: true),
                    enabled: !state.isLoading,
                    decoration: InputDecoration(
                      hintText: '70',
                      suffixText: l10n.kg,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      contentPadding: const EdgeInsets.symmetric(
                          horizontal: 16, vertical: 16),
                    ),
                    validator: (v) {
                      final val = double.tryParse(v?.trim() ?? '');
                      if (val == null || val <= 0) return '${l10n.weight} must be a positive number';
                      return null;
                    },
                  ),
                  const SizedBox(height: 40),

                  JurahButton(
                    text: l10n.saveChanges,
                    isLoading: state.isLoading && _saving,
                    onPressed: state.isLoading
                        ? null
                        : () => _submit(context, state),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
