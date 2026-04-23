import 'package:flutter/material.dart';
import '../../core/localization/l10n/generated/app_localizations.dart';

class PrivacyPolicyScreen extends StatelessWidget {
  const PrivacyPolicyScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n  = AppLocalizations.of(context)!;
    final isAr  = Localizations.localeOf(context).languageCode == 'ar';
    final sections = isAr ? _arSections : _enSections;

    return Scaffold(
      appBar: AppBar(title: Text(l10n.settingsPrivacy)),
      body: ListView.builder(
        padding: const EdgeInsets.all(24),
        itemCount: sections.length,
        itemBuilder: (context, i) {
          final s = sections[i];
          return Padding(
            padding: const EdgeInsets.only(bottom: 20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(s.title,
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: theme.colorScheme.primary,
                    )),
                const SizedBox(height: 6),
                Text(s.body,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: theme.colorScheme.onSurface.withValues(alpha: 0.75),
                      height: 1.55,
                    )),
              ],
            ),
          );
        },
      ),
    );
  }

  static const _enSections = [
    _PolicySection(
      'What Data We Collect',
      'We collect your name, email address, medication schedules, dose history, health readings (blood sugar, weight), and appointment records you voluntarily enter into the app.',
    ),
    _PolicySection(
      'Why It Is Used',
      'Your data is used solely to provide medication adherence tracking, health monitoring, and care coordination between you and your healthcare provider.',
    ),
    _PolicySection(
      'Who Can Access It',
      'Your data is visible only to you and any provider or caregiver you explicitly link to your account. We do not sell or share your data with third parties.',
    ),
    _PolicySection(
      'How It Is Protected',
      'All data is stored in a secure cloud database with row-level access control. Communication is encrypted in transit using TLS. Only authenticated users can access their own records.',
    ),
    _PolicySection(
      'Your Rights',
      'You may request deletion of your account and associated data at any time by contacting support. You can unlink a caregiver or provider at any time through the app settings.',
    ),
  ];

  static const _arSections = [
    _PolicySection(
      'البيانات التي نجمعها',
      'نجمع اسمك وبريدك الإلكتروني وجداول الأدوية وسجل الجرعات والقراءات الصحية (سكر الدم والوزن) وسجلات المواعيد التي تُدخلها طوعاً في التطبيق.',
    ),
    _PolicySection(
      'سبب استخدامها',
      'تُستخدم بياناتك فقط لتقديم خدمات تتبع الالتزام بالأدوية ومراقبة الصحة وتنسيق الرعاية بينك وبين مقدم الرعاية الصحية الخاص بك.',
    ),
    _PolicySection(
      'من يمكنه الوصول إليها',
      'بياناتك مرئية فقط لك ولأي مقدم رعاية أو مسؤول رعاية تقوم بربطه بحسابك صراحةً. لا نبيع بياناتك ولا نشاركها مع أطراف ثالثة.',
    ),
    _PolicySection(
      'كيف يتم حمايتها',
      'يتم تخزين جميع البيانات في قاعدة بيانات سحابية آمنة مع التحكم في الوصول على مستوى الصف. تشفير الاتصالات أثناء النقل باستخدام TLS. فقط المستخدمون المعتمدون يمكنهم الوصول إلى سجلاتهم الخاصة.',
    ),
    _PolicySection(
      'حقوقك',
      'يمكنك طلب حذف حسابك والبيانات المرتبطة به في أي وقت عن طريق التواصل مع الدعم. يمكنك إلغاء ربط مقدم رعاية أو طبيب في أي وقت من خلال إعدادات التطبيق.',
    ),
  ];
}

class _PolicySection {
  final String title;
  final String body;
  const _PolicySection(this.title, this.body);
}
