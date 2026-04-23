import 'package:flutter/material.dart';
import '../../core/localization/l10n/generated/app_localizations.dart';

class TermsScreen extends StatelessWidget {
  const TermsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n  = AppLocalizations.of(context)!;
    final isAr  = Localizations.localeOf(context).languageCode == 'ar';
    final sections = isAr ? _arSections : _enSections;

    return Scaffold(
      appBar: AppBar(title: Text(l10n.settingsTerms)),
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
    _TermsSection(
      'App Purpose',
      'Jurah is a medication adherence and health tracking application, It is designed to help patients manage their medication schedules and health readings under the guidance of a healthcare provider.',
    ),
    _TermsSection(
      'Acceptable Use',
      'You agree to use this app only for lawful and intended purposes. You must not misuse, reverse-engineer, or attempt to access data that does not belong to you.',
    ),
    _TermsSection(
      'User Responsibility',
      'You are responsible for the accuracy of the health and medication data you enter. Incorrect entries may affect the quality of the adherence summaries seen by your provider.',
    ),
    _TermsSection(
      'Not a Substitute for Medical Advice',
      'Jurah is not a medical device and does not provide medical diagnoses or treatment recommendations. Always consult a qualified healthcare professional for medical decisions. In emergencies, contact emergency services immediately.',
    ),
    _TermsSection(
      'Limitation of Liability',
      'The app is provided as-is. We are not liable for any health outcomes, missed doses, or inaccurate data resulting from use or misuse of the app.',
    ),
    _TermsSection(
      'Updates to These Terms',
      'These terms may be updated from time to time. Continued use of the app after changes are published constitutes your acceptance of the revised terms.',
    ),
  ];

  static const _arSections = [
    _TermsSection(
      'غرض التطبيق',
      'جرعة هو تطبيق لتتبع الالتزام بالأدوية والمؤشرات الصحية. صُمِّم لمساعدة المرضى على إدارة مواعيد أدويتهم وقراءاتهم الصحية تحت إشراف مقدم رعاية صحية.',
    ),
    _TermsSection(
      'الاستخدام المقبول',
      'توافق على استخدام هذا التطبيق للأغراض القانونية والمقصودة فقط. يُحظر إساءة الاستخدام أو الهندسة العكسية أو محاولة الوصول إلى بيانات لا تخصك.',
    ),
    _TermsSection(
      'مسؤولية المستخدم',
      'أنت مسؤول عن دقة البيانات الصحية وبيانات الأدوية التي تُدخلها. قد تؤثر الإدخالات غير الصحيحة على جودة ملخصات الالتزام التي يراها مقدم رعايتك.',
    ),
    _TermsSection(
      'ليس بديلاً عن المشورة الطبية',
      'جرعة ليس جهازاً طبياً ولا يقدم تشخيصات طبية أو توصيات علاجية. استشر دائماً متخصصاً صحياً مؤهلاً للقرارات الطبية. في حالات الطوارئ، اتصل بخدمات الطوارئ فوراً.',
    ),
    _TermsSection(
      'حدود المسؤولية',
      'يُقدَّم التطبيق كما هو. لسنا مسؤولين عن أي نتائج صحية أو جرعات فائتة أو بيانات غير دقيقة ناتجة عن استخدام التطبيق أو إساءة استخدامه.',
    ),
    _TermsSection(
      'تحديثات هذه الشروط',
      'قد يتم تحديث هذه الشروط من وقت لآخر. استمرارك في استخدام التطبيق بعد نشر التغييرات يُعدّ قبولاً منك للشروط المعدَّلة.',
    ),
  ];
}

class _TermsSection {
  final String title;
  final String body;
  const _TermsSection(this.title, this.body);
}
