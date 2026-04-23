import 'package:flutter/material.dart';
import '../../core/localization/l10n/generated/app_localizations.dart';

class HelpScreen extends StatelessWidget {
  final bool isPatient;
  const HelpScreen({super.key, required this.isPatient});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n  = AppLocalizations.of(context)!;
    final isAr  = Localizations.localeOf(context).languageCode == 'ar';
    final sections = isPatient
        ? _patientSections(isAr)
        : _providerSections(isAr);

    return Scaffold(
      appBar: AppBar(title: Text(l10n.settingsHelp)),
      body: ListView.builder(
        padding: const EdgeInsets.all(24),
        itemCount: sections.length,
        itemBuilder: (context, i) {
          final s = sections[i];
          return Padding(
            padding: const EdgeInsets.only(bottom: 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(s.title,
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: theme.colorScheme.primary,
                    )),
                const SizedBox(height: 8),
                ...s.items.map((item) => Padding(
                      padding: const EdgeInsets.only(bottom: 6),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('• ',
                              style: theme.textTheme.bodyMedium?.copyWith(
                                  color: theme.colorScheme.primary)),
                          Expanded(
                            child: Text(item,
                                style: theme.textTheme.bodyMedium?.copyWith(
                                  color: theme.colorScheme.onSurface
                                      .withValues(alpha: 0.75),
                                )),
                          ),
                        ],
                      ),
                    )),
              ],
            ),
          );
        },
      ),
    );
  }

  // ── Patient content ─────────────────────────────────────────────

  static List<_HelpSection> _patientSections(bool ar) => ar
      ? [
          const _HelpSection('إضافة دواء', [
            'من الصفحة الرئيسية، اتصل بمقدم الرعاية الخاص بك لإضافة خطة دواء.',
            'ستظهر الجرعات اليومية تلقائياً في جدول اليوم.',
          ]),
          const _HelpSection('تحديد حالة الجرعة', [
            'اضغط على "تم أخذها" إذا تناولت الدواء.',
            'اضغط على "تخطي" وأدخل السبب إذا لم تتناوله.',
            'اضغط على "فائتة" إذا فات وقت الجرعة.',
            'يمكنك تغيير الحالة في نفس اليوم باستخدام زر "تغيير".',
          ]),
          const _HelpSection('عرض التقارير', [
            'افتح تبويب التقرير لرؤية ملخص الالتزام الأسبوعي.',
            'يمكن تصفية التقرير حسب خطة الدواء.',
          ]),
          const _HelpSection('تسجيل القراءات الصحية', [
            'افتح تبويب الصحة لتسجيل قراءات السكر أو الوزن.',
            'يمكنك تحديد موعد القياس القادم للحصول على تذكير.',
          ]),
          const _HelpSection('الإشعارات', [
            'يتم إرسال تذكير 30 دقيقة قبل موعد الجرعة.',
            'يتم إرسال تذكير ساعة قبل المواعيد.',
            'يمكن التحكم في الإشعارات من الإعدادات ← الإشعارات.',
          ]),
          const _HelpSection('أسئلة شائعة', [
            'هل يمكنني ربط أكثر من مقدم رعاية؟ — حالياً يدعم التطبيق مقدم رعاية واحداً.',
            'كيف أربط مقدم رعاية؟ — من الإعدادات ← إدارة مقدم الرعاية.',
            'هل بياناتي خاصة؟ — نعم، لا يُشاركها أحد سوى مقدم الرعاية المرتبط.',
          ]),
        ]
      : [
          const _HelpSection('Adding Medication', [
            'Contact your provider to add a medication plan.',
            'Daily doses will appear automatically in your Today\'s Schedule.',
          ]),
          const _HelpSection('Marking a Dose', [
            'Tap "Taken" when you take your medication.',
            'Tap "Skipped" and provide a reason if you don\'t take it.',
            'Tap "Missed" if the dose time has passed.',
            'Use the "Change" button on the same day to correct a status.',
          ]),
          const _HelpSection('Viewing Reports', [
            'Open the Report tab to see your weekly adherence summary.',
            'You can filter the report by medication plan.',
          ]),
          const _HelpSection('Health Records', [
            'Open the Health tab to log blood sugar or weight readings.',
            'Set a next measurement date to receive a reminder.',
          ]),
          const _HelpSection('Notifications', [
            'You receive a reminder 30 minutes before each dose.',
            'You receive a reminder 1 hour before appointments.',
            'Manage notifications in Settings → Notifications.',
          ]),
          const _HelpSection('FAQ', [
            'Can I link more than one caregiver? — Currently one caregiver is supported.',
            'How do I link a caregiver? — Go to Settings → Manage Caregiver.',
            'Is my data private? — Yes, only your linked provider can view it.',
          ]),
        ];

  // ── Provider content ────────────────────────────────────────────

  static List<_HelpSection> _providerSections(bool ar) => ar
      ? [
          const _HelpSection('ربط مريض', [
            'من تبويب المرضى، اضغط "إضافة مريض".',
            'أدخل معرّف المريض الرقمي لربطه بحسابك.',
          ]),
          const _HelpSection('عرض الالتزام', [
            'اضغط على بطاقة المريض لفتح تفاصيله.',
            'يمكنك رؤية ملخص الالتزام الأسبوعي وسجل الجرعات.',
            'استخدم القائمة المنسدلة لتصفية البيانات حسب خطة الدواء.',
          ]),
          const _HelpSection('مراجعة الجرعات الفائتة والمتخطاة', [
            'تبويب التنبيهات يُظهر المرضى الذين تخطوا 3 جرعات أو أكثر اليوم.',
            'اضغط على التنبيه لرؤية تفاصيل كل جرعة متخطاة مع السبب.',
          ]),
          const _HelpSection('إدارة المواعيد', [
            'من تبويب المواعيد، اضغط "إضافة موعد" لجدولة موعد.',
            'يمكنك تعديل أو حذف المواعيد المجدولة.',
            'ستصلك تذكيرات بالمواعيد قبل ساعة.',
          ]),
          const _HelpSection('أسئلة شائعة', [
            'هل يمكن ربط عدة مرضى؟ — نعم، يمكنك ربط عدد غير محدود من المرضى.',
            'هل يرى المريض بياناتك؟ — لا، الرؤية في اتجاه واحد فقط.',
            'كيف أضيف دواءً لمريض؟ — من صفحة تفاصيل المريض ← إضافة دواء.',
          ]),
        ]
      : [
          const _HelpSection('Linking a Patient', [
            'From the Patients tab, tap "Add Patient".',
            'Enter the patient\'s numeric ID to link them to your account.',
          ]),
          const _HelpSection('Viewing Adherence', [
            'Tap a patient card to open their details.',
            'View weekly adherence summary and dose history.',
            'Use the dropdown to filter by medication plan.',
          ]),
          const _HelpSection('Reviewing Missed/Skipped Doses', [
            'The Alerts tab shows patients with 3+ skipped doses today.',
            'Tap an alert to see each skipped dose with its reason.',
          ]),
          const _HelpSection('Managing Appointments', [
            'From the Appointments tab, tap "Add Appointment" to schedule.',
            'You can edit or delete scheduled appointments.',
            'You receive reminders 1 hour before appointments.',
          ]),
          const _HelpSection('FAQ', [
            'Can I link multiple patients? — Yes, unlimited patients are supported.',
            'Can patients see my data? — No, access is one-directional.',
            'How do I add medication for a patient? — Patient details → Add Medication.',
          ]),
        ];
}

class _HelpSection {
  final String title;
  final List<String> items;
  const _HelpSection(this.title, this.items);
}
