import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../../../core/localization/l10n/generated/app_localizations.dart';
import '../../../widgets/jurah_button.dart';
import '../../../blocs/auth/auth_cubit.dart';
import '../../../blocs/locale/locale_cubit.dart';
import '../../../blocs/theme/theme_cubit.dart';
import '../../patient/settings/patient_security_screen.dart';
import '../../shared/delete_account_sheet.dart';

class ProviderProfileScreen extends StatelessWidget {
  const ProviderProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context)!;
    final user = context.watch<AuthCubit>().state.user;
    final localeCubit = context.watch<LocaleCubit>();
    final isArabic = localeCubit.state.languageCode == 'ar';

    return Scaffold(
      appBar: AppBar(title: Text(l10n.provProfileSettings)),
      body: ListView(
        padding: const EdgeInsets.all(24.0),
        children: [
          CircleAvatar(
            radius: 50,
            backgroundColor: theme.colorScheme.primary.withValues(alpha: 0.1),
            child: Icon(Icons.medical_services_rounded,
                size: 50, color: theme.colorScheme.primary),
          ),
          const SizedBox(height: 16),
          Text(
            user?.fullName ?? '',
            style: theme.textTheme.displayMedium,
            textAlign: TextAlign.center,
          ),
          Text(
            user?.email ?? '',
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onSurface.withValues(alpha: 0.55),
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 40),

          // ── Account ───────────────────────────────────────────
          ListTile(
            leading: const Icon(Icons.person_outline_rounded),
            title: Text(l10n.personalInfo),
            trailing: const Icon(Icons.chevron_right_rounded),
            onTap: () => context.push('/provider/profile/personal_info'),
          ),
          const Divider(),
          ListTile(
            leading: const Icon(Icons.security_rounded),
            title: Text(l10n.provPrivacySecurity),
            trailing: const Icon(Icons.chevron_right_rounded),
            onTap: () {
              Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) => BlocProvider.value(
                    value: context.read<AuthCubit>(),
                    child: const PatientSecurityScreen(),
                  ),
                ),
              );
            },
          ),
          const Divider(),

          // ── App ───────────────────────────────────────────────
          ListTile(
            leading: const Icon(Icons.language_rounded),
            title: Text('${l10n.language} (${isArabic ? 'العربية' : 'English'})'),
            onTap: () {
              localeCubit.changeLocale(isArabic ? 'en' : 'ar');
            },
          ),
          const Divider(),
          SwitchListTile(
            title: Text(l10n.provDarkMode),
            value: theme.brightness == Brightness.dark,
            onChanged: (val) => context.read<ThemeCubit>().toggleTheme(val),
            secondary: const Icon(Icons.brightness_6_rounded),
          ),
          const Divider(),

          // ── Support ───────────────────────────────────────────
          ListTile(
            leading: const Icon(Icons.help_outline_rounded),
            title: Text(l10n.settingsHelp),
            trailing: const Icon(Icons.chevron_right_rounded),
            onTap: () => context.push('/provider/profile/help'),
          ),
          ListTile(
            leading: const Icon(Icons.privacy_tip_outlined),
            title: Text(l10n.settingsPrivacy),
            trailing: const Icon(Icons.chevron_right_rounded),
            onTap: () => context.push('/provider/profile/privacy'),
          ),
          ListTile(
            leading: const Icon(Icons.description_outlined),
            title: Text(l10n.settingsTerms),
            trailing: const Icon(Icons.chevron_right_rounded),
            onTap: () => context.push('/provider/profile/terms'),
          ),
          const SizedBox(height: 40),

          ListTile(
            leading: const Icon(Icons.delete_forever_rounded, color: Colors.redAccent),
            title: Text(l10n.deleteAccount,
                style: const TextStyle(color: Colors.redAccent, fontWeight: FontWeight.w600)),
            onTap: () => showDeleteAccountSheet(context),
          ),
          const SizedBox(height: 12),

          JurahButton(
            text: l10n.provLogout,
            type: ButtonType.outline,
            onPressed: () => context.read<AuthCubit>().logout(),
          ),
        ],
      ),
    );
  }
}
