import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../core/localization/l10n/generated/app_localizations.dart';
import '../../../blocs/auth/auth_cubit.dart';
import '../../../blocs/locale/locale_cubit.dart';
import '../../../blocs/theme/theme_cubit.dart';
import '../../shared/delete_account_sheet.dart';

class PatientSettingsScreen extends StatelessWidget {
  const PatientSettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    final l10n = AppLocalizations.of(context)!;
    final localeCubit = context.watch<LocaleCubit>();
    final themeCubit = context.watch<ThemeCubit>();
    final isDark = themeCubit.state == ThemeMode.dark;
    final user = context.watch<AuthCubit>().state.user;

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.settings),
      ),
      body: ListView(
        padding: const EdgeInsets.all(24.0),
        children: [
          Row(
            children: [
              CircleAvatar(
                radius: 32,
                backgroundColor: theme.colorScheme.primary.withValues(alpha: 0.1),
                child: Icon(Icons.person, size: 32, color: theme.colorScheme.primary),
              ),
              const SizedBox(width: 16),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(user?.fullName ?? '', style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold)),
                  const SizedBox(height: 4),
                  Text(user?.email ?? '', style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.onSurface.withValues(alpha: 0.6))),
                ],
              ),
            ],
          ),
          const SizedBox(height: 32),
          const SizedBox(height: 32),
          Text(l10n.account, style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold)),
          const SizedBox(height: 16),
          _buildSettingsTile(
            context,
            icon: Icons.person_outline_rounded,
            title: l10n.personalInfo,
            onTap: () => context.push('/patient/settings/personal_info'),
          ),
          if (user?.patientIdentifier?.isNotEmpty == true)
            _buildIdentifierTile(context, l10n, user!.patientIdentifier!),
          _buildSettingsTile(
            context,
            icon: Icons.security_rounded,
            title: l10n.securityPassword,
            onTap: () => context.push('/patient/settings/security'),
          ),
          _buildSettingsTile(
            context, 
            icon: Icons.notifications_none_rounded, 
            title: l10n.notifications,
            onTap: () => context.push('/patient/settings/notifications'),
          ),
          const SizedBox(height: 32),
          Text(l10n.appSettings, style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold)),
          const SizedBox(height: 16),
          _buildSettingsTile(
            context,
            icon: Icons.language_rounded,
            title: '${l10n.language} (${localeCubit.state.languageCode == 'ar' ? 'العربية' : 'English'})',
            showChevron: false,
            onTap: () {
              final newCode = localeCubit.state.languageCode == 'ar' ? 'en' : 'ar';
              localeCubit.changeLocale(newCode);
            },
          ),
          _buildSettingsTile(
            context,
            icon: isDark ? Icons.light_mode_outlined : Icons.dark_mode_outlined,
            title: l10n.theme,
            showChevron: false,
            onTap: () => themeCubit.toggleTheme(!isDark),
          ),
          _buildSettingsTile(
            context,
            icon: Icons.family_restroom_rounded,
            title: l10n.manageCaregiver,
            onTap: () => context.push('/patient/settings/manage_caregiver'),
          ),
          const SizedBox(height: 32),
          _buildSettingsTile(
            context,
            icon: Icons.help_outline_rounded,
            title: l10n.settingsHelp,
            onTap: () => context.push('/patient/settings/help'),
          ),
          _buildSettingsTile(
            context,
            icon: Icons.privacy_tip_outlined,
            title: l10n.settingsPrivacy,
            onTap: () => context.push('/patient/settings/privacy'),
          ),
          _buildSettingsTile(
            context,
            icon: Icons.description_outlined,
            title: l10n.settingsTerms,
            onTap: () => context.push('/patient/settings/terms'),
          ),
          const SizedBox(height: 32),
          _buildSettingsTile(
            context,
            icon: Icons.delete_forever_rounded,
            title: l10n.deleteAccount,
            iconColor: Colors.redAccent,
            textColor: Colors.redAccent,
            showChevron: false,
            onTap: () => showDeleteAccountSheet(context),
          ),
          _buildSettingsTile(
            context,
            icon: Icons.logout_rounded,
            title: l10n.signOut,
            iconColor: Colors.redAccent,
            textColor: Colors.redAccent,
            showChevron: false,
            onTap: () => context.read<AuthCubit>().logout(),
          ),
        ],
      ),
    );
  }

  Widget _buildIdentifierTile(
    BuildContext context,
    AppLocalizations l10n,
    String identifier,
  ) {
    final theme = Theme.of(context);
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: ListTile(
        leading: Icon(Icons.badge_outlined, color: theme.colorScheme.primary),
        title: Text(l10n.patientIdentifier,
            style: const TextStyle(fontWeight: FontWeight.w600)),
        subtitle: Text(identifier),
        trailing: Icon(Icons.copy_rounded,
            color: theme.colorScheme.onSurface.withValues(alpha: 0.5)),
        onTap: () {
          Clipboard.setData(ClipboardData(text: identifier));
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(l10n.patientIdCopied)),
          );
        },
      ),
    );
  }

  Widget _buildSettingsTile(
    BuildContext context, {
    required IconData icon,
    required String title,
    Color? iconColor,
    Color? textColor,
    bool showChevron = true,
    VoidCallback? onTap,
  }) {
    final theme = Theme.of(context);
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: ListTile(
        leading: Icon(icon, color: iconColor ?? theme.colorScheme.primary),
        title: Text(title, style: TextStyle(color: textColor, fontWeight: FontWeight.w600)),
        trailing: showChevron ? const Icon(Icons.chevron_right_rounded) : null,
        onTap: onTap,
      ),
    );
  }
}
