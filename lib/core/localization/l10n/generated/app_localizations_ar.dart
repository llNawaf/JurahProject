// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Arabic (`ar`).
class AppLocalizationsAr extends AppLocalizations {
  AppLocalizationsAr([String locale = 'ar']) : super(locale);

  @override
  String get appTitle => 'جرعة';

  @override
  String get chooseRole => 'اختر دورك';

  @override
  String get iAmPatient => 'أنا مريض';

  @override
  String get iAmProvider => 'أنا مقدم رعاية صحية';

  @override
  String get login => 'تسجيل الدخول';

  @override
  String get createAccount => 'إنشاء حساب';

  @override
  String get fullName => 'الاسم الكامل';

  @override
  String get phoneOrEmail => 'رقم الهاتف أو البريد الإلكتروني';

  @override
  String get password => 'كلمة المرور';

  @override
  String get underReviewDesc => 'حسابك قيد المراجعة للتحقق.';

  @override
  String get rejectedDesc => 'لم تتم الموافقة على التحقق الخاص بك.';

  @override
  String get patientHome => 'الرئيسية للمريض';

  @override
  String get providerDashboard => 'لوحة مقدم الرعاية';

  @override
  String get multiRoleTitle => 'اختر كيف تريد المتابعة';

  @override
  String get useAsPatient => 'متابعة كمريض';

  @override
  String get useAsProvider => 'متابعة كمقدم رعاية صحية';

  @override
  String get settings => 'الإعدادات';

  @override
  String get language => 'اللغة';

  @override
  String get theme => 'المظهر';

  @override
  String get lightTheme => 'فاتح';

  @override
  String get darkTheme => 'داكن';

  @override
  String get account => 'الحساب';

  @override
  String get personalInfo => 'المعلومات الشخصية';

  @override
  String get patientIdentifier => 'معرّف المريض';

  @override
  String get patientIdCopied => 'تم نسخ معرّف المريض';

  @override
  String get securityPassword => 'الأمان وكلمة المرور';

  @override
  String get notifications => 'الإشعارات';

  @override
  String get appSettings => 'إعدادات التطبيق';

  @override
  String get signOut => 'تسجيل الخروج';

  @override
  String get manageCaregiver => 'إدارة مقدم الرعاية';

  @override
  String get caregiverConnection => 'اتصال مقدم الرعاية';

  @override
  String get caregiverConnectionDesc =>
      'قم بربط فرد من العائلة أو مقدم رعاية بحسابك حتى يتمكنوا من مراقبة التزامك بالأدوية وتقدمك الصحي.';

  @override
  String get noCaregiverLinked => 'لم يتم ربط مقدم رعاية';

  @override
  String get generateInviteCode => 'إنشاء رمز دعوة';

  @override
  String get waitingForConnection => 'في انتظار الاتصال...';

  @override
  String get shareCodeDesc =>
      'شارك هذا الرمز مع مقدم الرعاية الخاص بك. يجب عليهم إدخاله في تطبيق جرعة الخاص بهم.';

  @override
  String get caregiverLinked => 'تم ربط مقدم الرعاية';

  @override
  String get primaryCaregiver => 'مقدم الرعاية الأساسي';

  @override
  String get removeCaregiver => 'إزالة مقدم الرعاية';

  @override
  String get codeCopied => 'تم نسخ الرمز إلى الحافظة';

  @override
  String get caregiverSettings => 'إعدادات مقدم الرعاية';

  @override
  String get patientMonitoring => 'مراقبة المريض';

  @override
  String get enterInviteCode => 'أدخل رمز الدعوة';

  @override
  String get connect => 'اتصال';

  @override
  String get invalidCode => 'رمز غير صالح';

  @override
  String get patientLinkedSuccessfully => 'تم ربط المريض بنجاح!';

  @override
  String get todaysDoses => 'جرعات اليوم';

  @override
  String get taken => 'تم أخذها';

  @override
  String get skipped => 'تم تخطيها';

  @override
  String get missed => 'فائتة';

  @override
  String get skippedReasons => 'أسباب التخطي';

  @override
  String get weeklyAdherence => 'الالتزام الأسبوعي';

  @override
  String get nextAppointment => 'الموعد القادم';

  @override
  String get weeklyReport => 'التقرير الأسبوعي';

  @override
  String get medicationLog => 'سجل الأدوية';

  @override
  String get adherence => 'الالتزام';

  @override
  String get monday => 'الإثنين';

  @override
  String get tuesday => 'الثلاثاء';

  @override
  String get wednesday => 'الأربعاء';

  @override
  String get thursday => 'الخميس';

  @override
  String get friday => 'الجمعة';

  @override
  String get saturday => 'السبت';

  @override
  String get sunday => 'الأحد';

  @override
  String get dosesLabel => 'جرعات';

  @override
  String get feedbackMessage =>
      '\"استمر في المسار الصحيح! التزامك ممتاز هذا الأسبوع.\"';

  @override
  String get feedbackExcellent =>
      'أحسنت! التزامك بالدواء ممتاز هذا الأسبوع. واصل هذا النظام المنتظم.';

