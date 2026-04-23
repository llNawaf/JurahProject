import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../blocs/auth/auth_cubit.dart';
import '../../../core/localization/l10n/generated/app_localizations.dart';
import '../../../core/utils/app_error_mapper.dart';
import '../../../widgets/jurah_button.dart';
import '../../../widgets/jurah_text_field.dart';

class ForgotPasswordScreen extends StatefulWidget {
  const ForgotPasswordScreen({super.key});

  @override
  State<ForgotPasswordScreen> createState() => _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends State<ForgotPasswordScreen> {
  final _emailController = TextEditingController();
  final _codeController = TextEditingController();

  @override
  void dispose() {
    _emailController.dispose();
    _codeController.dispose();
    super.dispose();
  }

  void _sendCode() {
    final email = _emailController.text.trim();
    if (email.isEmpty) return;
    context.read<AuthCubit>().sendPasswordReset(email);
  }

  void _verifyCode() {
    final email = _emailController.text.trim();
    final code = _codeController.text.trim();
    if (code.length != 6) return;
    context.read<AuthCubit>().verifyPasswordResetCode(email, code);
  }

  void _useOtherEmail(BuildContext context) {
    _codeController.clear();
    context.read<AuthCubit>().clearPasswordResetSent();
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
        // When passwordRecoveryPending becomes true the router fires
        // automatically and redirects to /reset_password — no manual push needed.
      },
      builder: (context, state) {
        if (state.passwordResetSent) {
          return _buildCodeEntry(context, theme, l10n, state);
        }
        return _buildEmailEntry(context, theme, l10n, state);
      },
    );
  }

  // ── Step 1: email entry ───────────────────────────────────────

  Widget _buildEmailEntry(
    BuildContext context,
    ThemeData theme,
    AppLocalizations l10n,
    AuthState state,
  ) {
    return Scaffold(
      appBar: AppBar(title: Text(l10n.forgotPassword)),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(l10n.resetYourPassword,
                style: theme.textTheme.displayMedium),
            const SizedBox(height: 8),
            Text(
              l10n.registeredEmailHint,
              style: theme.textTheme.bodyLarge?.copyWith(
                color: theme.textTheme.labelSmall?.color,
              ),
            ),
            const SizedBox(height: 32),
            JurahTextField(
              label: l10n.enterRegisteredEmail,
              controller: _emailController,
              hint: l10n.enterRegisteredEmail,
              keyboardType: TextInputType.emailAddress,
            ),
            const SizedBox(height: 32),
            JurahButton(
              text: l10n.sendResetLink,
              isLoading: state.isLoading,
              onPressed: state.isLoading ? null : _sendCode,
            ),
          ],
        ),
      ),
    );
  }

  // ── Step 2: code entry ────────────────────────────────────────

  Widget _buildCodeEntry(
    BuildContext context,
    ThemeData theme,
    AppLocalizations l10n,
    AuthState state,
  ) {
    final email = _emailController.text.trim();
    return Scaffold(
      appBar: AppBar(title: Text(l10n.forgotPassword)),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const SizedBox(height: 8),
            Icon(
              Icons.mark_email_read_outlined,
              size: 56,
              color: theme.colorScheme.primary,
            ),
            const SizedBox(height: 24),
            Text(
              l10n.checkYourEmail,
              style: theme.textTheme.displaySmall
                  ?.copyWith(fontWeight: FontWeight.bold),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 12),
            Text(
              l10n.resetLinkSentDesc(email),
              style: theme.textTheme.bodyLarge?.copyWith(
                color: theme.colorScheme.onSurface.withValues(alpha: 0.7),
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 40),

            // 6-digit code input
            TextField(
              controller: _codeController,
              keyboardType: TextInputType.number,
              textAlign: TextAlign.center,
              maxLength: 6,
              style: theme.textTheme.displaySmall?.copyWith(
                letterSpacing: 12,
                fontWeight: FontWeight.bold,
              ),
              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              decoration: InputDecoration(
                counterText: '',
                hintText: '······',
                hintStyle: theme.textTheme.displaySmall?.copyWith(
                  letterSpacing: 12,
                  color:
                      theme.colorScheme.onSurface.withValues(alpha: 0.2),
                ),
                filled: true,
                fillColor: theme.cardTheme.color,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(16),
                  borderSide: BorderSide.none,
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(16),
                  borderSide: BorderSide(
                    color:
                        theme.colorScheme.onSurface.withValues(alpha: 0.1),
                  ),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(16),
                  borderSide: BorderSide(
                    color: theme.colorScheme.primary,
                    width: 2,
                  ),
                ),
                contentPadding: const EdgeInsets.symmetric(
                    vertical: 20, horizontal: 16),
              ),
              onChanged: (_) => setState(() {}),
            ),
            const SizedBox(height: 32),

            JurahButton(
              text: l10n.verifyAndContinue,
              isLoading: state.isLoading,
              onPressed:
                  (_codeController.text.trim().length == 6 && !state.isLoading)
                      ? _verifyCode
                      : null,
            ),
            const SizedBox(height: 20),

            // Use a different email
            Center(
              child: GestureDetector(
                onTap: state.isLoading ? null : () => _useOtherEmail(context),
                child: Text(
                  l10n.useDifferentEmail,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: theme.colorScheme.primary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
