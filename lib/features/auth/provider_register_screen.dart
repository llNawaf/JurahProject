import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../../../blocs/auth/auth_cubit.dart';
import '../../../core/localization/l10n/generated/app_localizations.dart';
import '../../../core/utils/app_error_mapper.dart';
import '../../../widgets/jurah_button.dart';
import '../../../widgets/jurah_text_field.dart';
import '../../../widgets/jurah_password_field.dart';
import '../../../widgets/jurah_password_strength.dart';

class ProviderRegisterScreen extends StatefulWidget {
  const ProviderRegisterScreen({super.key});

  @override
  State<ProviderRegisterScreen> createState() => _ProviderRegisterScreenState();
}

class _ProviderRegisterScreenState extends State<ProviderRegisterScreen> {
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _licenseController = TextEditingController();
  final _passController = TextEditingController();
  final _confirmPassController = TextEditingController();

  String _password = '';
  String _confirmPassword = '';

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _licenseController.dispose();
    _passController.dispose();
    _confirmPassController.dispose();
    super.dispose();
  }

  bool get _isPasswordValid {
    if (_password.length < 8) return false;
    if (!RegExp(r'[A-Z]').hasMatch(_password)) return false;
    if (!RegExp(r'[a-z]').hasMatch(_password)) return false;
    if (!RegExp(r'[0-9]').hasMatch(_password)) return false;
    return true;
  }

  bool get _doPasswordsMatch {
    if (_confirmPassword.isEmpty) return true;
    return _password == _confirmPassword;
  }

  bool get _isFormValid {
    return _nameController.text.isNotEmpty &&
        _emailController.text.isNotEmpty &&
        _licenseController.text.isNotEmpty &&
        _isPasswordValid &&
        _password == _confirmPassword;
  }

  void _handleRegister(BuildContext context) {
    context.read<AuthCubit>().initiateRegistration(
          _emailController.text.trim(),
          _passController.text,
          role: 'provider',
          fullName: _nameController.text.trim(),
          licenseNumber: _licenseController.text.trim(),
        );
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
              content: Text(AppErrorMapper.map(state.error!, l10n)),
              backgroundColor: theme.colorScheme.error,
            ),
          );
          context.read<AuthCubit>().clearError();
        }
        if (state.otpSent) {
          context.read<AuthCubit>().resetOtpSent();
          context.push('/otp_verification');
        }
      },
      builder: (context, state) {
        return Scaffold(
          appBar: AppBar(title: Text(l10n.regProviderTitle)),
          body: SingleChildScrollView(
            padding: const EdgeInsets.all(24.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(l10n.regProviderHeadline,
                    style: theme.textTheme.displayMedium),
                const SizedBox(height: 8),
                Text(
                  l10n.regProviderSubtitle,
                  style: theme.textTheme.bodyLarge?.copyWith(
                    color: theme.textTheme.labelSmall?.color,
                  ),
                ),
                const SizedBox(height: 32),
                JurahTextField(
                  label: l10n.fullName,
                  hint: l10n.regProviderNameHint,
                  controller: _nameController,
                  isRequired: true,
                  onChanged: (_) => setState(() {}),
                ),
                const SizedBox(height: 20),
                JurahTextField(
                  label: l10n.email,
                  hint: l10n.enterWorkEmail,
                  controller: _emailController,
                  keyboardType: TextInputType.emailAddress,
                  isRequired: true,
                  onChanged: (_) => setState(() {}),
                ),
                const SizedBox(height: 20),
                JurahTextField(
                  label: l10n.regLicenseNumber,
                  hint: l10n.regLicenseHint,
                  controller: _licenseController,
                  isRequired: true,
                  onChanged: (_) => setState(() {}),
                ),
                const SizedBox(height: 20),
                JurahPasswordField(
                  label: l10n.password,
                  hint: l10n.regPasswordHint,
                  controller: _passController,
                  isRequired: true,
                  onChanged: (val) => setState(() => _password = val),
                ),
                JurahPasswordStrengthIndicator(password: _password),
                const SizedBox(height: 12),
                JurahPasswordField(
                  label: l10n.confirmPassword,
                  hint: l10n.regConfirmPasswordHint,
                  controller: _confirmPassController,
                  isRequired: true,
                  onChanged: (val) => setState(() => _confirmPassword = val),
                  errorText: !_doPasswordsMatch
                      ? l10n.passwordsDoNotMatch
                      : null,
                ),
                const SizedBox(height: 40),
                JurahButton(
                  text: l10n.regSubmitApplication,
                  type: ButtonType.secondary,
                  isLoading: state.isLoading,
                  onPressed: (_isFormValid && !state.isLoading)
                      ? () => _handleRegister(context)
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