  @override
  String get feedbackMedium =>
      'جهد جيد هذا الأسبوع. حاول الالتزام بمواعيد دوائك لتحسين معدل انتظامك.';

  @override
  String get feedbackLow =>
      'لقد فاتتك عدة جرعات هذا الأسبوع. تناول الدواء بانتظام أمر أساسي لصحتك — جرّب ضبط تذكيرات لمساعدتك على الالتزام.';

  @override
  String get goodMorning => 'صباح الخير،';

  @override
  String get todaysSchedule => 'جدول اليوم';

  @override
  String get markedAsTaken => 'تم التحديد كمأخوذة';

  @override
  String get markedAsSkipped => 'تم التحديد كمتخطاة';

  @override
  String get markedAsMissed => 'تم التحديد كفائتة';

  @override
  String get whySkippingDose => 'لماذا تتخطى هذه الجرعة؟';

  @override
  String get monitorTreatmentHelp => 'هذا يساعد طبيبك على مراقبة علاجك.';

  @override
  String get reasonFeltUnwell => 'شعرت بتوعك';

  @override
  String get reasonNoMed => 'الدواء غير متوفر';

  @override
  String get reasonDoctorAdvised => 'نصح الطبيب مؤقتاً';

  @override
  String get reasonNotNeeded => 'غير مطلوب الآن';

  @override
  String get reasonOther => 'أخرى';

  @override
  String get pleaseSpecify => 'يرجى التحديد';

  @override
  String get enterReasonHere => 'أدخل السبب هنا...';

  @override
  String get confirmSkip => 'تأكيد التخطي';

  @override
  String get healthOverview => 'نظرة عامة على الصحة';

  @override
  String get bloodSugar => 'سكر الدم';

  @override
  String get bloodPressure => 'ضغط الدم';

  @override
  String get weight => 'الوزن';

  @override
  String get temperature => 'درجة الحرارة';

  @override
  String get heartRate => 'معدل ضربات القلب';

  @override
  String get oxygenLevel => 'مستوى الأكسجين';

  @override
  String get mgdl => 'ملغ/ديسيلتر';

  @override
  String get mmhg => 'ملم زئبق';

  @override
  String get systolic => 'الانقباضي';

  @override
  String get diastolic => 'الانبساطي';

  @override
  String get kg => 'كغ';

  @override
  String get celsius => 'درجة مئوية';

  @override
  String get bpm => 'نبضة/دقيقة';

  @override
  String get percentage => '%';

  @override
  String get recordMeasurement => 'تسجيل القياس';

  @override
  String get historyTitle => 'السجل';

  @override
  String get myHealth => 'صحتي';

  @override
  String get recordVitals => 'تسجيل المؤشرات الحيوية';

  @override
  String get measurementValue => 'القيمة المقاسة';

  @override
  String get valueValue => 'القيمة';

  @override
  String get unit => 'الوحدة';

  @override
  String get scheduleNextOpt => 'جدولة القياس القادم (اختياري)';

  @override
  String get notes => 'ملاحظات';

  @override
  String get addNoteOpt => 'أضف ملاحظة (اختياري)';

  @override
  String get savePrefix => 'حفظ';

  @override
  String get pastReadings => 'القراءات السابقة';

  @override
  String get noHistory => 'لا يوجد سجل متاح.';

  @override
  String get currentWeight => 'الوزن الحالي';

  @override
  String get targetWeight => 'الوزن المستهدف (الهدف)';

  @override
  String get optional => 'اختياري';

  @override
  String get latest => 'الأحدث';

  @override
  String get selectHowToUse => 'حدد كيف تريد استخدام التطبيق اليوم.';

  @override
  String get iAmCaregiver => 'أنا مقدم رعاية';

  @override
  String get patientLogin => 'تسجيل دخول المريض';

  @override
  String get welcomeBack => 'مرحباً بعودتك';

  @override
  String get signInToTrack => 'سجل الدخول لتتبع أدويتك وصحتك.';

  @override
  String get enterPhoneOrEmail => 'أدخل رقم الهاتف أو البريد الإلكتروني';

  @override
  String get enterPassword => 'أدخل كلمة المرور';

  @override
  String get dontHaveAccount => 'ليس لديك حساب؟ ';

  @override
  String get providerLogin => 'تسجيل دخول مزود الرعاية';

  @override
  String get welcomeDoctor => 'مرحباً ';

  @override
  String get signInProviderPortal =>
      'تسجيل الدخول إلى بوابة مزود الرعاية الصحية.';

  @override
  String get enterWorkEmail => 'أدخل بريد  الإلكتروني';

  @override
  String get dontHaveProviderAccount => 'ليس لديك حساب مزود رعاية؟ ';

  @override
  String get registerHere => 'سجل هنا';

  @override
  String get dailySummary => 'إليك ملخصك اليومي.';

  @override
  String get newPatient => 'مريض جديد';

  @override
  String get medicationPlan => 'خطة الدواء';

