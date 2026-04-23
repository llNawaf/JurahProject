import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../blocs/auth/auth_cubit.dart';
import '../../../core/localization/l10n/generated/app_localizations.dart';
import '../../../core/utils/app_error_mapper.dart';
import '../../../widgets/jurah_button.dart';
import '../../../widgets/jurah_password_field.dart';
import '../../../widgets/jurah_password_strength.dart';

class ResetPasswordScreen extends StatefulWidget {
  const ResetPasswordScreen({super.key});

  @override
  State<ResetPasswordScreen> createState() => _ResetPasswordScreenState();
}

class _ResetPasswordScreenState extends State<ResetPasswordScreen> {
  final _newPasswordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();

  @override
  void dispose() {
    _newPasswordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  bool get _isPasswordValid {
    final p = _newPasswordController.text;
    if (p.length < 8) return false;
    if (!RegExp(r'[A-Z]').hasMatch(p)) return false;
    if (!RegExp(r'[a-z]').hasMatch(p)) return false;
    if (!RegExp(r'[0-9]').hasMatch(p)) return false;
    return true;
  }

  bool get _passwordsMatch =>
      _newPasswordController.text.isNotEmpty &&
      _newPasswordController.text == _confirmPasswordController.text;

  bool get _canSubmit => _isPasswordValid && _passwordsMatch;

  void _submit() {
    if (!_canSubmit) return;
    context.read<AuthCubit>().resetPassword(_newPasswordController.text);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context)!;

    return BlocConsumer<AuthCubit, AuthState>(
      listener: (context, state) {
        if (state.error != null) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(AppErrorMapper.mapNullable(state.error, AppLocalizations.of(context)!)),
              backgroundColor: theme.colorScheme.error,
            ),
          );
          context.read<AuthCubit>().clearError();
        }
        // On success, resetPassword() emits const AuthState() which sets
        // user = null and passwordRecoveryPending = false.
        // The router redirect will then route to /role_selection automatically.
      },
      builder: (context, state) {
        final confirmTouched = _confirmPasswordController.text.isNotEmpty;
        final mismatch = confirmTouched && !_passwordsMatch;

        return Scaffold(
          appBar: AppBar(
            title: Text(l10n.createNewPassword),
            // Disable back navigation — the user must complete or abandon via
            // another route. Going back would leave an active recovery session
            // with no way to proceed.
            automaticallyImplyLeading: false,
          ),
          body: SingleChildScrollView(
            padding: const EdgeInsets.all(24.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(l10n.createNewPassword,
                    style: theme.textTheme.displayMedium),
                const SizedBox(height: 32),
                JurahPasswordField(
                  label: l10n.newPassword,
                  hint: l10n.newPassword,
                  controller: _newPasswordController,
                  onChanged: (_) => setState(() {}),
                ),
                JurahPasswordStrengthIndicator(
                  password: _newPasswordController.text,
                ),
                const SizedBox(height: 8),
                JurahPasswordField(
                  label: l10n.confirmPassword,
                  hint: l10n.confirmPassword,
                  controller: _confirmPasswordController,
                  errorText: mismatch ? l10n.passwordsDoNotMatch : null,
                  onChanged: (_) => setState(() {}),
                ),
                const SizedBox(height: 32),
                JurahButton(
                  text: l10n.updatePassword,
                  isLoading: state.isLoading,
                  onPressed: (_canSubmit && !state.isLoading)
                      ? _submit
                      : null,
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
