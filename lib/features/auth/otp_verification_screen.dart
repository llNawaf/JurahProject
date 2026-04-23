import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../blocs/auth/auth_cubit.dart';
import '../../../core/localization/l10n/generated/app_localizations.dart';
import '../../../core/utils/app_error_mapper.dart';
import '../../../services/auth_service.dart';
import '../../../widgets/jurah_button.dart';

/// Carries all data needed to complete profile creation after OTP is verified.
class OtpRegistrationArgs {
  final String email;
  final String role; // 'patient' | 'provider' | 'caregiver'
  final String fullName;
  final DateTime? dateOfBirth;
  final String? licenseNumber;

  const OtpRegistrationArgs({
    required this.email,
    required this.role,
    required this.fullName,
    this.dateOfBirth,
    this.licenseNumber,
  });
}

class OtpVerificationScreen extends StatefulWidget {
  final OtpRegistrationArgs args;

  const OtpVerificationScreen({super.key, required this.args});

  @override
  State<OtpVerificationScreen> createState() => _OtpVerificationScreenState();
}

class _OtpVerificationScreenState extends State<OtpVerificationScreen> {
  final _otpController = TextEditingController();
  bool _resending = false;
  String? _resendMessage;

  @override
  void dispose() {
    _otpController.dispose();
    super.dispose();
  }

  void _verify() {
    final otp = _otpController.text.trim();
    if (otp.length != 6) return;

    context.read<AuthCubit>().verifyAndCompleteRegistration(
          email: widget.args.email,
          otp: otp,
          role: widget.args.role,
          fullName: widget.args.fullName,
          dateOfBirth: widget.args.dateOfBirth,
          licenseNumber: widget.args.licenseNumber,
        );
  }

  Future<void> _resend() async {
    final l10n = AppLocalizations.of(context)!;
    setState(() {
      _resending = true;
      _resendMessage = null;
    });
    try {
      await context.read<AuthService>().resendSignUpOtp(widget.args.email);
      if (mounted) {
        setState(() {
          _resendMessage = l10n.otpResendSuccess(widget.args.email);
          _resending = false;
        });
      }
    } on AuthException catch (e) {
      if (mounted) {
        setState(() {
          _resendMessage = e.message;
          _resending = false;
        });
      }
    } catch (_) {
      if (mounted) {
        setState(() {
          _resendMessage = l10n.otpResendFailed;
          _resending = false;
        });
      }
    }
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
        // On successful verification the router redirect fires automatically
        // when state.user becomes non-null.
      },
      builder: (context, state) {
        return Scaffold(
          appBar: AppBar(
            title: Text(l10n.otpVerifyEmailTitle),
            automaticallyImplyLeading: true,
          ),
          body: SingleChildScrollView(
            padding: const EdgeInsets.all(24.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const SizedBox(height: 16),
                Icon(
                  Icons.mark_email_read_outlined,
                  size: 64,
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
                  l10n.otpSentCodeTo,
                  style: theme.textTheme.bodyLarge?.copyWith(
                    color: theme.colorScheme.onSurface.withValues(alpha: 0.6),
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 4),
                Text(
                  widget.args.email,
                  style: theme.textTheme.bodyLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: theme.colorScheme.primary,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 40),

                // 6-digit OTP input
                TextField(
                  controller: _otpController,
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
                      color: theme.colorScheme.onSurface.withValues(alpha: 0.2),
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
                        color: theme.colorScheme.onSurface.withValues(alpha: 0.1),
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
                      vertical: 20,
                      horizontal: 16,
                    ),
                  ),
                  onChanged: (_) => setState(() {}),
                ),
                const SizedBox(height: 32),

                JurahButton(
                  text: l10n.verifyAndContinue,
                  isLoading: state.isLoading,
                  onPressed: (_otpController.text.trim().length == 6 &&
                          !state.isLoading)
                      ? _verify
                      : null,
                ),
                const SizedBox(height: 24),

                // Resend row
                if (_resending)
                  const Center(
                    child: SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    ),
                  )
                else if (_resendMessage != null)
                  Text(
                    _resendMessage!,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: _resendMessage!.contains(widget.args.email) ||
                              _resendMessage!.contains('sent') ||
                              _resendMessage!.contains('أرسلنا') ||
                              _resendMessage!.contains('تم')
                          ? Colors.green
                          : theme.colorScheme.error,
                    ),
                    textAlign: TextAlign.center,
                  )
                else
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        l10n.otpDidntReceive,
                        style: theme.textTheme.bodyMedium,
                      ),
                      GestureDetector(
                        onTap: _resend,
                        child: Text(
                          l10n.otpResend,
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: theme.colorScheme.primary,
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