  @override
  String get todaysAppointmentsStr => 'مواعيد اليوم';

  @override
  String get followUp => 'متابعة';

  @override
  String get clinicA => 'عيادة أ';

  @override
  String get newConsultation => 'استشارة جديدة';

  @override
  String get videoCall => 'مكالمة فيديو';

  @override
  String get dob => 'تاريخ الميلاد';

  @override
  String get gender => 'الجنس';

  @override
  String get saveChanges => 'حفظ التغييرات';

  @override
  String get changePassword => 'تغيير كلمة المرور';

  @override
  String get currentPassword => 'كلمة المرور الحالية';

  @override
  String get newPassword => 'كلمة المرور الجديدة';

  @override
  String get confirmPassword => 'تأكيد كلمة المرور الجديدة';

  @override
  String get medicationReminders => 'تذكيرات الأدوية';

  @override
  String get appointmentReminders => 'تذكيرات المواعيد';

  @override
  String get reminderTiming => 'تفضيلات توقيت التذكيرات';

  @override
  String get pushNotifications => 'جميع الاشعارات';

  @override
  String get email => 'البريد الإلكتروني';

  @override
  String get phoneNumberStr => 'رقم الهاتف';

  @override
  String get provNavPatients => 'المرضى';

  @override
  String get provNavAppointments => 'المواعيد';

  @override
  String get provNavDashboard => 'لوحة التحكم';

  @override
  String get provNavAlerts => 'التنبيهات';

  @override
  String get provNavProfile => 'الملف الشخصي';

  @override
  String get provDailySummary => 'إليك ملخصك اليومي للمرضى.';

  @override
  String get provLinkedPatients => 'المرضى المرتبطون';

  @override
  String get provNoLinkedPatients => 'لا يوجد مرضى مرتبطون بعد.';

  @override
  String get provGoToPatients => 'انتقل إلى تبويب المرضى لإضافة مريضك الأول.';

  @override
  String get provAddPatient => 'إضافة مريض';

  @override
  String get provMyPatients => 'مرضاي';

  @override
  String get provNoPatients => 'لا يوجد مرضى بعد.';

  @override
  String get provRetry => 'إعادة المحاولة';

  @override
  String get provNoAlerts => 'لا توجد تنبيهات';

  @override
  String get provMissedDoseAlerts =>
      'ستظهر هنا تنبيهات الجرعات الفائتة للمرضى.';

  @override
  String get provNoAppointments => 'لا توجد مواعيد بعد.';

  @override
  String get provAppointmentsEmpty => 'ستظهر هنا المواعيد التي تحددها للمرضى.';

  @override
  String get provUpcoming => 'القادمة';

  @override
  String get provPast => 'السابقة';

  @override
  String get provProfileSettings => 'الملف الشخصي والإعدادات';

  @override
  String get provDarkMode => 'الوضع الداكن';

  @override
  String get provPrivacySecurity => 'الأمان وكلمة المرور';

  @override
  String get provLogout => 'تسجيل الخروج';

  @override
  String get provAddMedication => 'إضافة دواء';

  @override
  String get provAddAppointment => 'إضافة موعد';

  @override
  String get provAdherence7Days => 'الالتزام – آخر 7 أيام';

  @override
  String get provMedicationPlans => 'خطط الأدوية';

  @override
  String get provNoMedicationPlans => 'لا توجد خطط أدوية بعد.';

  @override
  String get provAddNewPatient => 'إضافة مريض جديد';

  @override
  String get provEnterPatientIdDesc => 'أدخل معرف المريض الفريد لربطه بحسابك.';

  @override
  String get provPatientIdLabel => 'معرف المريض';

  @override
  String get provEnterPatientIdHint => 'مثال: 1، 2، 3';

  @override
  String get pendingRequests => 'الطلبات المعلقة';

  @override
  String get approveRequest => 'موافقة';

  @override
  String get rejectRequest => 'رفض';

  @override
  String get caregiverPendingApproval => 'في انتظار موافقة المريض';

  @override
  String get caregiverPendingDesc => 'تم إرسال طلبك. سيوافق المريض أو يرفضه.';

  @override
  String get requestSent => 'تم إرسال الطلب';

  @override
  String get noInviteCode => 'لا يوجد رمز دعوة';

  @override
  String get refreshStatus => 'تحديث الحالة';

  @override
  String get addCaregiver => 'إضافة مقدم رعاية';

  @override
  String get joinCaregiver => 'الانضمام كمقدم رعاية';

  @override
  String get addCaregiverDesc =>
      'أدخل معرف المريض الخاص بمقدم الرعاية لدعوته لمتابعتك.';

  @override
  String get joinCaregiverDesc => 'أدخل معرف المريض لطلب متابعته.';

  @override
  String get enterPatientIdLabel => 'معرف المريض';

  @override
  String get enterPatientIdHint => 'مثال: 1، 2، 3';

  @override
  String get sendRequest => 'إرسال الطلب';

  @override
  String get myActiveLinks => 'مقدمو الرعاية الخاصون بي';

