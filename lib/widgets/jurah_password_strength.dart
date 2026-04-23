import 'package:flutter/material.dart';
import '../core/localization/l10n/generated/app_localizations.dart';

enum PasswordStrength { none, weak, medium, strong }

class JurahPasswordStrengthIndicator extends StatelessWidget {
  final String password;

  const JurahPasswordStrengthIndicator({
    super.key,
    required this.password,
  });

  PasswordStrength get _strength {
    if (password.isEmpty) return PasswordStrength.none;

    int score = 0;
    if (password.length >= 8) score++;
    if (RegExp(r'[A-Z]').hasMatch(password) &&
        RegExp(r'[a-z]').hasMatch(password)) {
      score++;
    }
    if (RegExp(r'[0-9]').hasMatch(password)) score++;
    if (RegExp(r'[!@#\$&*~]').hasMatch(password)) score++;

    if (score <= 1) return PasswordStrength.weak;
    if (score == 2 || score == 3) return PasswordStrength.medium;
    return PasswordStrength.strong;
  }

  Color _getColor(PasswordStrength strength, BuildContext context) {
    switch (strength) {
      case PasswordStrength.none:
        return Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.1);
      case PasswordStrength.weak:
        return Theme.of(context).colorScheme.error;
      case PasswordStrength.medium:
        return Colors.orange;
      case PasswordStrength.strong:
        return const Color(0xFF4CAF50);
    }
  }

  String _getLabel(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    switch (_strength) {
      case PasswordStrength.none:
        return '';
      case PasswordStrength.weak:
        return l10n.pwStrengthWeak;
      case PasswordStrength.medium:
        return l10n.pwStrengthMedium;
      case PasswordStrength.strong:
        return l10n.pwStrengthStrong;
    }
  }

  @override
  Widget build(BuildContext context) {
    if (password.isEmpty) return const SizedBox.shrink();

    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context)!;
    final strength = _strength;
    final color = _getColor(strength, context);

    int activeSegments;
    switch (strength) {
      case PasswordStrength.none:
        activeSegments = 0;
        break;
      case PasswordStrength.weak:
        activeSegments = 1;
        break;
      case PasswordStrength.medium:
        activeSegments = 2;
        break;
      case PasswordStrength.strong:
        activeSegments = 3;
        break;
    }

    return Padding(
      padding: const EdgeInsets.only(top: 8.0, bottom: 16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: List.generate(3, (index) {
              return Expanded(
                child: Container(
                  height: 4,
                  margin: EdgeInsets.only(right: index < 2 ? 8.0 : 0),
                  decoration: BoxDecoration(
                    color: index < activeSegments
                        ? color
                        : theme.colorScheme.onSurface.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              );
            }),
          ),
          const SizedBox(height: 6),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                _getLabel(context),
                style: theme.textTheme.labelSmall?.copyWith(
                  color: color,
                  fontWeight: FontWeight.w600,
                ),
              ),
              if (strength != PasswordStrength.strong)
                Text(
                  l10n.pwStrengthHint,
                  style: theme.textTheme.labelSmall?.copyWith(
                    color:
                        theme.colorScheme.onSurface.withValues(alpha: 0.5),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}
