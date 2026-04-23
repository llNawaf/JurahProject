import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../blocs/auth/auth_cubit.dart';
import '../../../core/localization/l10n/generated/app_localizations.dart';
import '../../../core/utils/app_error_mapper.dart';
import '../../../widgets/jurah_button.dart';
import '../../../widgets/jurah_password_field.dart';
import '../../../widgets/jurah_password_strength.dart';

class PatientSecurityScreen extends StatefulWidget {
  const PatientSecurityScreen({super.key});

  @override
  State<PatientSecurityScreen> createState() => _PatientSecurityScreenState();
}

class _PatientSecurityScreenState extends State<PatientSecurityScreen> {
  final _currentPassController = TextEditingController();
  final _newPassController = TextEditingController();
  final _confirmPassController = TextEditingController();

  String _newPassword = '';
  String _confirmPassword = '';
  bool _isSaving = false;

  @override
  void dispose() {
    _currentPassController.dispose();
    _newPassController.dispose();
    _confirmPassController.dispose();
    super.dispose();
  }

  bool get _isNewPasswordValid {
    if (_newPassword.length < 8) return false;
    if (!RegExp(r'[A-Z]').hasMatch(_newPassword)) return false;
    if (!RegExp(r'[a-z]').hasMatch(_newPassword)) return false;
    if (!RegExp(r'[0-9]').hasMatch(_newPassword)) return false;
    return true;
  }

  bool get _doPasswordsMatch => _confirmPassword.isEmpty || _newPassword == _confirmPassword;

  bool get _isFormValid =>
      _currentPassController.text.isNotEmpty &&
      _isNewPasswordValid &&
      _newPassword == _confirmPassword;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context)!;

    return BlocConsumer<AuthCubit, AuthState>(
      listener: (context, state) {
        if (_isSaving && !state.isLoading) {
          _isSaving = false;
          if (state.error != null) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(AppErrorMapper.mapNullable(state.error, AppLocalizations.of(context)!)),
                backgroundColor: theme.colorScheme.error,
              ),
            );
            context.read<AuthCubit>().clearError();
          } else {
            _currentPassController.clear();
            _newPassController.clear();
            _confirmPassController.clear();
            setState(() {
              _newPassword = '';
              _confirmPassword = '';
            });
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text(l10n.passwordChangedSuccess)),
            );
          }
        }
      },
      builder: (context, state) {
        return Scaffold(
          appBar: AppBar(
            title: Text(l10n.securityPassword),
            centerTitle: true,
          ),
          body: SingleChildScrollView(
            padding: const EdgeInsets.all(24.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  l10n.changePassword,
                  style: theme.textTheme.titleLarge
                      ?.copyWith(fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 24),
                JurahPasswordField(
                  label: l10n.currentPassword,
                  hint: '••••••••',
                  controller: _currentPassController,
                  onChanged: (_) => setState(() {}),
                ),
                const SizedBox(height: 20),
                JurahPasswordField(
                  label: l10n.newPassword,
                  hint: '••••••••',
                  controller: _newPassController,
                  onChanged: (val) => setState(() => _newPassword = val),
                ),
                JurahPasswordStrengthIndicator(password: _newPassword),
                const SizedBox(height: 12),
                JurahPasswordField(
                  label: l10n.confirmPassword,
                  hint: '••••••••',
                  controller: _confirmPassController,
                  onChanged: (val) => setState(() => _confirmPassword = val),
                  errorText: !_doPasswordsMatch ? l10n.passwordsDoNotMatch : null,
                ),
                const SizedBox(height: 48),
                JurahButton(
                  text: l10n.saveChanges,
                  isLoading: state.isLoading,
                  onPressed: (_isFormValid && !state.isLoading)
                      ? () {
                          setState(() => _isSaving = true);
                          context.read<AuthCubit>().changePassword(
                                _currentPassController.text,
                                _newPassController.text,
                              );
                        }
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