  @override
  String get caringForLinks => 'المرضى الذين أرعاهم';

  @override
  String get noLinkedCaregivers => 'لا يوجد مقدمو رعاية مرتبطون بعد.';

  @override
  String get noLinkedPatients => 'لا يوجد مرضى مرتبطون بعد.';

  @override
  String get caregiverSummary => 'ملخص المريض';

  @override
  String get someoneCaregiverRequest => 'يريد أن يكون مقدم رعاية لك';

  @override
  String get someoneCareForRequest => 'دعاك لرعايته';

  @override
  String get removeLink => 'إزالة';

  @override
  String get viewSummary => 'عرض الملخص';

  @override
  String get selectLanguage => 'اختر لغتك';

  @override
  String get forgotPassword => 'نسيت كلمة المرور؟';

  @override
  String get resetYourPassword => 'إعادة تعيين كلمة المرور';

  @override
  String get enterRegisteredEmail => 'عنوان البريد الإلكتروني';

  @override
  String get registeredEmailHint =>
      'أدخل عنوان البريد الإلكتروني المستخدم عند التسجيل';

  @override
  String get sendResetLink => 'إرسال رمز إعادة التعيين';

  @override
  String get checkYourEmail => 'تحقق من بريدك الإلكتروني';

  @override
  String resetLinkSentDesc(String email) {
    return 'تم إرسال رمز مكون من 6 أرقام إلى $email. أدخله أدناه للمتابعة.';
  }

  @override
  String get createNewPassword => 'إنشاء كلمة مرور جديدة';

  @override
  String get passwordsDoNotMatch => 'كلمتا المرور غير متطابقتين';

  @override
  String get updatePassword => 'تحديث كلمة المرور';

  @override
  String get provRemovePatient => 'إزالة المريض';

  @override
  String get provRemovePatientBody =>
      'سيؤدي هذا فقط إلى إزالة هذا المريض من قائمتك. لن يتأثر حسابه أو ملفه الشخصي أو بياناته الطبية.';

  @override
  String get provPatientUnlinked => 'تمت إزالة المريض من قائمتك.';

  @override
  String get provEditMedication => 'تعديل الدواء';

  @override
  String get provDeleteMedication => 'حذف الخطة';

  @override
  String get provDeleteMedicationBody =>
      'سيؤدي هذا إلى حذف خطة الدواء وجميع الجرعات المجدولة نهائياً.';

  @override
  String get provMedicationDeleted => 'تم حذف خطة الدواء.';

  @override
  String get provMedicationUpdated => 'تم تحديث خطة الدواء.';

  @override
  String get provEditAppointment => 'تعديل الموعد';

  @override
  String get provDeleteAppointment => 'حذف الموعد';

  @override
  String get provDeleteAppointmentBody =>
      'سيؤدي هذا إلى حذف هذا الموعد نهائياً.';

  @override
  String get provAppointmentDeleted => 'تم حذف الموعد.';

  @override
  String get provAppointmentUpdated => 'تم تحديث الموعد.';

  @override
  String get provConditionNone => 'بدون شرط';

  @override
  String get provConditionBeforeMeal => 'قبل الأكل';

  @override
  String get provConditionAfterMeal => 'بعد الأكل';

  @override
  String get provConditionBeforeSleep => 'قبل النوم';

  @override
  String get provConditionMorning => 'صباحاً';

  @override
  String get provConditionEvening => 'مساءً';

  @override
  String get bsMethod => 'طريقة القياس';

  @override
  String get bsContext => 'السياق';

  @override
  String get readingDateTime => 'تاريخ ووقت القراءة';

  @override
  String get readingDateTimeNow => 'الآن (اضغط للتغيير)';

  @override
  String get weightGoalTitle => 'الوزن المثالي';

  @override
  String get weightGoalNotSet => 'لم يتم تحديد هدف. اضغط + لإضافة هدف.';

  @override
  String get weightGoalSaved => 'تم حفظ الهدف الوزني.';

  @override
  String get weightRemaining => 'المتبقي';

  @override
  String get saveGoal => 'حفظ الهدف';

  @override
  String get noMedToday => 'لا توجد أدوية مجدولة لليوم';

  @override
  String get changeStatus => 'تغيير';

  @override
  String provWelcome(String name) {
    return 'مرحباً، $name';
  }

  @override
  String provPatientsTotal(int count) {
    return '$count مريض';
  }

  @override
  String get noAppointmentsScheduled => 'لا توجد مواعيد مجدولة';

  @override
  String get deleteAccount => 'حذف الحساب';

  @override
  String get deleteAccountWarning =>
      'هذا الإجراء دائم ولا يمكن التراجع عنه. سيتم حذف جميع بياناتك.';

  @override
  String get deleteAccountPasswordLabel => 'أدخل كلمة المرور للتأكيد';

  @override
  String get deleteAccountConfirmBtn => 'حذف حسابي';

  @override
  String get deleteAccountWrongPassword =>
      'كلمة المرور غير صحيحة. يرجى المحاولة مرة أخرى.';

