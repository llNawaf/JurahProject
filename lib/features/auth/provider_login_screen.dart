import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../widgets/jurah_button.dart';
import '../../../widgets/jurah_text_field.dart';
import '../../../blocs/auth/auth_cubit.dart';
import '../../../blocs/locale/locale_cubit.dart';
import '../../../blocs/theme/theme_cubit.dart';
import '../../../core/localization/l10n/generated/app_localizations.dart';
import '../../../core/utils/app_error_mapper.dart';
import '../../../core/utils/app_validators.dart';

class ProviderLoginScreen extends StatefulWidget {
  const ProviderLoginScreen({super.key});

  @override
  State<ProviderLoginScreen> createState() => _ProviderLoginScreenState();
}

class _ProviderLoginScreenState extends State<ProviderLoginScreen> {
  final _emailController = TextEditingController();
  final _passController = TextEditingController();

  String? _emailError;
  String? _passwordError;

  @override
  void dispose() {
    _emailController.dispose();
    _passController.dispose();
    super.dispose();
  }

  bool _validate(AppLocalizations l10n) {
    final emailErr = AppValidators.email(_emailController.text, l10n);
    final passErr = AppValidators.password(_passController.text, l10n);
    setState(() {
      _emailError = emailErr;
      _passwordError = passErr;
    });
    return emailErr == null && passErr == null;
  }

  void _handleLogin(AppLocalizations l10n) {
    if (!_validate(l10n)) return;
    context.read<AuthCubit>().loginAsProvider(
          _emailController.text.trim(),
          _passController.text,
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
      },
      builder: (context, state) {
        final localeCubit = context.read<LocaleCubit>();
        return Scaffold(
          appBar: AppBar(
            title: Text(l10n.providerLogin),
            actions: [
              IconButton(
                icon: Icon(
                  theme.brightness == Brightness.dark
                      ? Icons.light_mode_rounded
                      : Icons.dark_mode_rounded,
                ),
                onPressed: () => context.read<ThemeCubit>().toggleTheme(
                      theme.brightness == Brightness.light,
                    ),
              ),
              IconButton(
                icon: const Icon(Icons.language_rounded),
                onPressed: () => localeCubit.changeLocale(
                      localeCubit.state.languageCode == 'ar' ? 'en' : 'ar',
                    ),
              ),
            ],
          ),
          body: SingleChildScrollView(
            padding: const EdgeInsets.all(24.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(l10n.welcomeDoctor,
                    style: theme.textTheme.displayMedium),
                const SizedBox(height: 8),
                Text(
                  l10n.signInProviderPortal,
                  style: theme.textTheme.bodyLarge?.copyWith(
                    color: theme.textTheme.labelSmall?.color,
                  ),
                ),
                const SizedBox(height: 32),
                JurahTextField(
                  label: l10n.email,
                  controller: _emailController,
                  hint: l10n.enterWorkEmail,
                  keyboardType: TextInputType.emailAddress,
                  isRequired: true,
                  errorText: _emailError,
                  onChanged: (_) => setState(() => _emailError = null),
                ),
                const SizedBox(height: 20),
                JurahTextField(
                  label: l10n.password,
                  controller: _passController,
                  hint: l10n.enterPassword,
                  obscureText: true,
                  isRequired: true,
                  errorText: _passwordError,
                  onChanged: (_) => setState(() => _passwordError = null),
                ),
                const SizedBox(height: 40),
                JurahButton(
                  text: l10n.login,
                  isLoading: state.isLoading,
                  onPressed:
                      state.isLoading ? null : () => _handleLogin(l10n),
                  type: ButtonType.secondary,
                ),
                const SizedBox(height: 16),
                Center(
                  child: GestureDetector(
                    onTap: () => context.push('/forgot_password'),
                    child: Text(
                      l10n.forgotPassword,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: theme.colorScheme.secondary,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 24),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(l10n.dontHaveProviderAccount,
                        style: theme.textTheme.bodyMedium),
                    GestureDetector(
                      onTap: () => context.push('/provider/register'),
                      child: Text(
                        l10n.registerHere,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: theme.colorScheme.secondary,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