  @override
  String get deleteAccountDeleting => 'جارٍ حذف الحساب...';

  @override
  String get deleteAccountError => 'فشل حذف الحساب. يرجى المحاولة مرة أخرى.';

  @override
  String get settingsHelp => 'المساعدة';

  @override
  String get settingsPrivacy => 'سياسة الخصوصية';

  @override
  String get settingsTerms => 'الشروط والأحكام';

  @override
  String alertSkipCount(int count) {
    return '$count جرعة تم تخطيها اليوم';
  }

  @override
  String get patientNavReport => 'التقرير';

  @override
  String get patientNavHome => 'الرئيسية';

  @override
  String get patientNavHealth => 'الصحة';

  @override
  String get patientNavAppointments => 'المواعيد';

  @override
  String get apptTypeGeneral => 'فحص عام';

  @override
  String get apptTypeFollowUp => 'متابعة';

  @override
  String get apptTypeConsultation => 'استشارة';

  @override
  String get apptTypeLabResults => 'نتائج التحاليل';

  @override
  String get apptTypeEmergency => 'طارئ';

  @override
  String get changeEmail => 'تغيير البريد الإلكتروني';

  @override
  String get newEmailAddress => 'البريد الإلكتروني الجديد';

  @override
  String get sendVerificationCode => 'إرسال الرمز';

  @override
  String emailCodeSent(String email) {
    return 'تم إرسال رمز تحقق إلى $email';
  }

  @override
  String get enterCodeLabel => 'أدخل رمز التحقق';

  @override
  String get verifyAndUpdate => 'تحقق وتحديث البريد';

  @override
  String get emailUpdatedSuccess => 'تم تحديث البريد الإلكتروني بنجاح';

  @override
  String get cancelLabel => 'إلغاء';

  @override
  String get editAction => 'تعديل';

  @override
  String get accountDetails => 'تفاصيل الحساب';

  @override
  String get nameUpdatedSuccess => 'تم تحديث الاسم بنجاح.';

  @override
  String get verifyCurrentEmailTitle => 'التحقق من البريد الحالي';

  @override
  String currentEmailCodeSentDesc(String email) {
    return 'تم إرسال رمز إلى $email. أدخله لتأكيد ملكيتك لهذا الحساب.';
  }

  @override
  String get verifyAndContinue => 'تحقق ومتابعة';

  @override
  String get enterNewEmailTitle => 'أدخل البريد الجديد';

  @override
  String get verifyNewEmailTitle => 'التحقق من البريد الجديد';

  @override
  String newEmailCodeSentDesc(String email) {
    return 'تم إرسال رمز إلى $email. أدخله لإتمام التغيير.';
  }

  @override
  String get useDifferentEmail => 'استخدام بريد إلكتروني مختلف';

  @override
  String emailChangeLinkSentDesc(String email) {
    return 'تم إرسال رابط تأكيد إلى $email. افتحه من ذلك الجهاز لتأكيد عنوانك الجديد.';
  }

  @override
  String get multiRoleSubtitle =>
      'حسابك يحتوي على أدوار متعددة. اختر كيف تريد المتابعة.';

  @override
  String get passwordChangedSuccess => 'تم تغيير كلمة المرور بنجاح.';

  @override
  String get age => 'العمر';

  @override
  String get years => 'سنة';

  @override
  String get completeProfile => 'إكمال الملف الشخصي';

  @override
  String get completeProfileSubtitle =>
      'الرجاء إكمال معلوماتك الشخصية قبل المتابعة.';

  @override
  String get regPatientTitle => 'انضم إلى جرعة';

  @override
  String get regPatientSubtitle => 'أنشئ حساب مريض لإدارة صحتك.';

  @override
  String get regNameHint => 'مثال: أحمد علي';

  @override
  String get regEmailHint => 'أدخل عنوان بريدك الإلكتروني';

  @override
  String get regPasswordHint => 'أنشئ كلمة مرور قوية';

  @override
  String get regConfirmPasswordHint => 'أعد إدخال كلمة المرور';

  @override
  String get regProviderTitle => 'تسجيل مزود الرعاية';

  @override
  String get regProviderHeadline => 'انضم كمزود رعاية';

  @override
  String get regProviderSubtitle => 'سنراجع بيانات اعتمادك قبل منح الوصول.';

  @override
  String get regProviderNameHint => 'مثال: د. سارة أحمد';

  @override
  String get regLicenseNumber => 'رقم الترخيص';

  @override
  String get regLicenseHint => 'أدخل رقم ترخيصك الطبي';

  @override
  String get regSubmitApplication => 'تقديم الطلب';

  @override
  String get otpVerifyEmailTitle => 'التحقق من البريد الإلكتروني';

  @override
  String get otpSentCodeTo => 'أرسلنا رمز تحقق مكون من 6 أرقام إلى:';

  @override
  String get otpDidntReceive => 'لم تستلم الرمز؟ ';

  @override
  String get otpResend => 'إعادة الإرسال';

  @override
  String otpResendSuccess(String email) {
    return 'تم إرسال رمز جديد إلى $email.';
  }

  @override
  String get otpResendFailed => 'فشل إعادة الإرسال. يرجى المحاولة مرة أخرى.';

  @override
  String get pwStrengthWeak => 'ضعيف';

  @override
  String get pwStrengthMedium => 'متوسط';

  @override
  String get pwStrengthStrong => 'قوي';

  @override
  String get pwStrengthHint => 'استخدم 8+ أحرف، كبيرة وصغيرة وأرقام';

  @override
  String get bsStatusCriticalLow => 'منخفض بشكل حرج';

  @override
  String get bsStatusLow => 'منخفض';

  @override
  String get bsStatusNormal => 'طبيعي';

  @override
  String get bsStatusElevated => 'مرتفع قليلاً';

  @override
  String get bsStatusHigh => 'مرتفع';

  @override
  String get bsStatusCriticalHigh => 'مرتفع بشكل حرج';

  @override
  String get bsRecCriticalLow =>
      'سكر الدم منخفض بشكل خطير. اطلب الرعاية الطبية فوراً.';

  @override
  String get bsRecLow =>
      'سكر الدم منخفض. تناول كربوهيدرات سريعة الامتصاص وأعد القياس قريباً.';

  @override
  String get bsRecNormal => 'سكر الدم ضمن النطاق الطبيعي. استمر على هذا النهج!';

  @override
  String get bsRecElevated =>
      'سكر الدم أعلى من الهدف قليلاً. راقب نظامك الغذائي وتحدث مع طبيبك.';

  @override
  String get bsRecHigh =>
      'سكر الدم مرتفع. اشرب الماء وتجنب السكريات واستشر طبيبك.';

  @override
  String get bsRecCriticalHigh =>
      'سكر الدم مرتفع بشكل خطير. اطلب الرعاية الطبية فوراً.';

  @override
  String get bpStatusLow => 'منخفض';

  @override
  String get bpStatusNormal => 'طبيعي';

  @override
  String get bpStatusElevated => 'مرتفع قليلاً';

  @override
  String get bpStatusStage1 => 'ارتفاع – المرحلة الأولى';

  @override
  String get bpStatusStage2 => 'ارتفاع – المرحلة الثانية';

  @override
  String get bpStatusCrisis => 'أزمة ارتفاع ضغط الدم';

  @override
  String get bpRecNormal => 'ضغط الدم ضمن النطاق الصحي. استمر على هذا النهج!';

  @override
  String get bpRecLow =>
      'ضغط الدم منخفض. احرص على شرب الماء واستشر طبيبك إذا ظهرت أعراض.';

  @override
  String get bpRecElevated =>
      'ضغط الدم مرتفع قليلاً. قلّل الصوديوم وراقبه بانتظام.';

  @override
  String get bpRecStage1 =>
      'ارتفاع ضغط الدم المرحلة الأولى. يُنصح بتغيير نمط الحياة واستشارة الطبيب.';

  @override
  String get bpRecStage2 =>
      'ارتفاع ضغط الدم المرحلة الثانية. استشر طبيبك فوراً للحصول على العلاج.';

  @override
  String get bpRecCrisis =>
      'أزمة ارتفاع ضغط الدم. اطلب الرعاية الطبية الطارئة فوراً.';

  @override
  String get bpRecOutOfRange =>
      'ضغط الدم خارج النطاق الطبيعي. راقبه عن كثب واستشر طبيبك.';

  @override
  String get bpRecCritical =>
      'ضغط الدم في مستوى خطير. اطلب الرعاية الطبية فوراً.';

  @override
  String get noReportYet => 'لا توجد بيانات تقرير بعد.';

  @override
  String get previousReadings => 'القراءات السابقة';

  @override
  String nextCheckLabel(String date) {
    return 'الفحص التالي: $date';
  }

  @override
  String get noBloodSugarReadings => 'لا توجد قراءات سكر دم بعد.';

  @override
  String get noBloodPressureReadings => 'لا توجد قراءات ضغط دم بعد.';

  @override
  String get totalDosesThisWeek => 'إجمالي الجرعات هذا الأسبوع';

  @override
  String get allMedications => 'جميع الأدوية';

  @override
  String get noAdherenceData => 'لا توجد بيانات الالتزام بعد.';

  @override
  String get adherenceOnTrack => 'على المسار';

  @override
  String get adherenceNeedsAttention => 'يحتاج انتباهاً';

  @override
  String get adherenceBelowTarget => 'دون المستهدف';

  @override
  String get enterValidNumber => 'الرجاء إدخال رقم صحيح.';

  @override
  String get enterValidBpValues => 'الرجاء إدخال قيم ضغط دم صحيحة.';

  @override
  String get goalReached => 'تم الوصول للهدف!';

  @override
  String get systolicHint => 'مثال: 120';

  @override
  String get diastolicHint => 'مثال: 80';

  @override
  String get weightHint => 'مثال: 70';

  @override
  String get editGoalTooltip => 'تعديل الهدف';

  @override
  String get setGoalTooltip => 'تحديد الهدف';

  @override
  String get mmoll => 'مليمول/لتر';

  @override
  String get unitLb => 'رطل';

  @override
  String get bsMethodFingerstick => 'وخز الإصبع';

  @override
  String get bsMethodCGM => 'مستشعر مستمر';

  @override
  String get bsMethodLabTest => 'تحليل مختبر';

  @override
  String get bsContextFasting => 'صائم';

  @override
  String get bsContextBeforeBreakfast => 'قبل الفطور';

  @override
  String get bsContextAfterBreakfast => 'بعد الفطور';

  @override
  String get bsContextBeforeLunch => 'قبل الغداء';

  @override
  String get bsContextAfterLunch => 'بعد الغداء';

  @override
  String get bsContextBeforeDinner => 'قبل العشاء';

  @override
  String get bsContextAfterDinner => 'بعد العشاء';

  @override
  String get bsContextBedtime => 'قبل النوم';

  @override
  String get bsContextRandom => 'عشوائي';

  @override
  String get allDosesToday => 'جميع جرعات اليوم';

  @override
  String get noDosesToday => 'لا توجد جرعات مجدولة لهذا اليوم.';

  @override
  String get pending => 'قيد الانتظار';

  @override
  String linkedSince(String date) {
    return 'مرتبط منذ $date';
  }

  @override
  String patientLabel(String id) {
    return 'مريض #$id';
  }

  @override
  String get durationDays => 'أيام';

  @override
  String get durationWeeks => 'أسابيع';

  @override
  String get durationMonths => 'أشهر';

  @override
  String get addMedicationPlanTitle => 'إضافة خطة دواء';

  @override
  String get medicationCreatedSuccess => 'تم إنشاء خطة الدواء بنجاح.';

  @override
  String get bloodSugarReadings => 'قراءات سكر الدم';

  @override
  String get bloodPressureReadings => 'قراءات ضغط الدم';

  @override
  String get takenLabel => 'تم الأخذ';

  @override
  String get skippedLabel => 'تم التخطي';

  @override
  String get missedLabel => 'فائت';

  @override
  String get medBasicInfo => 'المعلومات الأساسية للدواء';

  @override
  String get medPlanDetails => 'تفاصيل خطة الدواء';

  @override
  String get medMedicationName => 'اسم الدواء';

  @override
  String get medMedicationNameHint => 'مثال: باراسيتامول';

  @override
  String get medMedicationType => 'نوع الدواء';

  @override
  String get medTypeInjection => 'حقنة';

  @override
  String get medTypeLiquid => 'سائل';

  @override
  String get medTypePills => 'أقراص / حبوب';

  @override
  String get medTypeInhaler => 'بخاخ / مستنشق';

  @override
  String get medAmount => 'الجرعة';

  @override
  String get medAmountHint => 'مثال: 500';

  @override
  String get medUnit => 'الوحدة';

  @override
  String get medFrequencyPerDay => 'عدد مرات اليومية';

  @override
  String medTimesPerDay(int count) {
    return '$count مرات يومياً';
  }

  @override
  String get medScheduleTimesOpt => 'أوقات الجدول (اختياري)';

  @override
  String get medSelectTime => 'اختر الوقت';

  @override
  String get medCondition => 'الحالة';

  @override
  String get medDuration => 'المدة';

  @override
  String get medDuration7Days => '7 أيام';

  @override
  String get medDuration2Weeks => 'أسبوعان';

  @override
  String get medDuration1Month => 'شهر';

  @override
  String get medDurationCustom => 'مخصص';

  @override
  String get medDurationValue => 'القيمة';

  @override
  String get medInjectionSiteOpt => 'مواضع الحقن (اختياري)';

  @override
  String get medInjectionSiteHint =>
      'اختر موضعاً أو أكثر بالترتيب. سيتم توزيعها على الجرعات بالتناوب.';

  @override
  String get medInjRightArm => 'الذراع الأيمن';

  @override
  String get medInjLeftArm => 'الذراع الأيسر';

  @override
  String get medInjRightLeg => 'الساق اليمنى';

  @override
  String get medInjLeftLeg => 'الساق اليسرى';

  @override
  String get medInjAbdomen => 'البطن';

  @override
  String get medInjSiteLabel => 'موضع الحقن';

  @override
  String get medNotesOpt => 'ملاحظات (اختياري)';

  @override
  String get medNotesHint => 'مثال: تناول مع الماء، تجنب أشعة الشمس...';

  @override
  String get savePrescription => 'حفظ الوصفة';

  @override
  String get continueAction => 'متابعة';

  @override
  String get backAction => 'رجوع';

  @override
  String get myMedications => 'أدويتي';

  @override
  String get testNotification => 'إشعار تجريبي';

  @override
  String endsInDays(int days) {
    return 'ينتهي خلال $days يوم';
  }

  @override
  String get endsToday => 'ينتهي اليوم';

  @override
  String get oncePerDay => 'مرة يوميًا';

  @override
  String get mgUnit => 'ملغ';

  @override
  String get doctorPrefix => 'د.';

  @override
  String get flexibleTime => 'وقت مرن';

  @override
  String get medicationOngoing => 'مستمر';

  @override
  String get medicationCompleted => 'منتهي';

  @override
  String get noMedicationPlansYet => 'لا توجد خطط دواء بعد';

  @override
  String get validEmailRequired => 'البريد الإلكتروني مطلوب';

  @override
  String get validEmailInvalid => 'تنسيق البريد الإلكتروني غير صحيح';

  @override
  String get validPasswordRequired => 'كلمة المرور مطلوبة';

  @override
  String get validNameRequired => 'الاسم الكامل مطلوب';

  @override
  String get validLicenseRequired => 'رقم الرخصة مطلوب';

  @override
  String get validIdentifierRequired => 'رقم المريض مطلوب';

  @override
  String get validDateRequired => 'الرجاء اختيار التاريخ';

  @override
  String get validTimeRequired => 'الرجاء اختيار الوقت';

  @override
  String get validValueRequired => 'الرجاء إدخال قيمة';

  @override
  String get validInvalidNumber => 'الرجاء إدخال رقم صحيح';

  @override
  String get validValueTooLow => 'القيمة منخفضة جداً';

  @override
  String get validValueTooHigh => 'القيمة مرتفعة جداً';

  @override
  String get errNoInternet => 'لا يوجد اتصال بالإنترنت. يرجى التحقق من اتصالك.';

  @override
  String get errServerUnreachable =>
      'تعذّر الاتصال بالخادم. يرجى المحاولة مجددًا.';

  @override
  String get errSessionExpired => 'انتهت الجلسة. يرجى تسجيل الدخول مجددًا.';

  @override
  String get errUnexpected => 'حدث خطأ غير متوقع. يرجى المحاولة مجددًا.';

  @override
  String get errFailedToLoad => 'فشل تحميل البيانات. يرجى المحاولة مجددًا.';

  @override
  String get errFailedToSave => 'فشل الحفظ. يرجى المحاولة مجددًا.';

  @override
  String get errIdentifierNotFound =>
      'المعرّف غير موجود. يرجى التحقق والمحاولة مجددًا.';

  @override
  String get errProviderPendingApproval =>
      'حسابك كمزود خدمة صحية قيد المراجعة.';

  @override
  String get errIncorrectPassword =>
      'البريد الإلكتروني أو كلمة المرور غير صحيحة.';

  @override
  String get errEmailAlreadyInUse => 'هذا البريد الإلكتروني مستخدم بالفعل.';

  @override
  String get errOtpInvalidOrExpired => 'رمز التحقق غير صحيح أو منتهي الصلاحية.';

  @override
  String get errLinkAlreadyExists => 'هذا الرابط موجود بالفعل.';

  @override
  String get errLinkFailed => 'فشل إرسال الطلب. يرجى المحاولة مجددًا.';

  @override
  String get addAppointmentTitle => 'إضافة موعد جديد';

  @override
  String get editAppointmentTitle => 'تعديل الموعد';

  @override
  String get schedulingFor => 'جدولة موعد لـ';

  @override
  String get apptTypeSectionTitle => 'نوع الموعد';

  @override
  String get apptDate => 'التاريخ';

  @override
  String get apptTime => 'الوقت';

  @override
  String get apptSelectPlaceholder => 'اختر';

  @override
  String get setReminder => 'تعيين تذكير';

  @override
  String get setReminderSubtitle => 'احصل على إشعار قبل الموعد';

  @override
  String get reminderTime => 'وقت التذكير';

  @override
  String get selectTimePlaceholder => 'اختر الوقت';

  @override
  String get apptNotesHint => 'أي تعليمات خاصة...';

  @override
  String get saveAppointment => 'حفظ الموعد';

  @override
  String get updateAppointment => 'تحديث الموعد';

  @override
  String get apptSavedSuccess => 'تم جدولة الموعد بنجاح';

  @override
  String get apptUpdatedSuccess => 'تم تحديث الموعد بنجاح';

  @override
  String get caregiverLogin => 'تسجيل دخول مسؤول الرعاية';

  @override
  String get signInMonitorPatient => 'سجّل دخولك لمتابعة صحة مريضك.';

  @override
  String get regCaregiverTitle => 'تسجيل مسؤول الرعاية';

  @override
  String get joinAsCaregiverTitle => 'انضم كمسؤول رعاية';

  @override
  String get joinAsCaregiverSubtitle =>
      'أنشئ حسابًا لمتابعة أدوية مريضك وتقدمه الصحي.';

  @override
  String get successRequestSentCaregiver => 'تم إرسال الطلب إلى مسؤول الرعاية.';

  @override
  String get successRequestSentPatient => 'تم إرسال الطلب إلى المريض.';

  @override
  String get successCaregiverApproved => 'تمت الموافقة على مسؤول الرعاية.';

  @override
  String get successRequestRejected => 'تم رفض الطلب.';

  @override
  String get successLinkRemoved => 'تم إزالة الرابط.';
}
