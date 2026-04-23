import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_ar.dart';
import 'app_localizations_en.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'generated/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
      : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
    delegate,
    GlobalMaterialLocalizations.delegate,
    GlobalCupertinoLocalizations.delegate,
    GlobalWidgetsLocalizations.delegate,
  ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('ar'),
    Locale('en')
  ];

  /// No description provided for @appTitle.
  ///
  /// In en, this message translates to:
  /// **'Jurah'**
  String get appTitle;

  /// No description provided for @chooseRole.
  ///
  /// In en, this message translates to:
  /// **'Choose Your Role'**
  String get chooseRole;

  /// No description provided for @iAmPatient.
  ///
  /// In en, this message translates to:
  /// **'I am a Patient'**
  String get iAmPatient;

  /// No description provided for @iAmProvider.
  ///
  /// In en, this message translates to:
  /// **'I am a Healthcare Provider'**
  String get iAmProvider;

  /// No description provided for @login.
  ///
  /// In en, this message translates to:
  /// **'Login'**
  String get login;

  /// No description provided for @createAccount.
  ///
  /// In en, this message translates to:
  /// **'Create Account'**
  String get createAccount;

  /// No description provided for @fullName.
  ///
  /// In en, this message translates to:
  /// **'Full Name'**
  String get fullName;

  /// No description provided for @phoneOrEmail.
  ///
  /// In en, this message translates to:
  /// **'Phone or Email'**
  String get phoneOrEmail;

  /// No description provided for @password.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get password;

  /// No description provided for @underReviewDesc.
  ///
  /// In en, this message translates to:
  /// **'Your account is under verification review.'**
  String get underReviewDesc;

  /// No description provided for @rejectedDesc.
  ///
  /// In en, this message translates to:
  /// **'Your verification was not approved.'**
  String get rejectedDesc;

  /// No description provided for @patientHome.
  ///
  /// In en, this message translates to:
  /// **'Patient Home'**
  String get patientHome;

  /// No description provided for @providerDashboard.
  ///
  /// In en, this message translates to:
  /// **'Provider Dashboard'**
  String get providerDashboard;

  /// No description provided for @multiRoleTitle.
  ///
  /// In en, this message translates to:
  /// **'Choose How to Continue'**
  String get multiRoleTitle;

  /// No description provided for @useAsPatient.
  ///
  /// In en, this message translates to:
  /// **'Use as Patient'**
  String get useAsPatient;

  /// No description provided for @useAsProvider.
  ///
  /// In en, this message translates to:
  /// **'Use as Healthcare Provider'**
  String get useAsProvider;

  /// No description provided for @settings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settings;

  /// No description provided for @language.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get language;

  /// No description provided for @theme.
  ///
  /// In en, this message translates to:
  /// **'Theme'**
  String get theme;

  /// No description provided for @lightTheme.
  ///
  /// In en, this message translates to:
  /// **'Light'**
  String get lightTheme;

  /// No description provided for @darkTheme.
  ///
  /// In en, this message translates to:
  /// **'Dark'**
  String get darkTheme;

  /// No description provided for @account.
  ///
  /// In en, this message translates to:
  /// **'Account'**
  String get account;

  /// No description provided for @personalInfo.
  ///
  /// In en, this message translates to:
  /// **'Personal Information'**
  String get personalInfo;

  /// No description provided for @patientIdentifier.
  ///
  /// In en, this message translates to:
  /// **'Patient Identifier'**
  String get patientIdentifier;

  /// No description provided for @patientIdCopied.
  ///
  /// In en, this message translates to:
  /// **'Patient ID copied'**
  String get patientIdCopied;

  /// No description provided for @securityPassword.
  ///
  /// In en, this message translates to:
  /// **'Security & Password'**
  String get securityPassword;

  /// No description provided for @notifications.
  ///
  /// In en, this message translates to:
  /// **'Notifications'**
  String get notifications;

  /// No description provided for @appSettings.
  ///
  /// In en, this message translates to:
  /// **'App Settings'**
  String get appSettings;

  /// No description provided for @signOut.
  ///
  /// In en, this message translates to:
  /// **'Sign Out'**
  String get signOut;

  /// No description provided for @manageCaregiver.
  ///
  /// In en, this message translates to:
  /// **'Manage Caregiver'**
  String get manageCaregiver;

  /// No description provided for @caregiverConnection.
  ///
  /// In en, this message translates to:
  /// **'Caregiver Connection'**
  String get caregiverConnection;

  /// No description provided for @caregiverConnectionDesc.
  ///
  /// In en, this message translates to:
  /// **'Link a family member or caregiver to your account so they can monitor your medication adherence and health progress.'**
  String get caregiverConnectionDesc;

  /// No description provided for @noCaregiverLinked.
  ///
  /// In en, this message translates to:
  /// **'No Caregiver Linked'**
  String get noCaregiverLinked;

  /// No description provided for @generateInviteCode.
  ///
  /// In en, this message translates to:
  /// **'Generate Invite Code'**
  String get generateInviteCode;

  /// No description provided for @waitingForConnection.
  ///
  /// In en, this message translates to:
  /// **'Waiting for Connection...'**
  String get waitingForConnection;

  /// No description provided for @shareCodeDesc.
  ///
  /// In en, this message translates to:
  /// **'Share this code with your caregiver. They must enter it in their Jurah app.'**
  String get shareCodeDesc;

  /// No description provided for @caregiverLinked.
  ///
  /// In en, this message translates to:
  /// **'Caregiver Linked'**
  String get caregiverLinked;

  /// No description provided for @primaryCaregiver.
  ///
  /// In en, this message translates to:
  /// **'Primary Caregiver'**
  String get primaryCaregiver;

  /// No description provided for @removeCaregiver.
  ///
  /// In en, this message translates to:
  /// **'Remove Caregiver'**
  String get removeCaregiver;

  /// No description provided for @codeCopied.
  ///
  /// In en, this message translates to:
  /// **'Code copied to clipboard'**
  String get codeCopied;

  /// No description provided for @caregiverSettings.
  ///
  /// In en, this message translates to:
  /// **'Caregiver Settings'**
  String get caregiverSettings;

  /// No description provided for @patientMonitoring.
  ///
  /// In en, this message translates to:
  /// **'Patient Monitoring'**
  String get patientMonitoring;

  /// No description provided for @enterInviteCode.
  ///
  /// In en, this message translates to:
  /// **'Enter Invite Code'**
  String get enterInviteCode;

  /// No description provided for @connect.
  ///
  /// In en, this message translates to:
  /// **'Connect'**
  String get connect;

  /// No description provided for @invalidCode.
  ///
  /// In en, this message translates to:
  /// **'Invalid Code'**
  String get invalidCode;

  /// No description provided for @patientLinkedSuccessfully.
  ///
  /// In en, this message translates to:
  /// **'Patient linked successfully!'**
  String get patientLinkedSuccessfully;

  /// No description provided for @todaysDoses.
  ///
  /// In en, this message translates to:
  /// **'Today\'s Doses'**
  String get todaysDoses;

  /// No description provided for @taken.
  ///
  /// In en, this message translates to:
  /// **'Taken'**
  String get taken;

  /// No description provided for @skipped.
  ///
  /// In en, this message translates to:
  /// **'Skipped'**
  String get skipped;

  /// No description provided for @missed.
  ///
  /// In en, this message translates to:
  /// **'Missed'**
  String get missed;

  /// No description provided for @skippedReasons.
  ///
  /// In en, this message translates to:
  /// **'Skipped Reasons'**
  String get skippedReasons;

  /// No description provided for @weeklyAdherence.
  ///
  /// In en, this message translates to:
  /// **'Weekly Adherence'**
  String get weeklyAdherence;

  /// No description provided for @nextAppointment.
  ///
  /// In en, this message translates to:
  /// **'Next Appointment'**
  String get nextAppointment;

  /// No description provided for @weeklyReport.
  ///
  /// In en, this message translates to:
  /// **'Weekly Report'**
  String get weeklyReport;

  /// No description provided for @medicationLog.
  ///
  /// In en, this message translates to:
  /// **'Medication Log'**
  String get medicationLog;

  /// No description provided for @adherence.
  ///
  /// In en, this message translates to:
  /// **'Adherence'**
  String get adherence;

  /// No description provided for @monday.
  ///
  /// In en, this message translates to:
  /// **'Monday'**
  String get monday;

  /// No description provided for @tuesday.
  ///
  /// In en, this message translates to:
  /// **'Tuesday'**
  String get tuesday;

  /// No description provided for @wednesday.
  ///
  /// In en, this message translates to:
  /// **'Wednesday'**
  String get wednesday;

  /// No description provided for @thursday.
  ///
  /// In en, this message translates to:
  /// **'Thursday'**
  String get thursday;

  /// No description provided for @friday.
  ///
  /// In en, this message translates to:
  /// **'Friday'**
  String get friday;

  /// No description provided for @saturday.
  ///
  /// In en, this message translates to:
  /// **'Saturday'**
  String get saturday;

  /// No description provided for @sunday.
  ///
  /// In en, this message translates to:
  /// **'Sunday'**
  String get sunday;

  /// No description provided for @dosesLabel.
  ///
  /// In en, this message translates to:
  /// **'Doses'**
  String get dosesLabel;

  /// No description provided for @feedbackMessage.
  ///
  /// In en, this message translates to:
  /// **'\"Stay on track! Your adherence is excellent this week.\"'**
  String get feedbackMessage;

  /// No description provided for @feedbackExcellent.
  ///
  /// In en, this message translates to:
  /// **'Great job! Your adherence is excellent this week. Keep up the consistent routine.'**
  String get feedbackExcellent;

  /// No description provided for @feedbackMedium.
  ///
  /// In en, this message translates to:
  /// **'Good effort this week. Try to stay on top of your medication schedule to improve your adherence.'**
  String get feedbackMedium;

  /// No description provided for @feedbackLow.
  ///
  /// In en, this message translates to:
  /// **'You\'ve missed several doses this week. Consistent medication is key to your health — try setting reminders to help you stay on track.'**
  String get feedbackLow;

  /// No description provided for @goodMorning.
  ///
  /// In en, this message translates to:
  /// **'Good Morning,'**
  String get goodMorning;

  /// No description provided for @todaysSchedule.
  ///
  /// In en, this message translates to:
  /// **'Today\'s Schedule'**
  String get todaysSchedule;

  /// No description provided for @markedAsTaken.
  ///
  /// In en, this message translates to:
  /// **'Marked as Taken'**
  String get markedAsTaken;

  /// No description provided for @markedAsSkipped.
  ///
  /// In en, this message translates to:
  /// **'Marked as Skipped'**
  String get markedAsSkipped;

  /// No description provided for @markedAsMissed.
  ///
  /// In en, this message translates to:
  /// **'Marked as Missed'**
  String get markedAsMissed;

  /// No description provided for @whySkippingDose.
  ///
  /// In en, this message translates to:
  /// **'Why are you skipping this dose?'**
  String get whySkippingDose;

  /// No description provided for @monitorTreatmentHelp.
  ///
  /// In en, this message translates to:
  /// **'This helps your doctor monitor your treatment.'**
  String get monitorTreatmentHelp;

  /// No description provided for @reasonFeltUnwell.
  ///
  /// In en, this message translates to:
  /// **'Felt unwell'**
  String get reasonFeltUnwell;

  /// No description provided for @reasonNoMed.
  ///
  /// In en, this message translates to:
  /// **'No medication available'**
  String get reasonNoMed;

  /// No description provided for @reasonDoctorAdvised.
  ///
  /// In en, this message translates to:
  /// **'Doctor advised temporarily'**
  String get reasonDoctorAdvised;

  /// No description provided for @reasonNotNeeded.
  ///
  /// In en, this message translates to:
  /// **'Not needed now'**
  String get reasonNotNeeded;

  /// No description provided for @reasonOther.
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get reasonOther;

  /// No description provided for @pleaseSpecify.
  ///
  /// In en, this message translates to:
  /// **'Please specify'**
  String get pleaseSpecify;

  /// No description provided for @enterReasonHere.
  ///
  /// In en, this message translates to:
  /// **'Enter your reason here...'**
  String get enterReasonHere;

  /// No description provided for @confirmSkip.
  ///
  /// In en, this message translates to:
  /// **'Confirm Skip'**
  String get confirmSkip;

  /// No description provided for @healthOverview.
  ///
  /// In en, this message translates to:
  /// **'Health Overview'**
  String get healthOverview;

  /// No description provided for @bloodSugar.
  ///
  /// In en, this message translates to:
  /// **'Blood Sugar'**
  String get bloodSugar;

  /// No description provided for @bloodPressure.
  ///
  /// In en, this message translates to:
  /// **'Blood Pressure'**
  String get bloodPressure;

  /// No description provided for @weight.
  ///
  /// In en, this message translates to:
  /// **'Weight'**
  String get weight;

  /// No description provided for @temperature.
  ///
  /// In en, this message translates to:
  /// **'Temperature'**
  String get temperature;

  /// No description provided for @heartRate.
  ///
  /// In en, this message translates to:
  /// **'Heart Rate'**
  String get heartRate;

  /// No description provided for @oxygenLevel.
  ///
  /// In en, this message translates to:
  /// **'Oxygen Level'**
  String get oxygenLevel;

  /// No description provided for @mgdl.
  ///
  /// In en, this message translates to:
  /// **'mg/dL'**
  String get mgdl;

  /// No description provided for @mmhg.
  ///
  /// In en, this message translates to:
  /// **'mmHg'**
  String get mmhg;

  /// No description provided for @systolic.
  ///
  /// In en, this message translates to:
  /// **'Systolic'**
  String get systolic;

  /// No description provided for @diastolic.
  ///
  /// In en, this message translates to:
  /// **'Diastolic'**
  String get diastolic;

  /// No description provided for @kg.
  ///
  /// In en, this message translates to:
  /// **'kg'**
  String get kg;

  /// No description provided for @celsius.
  ///
  /// In en, this message translates to:
  /// **'°C'**
  String get celsius;

  /// No description provided for @bpm.
  ///
  /// In en, this message translates to:
  /// **'bpm'**
  String get bpm;

  /// No description provided for @percentage.
  ///
  /// In en, this message translates to:
  /// **'%'**
  String get percentage;

  /// No description provided for @recordMeasurement.
  ///
  /// In en, this message translates to:
  /// **'Record Measurement'**
  String get recordMeasurement;

  /// No description provided for @historyTitle.
  ///
  /// In en, this message translates to:
  /// **'History'**
  String get historyTitle;

  /// No description provided for @myHealth.
  ///
  /// In en, this message translates to:
  /// **'My Health'**
  String get myHealth;

  /// No description provided for @recordVitals.
  ///
  /// In en, this message translates to:
  /// **'Record Vitals'**
  String get recordVitals;

  /// No description provided for @measurementValue.
  ///
  /// In en, this message translates to:
  /// **'Measurement Value'**
  String get measurementValue;

  /// No description provided for @valueValue.
  ///
  /// In en, this message translates to:
  /// **'Value'**
  String get valueValue;

  /// No description provided for @unit.
  ///
  /// In en, this message translates to:
  /// **'Unit'**
  String get unit;

  /// No description provided for @scheduleNextOpt.
  ///
  /// In en, this message translates to:
  /// **'Schedule Next Measurement (Optional)'**
  String get scheduleNextOpt;

  /// No description provided for @notes.
  ///
  /// In en, this message translates to:
  /// **'Notes'**
  String get notes;

  /// No description provided for @addNoteOpt.
  ///
  /// In en, this message translates to:
  /// **'Add a note (Optional)'**
  String get addNoteOpt;

  /// No description provided for @savePrefix.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get savePrefix;

  /// No description provided for @pastReadings.
  ///
  /// In en, this message translates to:
  /// **'Past Readings'**
  String get pastReadings;

  /// No description provided for @noHistory.
  ///
  /// In en, this message translates to:
  /// **'No history available.'**
  String get noHistory;

  /// No description provided for @currentWeight.
  ///
  /// In en, this message translates to:
  /// **'Current Weight'**
  String get currentWeight;

  /// No description provided for @targetWeight.
  ///
  /// In en, this message translates to:
  /// **'Target Weight (Goal)'**
  String get targetWeight;

  /// No description provided for @optional.
  ///
  /// In en, this message translates to:
  /// **'Optional'**
  String get optional;

  /// No description provided for @latest.
  ///
  /// In en, this message translates to:
  /// **'Latest'**
  String get latest;

  /// No description provided for @selectHowToUse.
  ///
  /// In en, this message translates to:
  /// **'Select how you want to use the app today.'**
  String get selectHowToUse;

  /// No description provided for @iAmCaregiver.
  ///
  /// In en, this message translates to:
  /// **'I am a Caregiver'**
  String get iAmCaregiver;

  /// No description provided for @patientLogin.
  ///
  /// In en, this message translates to:
  /// **'Patient Login'**
  String get patientLogin;

  /// No description provided for @welcomeBack.
  ///
  /// In en, this message translates to:
  /// **'Welcome Back'**
  String get welcomeBack;

  /// No description provided for @signInToTrack.
  ///
  /// In en, this message translates to:
  /// **'Sign in to track your medications and health.'**
  String get signInToTrack;

  /// No description provided for @enterPhoneOrEmail.
  ///
  /// In en, this message translates to:
  /// **'Enter your phone or email'**
  String get enterPhoneOrEmail;

  /// No description provided for @enterPassword.
  ///
  /// In en, this message translates to:
  /// **'Enter your password'**
  String get enterPassword;

  /// No description provided for @dontHaveAccount.
  ///
  /// In en, this message translates to:
  /// **'Don\'t have an account? '**
  String get dontHaveAccount;

  /// No description provided for @providerLogin.
  ///
  /// In en, this message translates to:
  /// **'Provider Login'**
  String get providerLogin;

  /// No description provided for @welcomeDoctor.
  ///
  /// In en, this message translates to:
  /// **'Welcome, Doctor'**
  String get welcomeDoctor;

  /// No description provided for @signInProviderPortal.
  ///
  /// In en, this message translates to:
  /// **'Sign in to your healthcare provider portal.'**
  String get signInProviderPortal;

  /// No description provided for @enterWorkEmail.
  ///
  /// In en, this message translates to:
  /// **'Enter your work email'**
  String get enterWorkEmail;

  /// No description provided for @dontHaveProviderAccount.
  ///
  /// In en, this message translates to:
  /// **'Don\'t have a provider account? '**
  String get dontHaveProviderAccount;

  /// No description provided for @registerHere.
  ///
  /// In en, this message translates to:
  /// **'Register Here'**
  String get registerHere;

  /// No description provided for @dailySummary.
  ///
  /// In en, this message translates to:
  /// **'Here is your daily summary.'**
  String get dailySummary;

  /// No description provided for @newPatient.
  ///
  /// In en, this message translates to:
  /// **'New Patient'**
  String get newPatient;

  /// No description provided for @medicationPlan.
  ///
  /// In en, this message translates to:
  /// **'Medication Plan'**
  String get medicationPlan;

  /// No description provided for @todaysAppointmentsStr.
  ///
  /// In en, this message translates to:
  /// **'Today\'s Appointments'**
  String get todaysAppointmentsStr;

  /// No description provided for @followUp.
  ///
  /// In en, this message translates to:
  /// **'Follow up'**
  String get followUp;

  /// No description provided for @clinicA.
  ///
  /// In en, this message translates to:
  /// **'Clinic A'**
  String get clinicA;

  /// No description provided for @newConsultation.
  ///
  /// In en, this message translates to:
  /// **'New Consultation'**
  String get newConsultation;

  /// No description provided for @videoCall.
  ///
  /// In en, this message translates to:
  /// **'Video Call'**
  String get videoCall;

  /// No description provided for @dob.
  ///
  /// In en, this message translates to:
  /// **'Date of Birth'**
  String get dob;

  /// No description provided for @gender.
  ///
  /// In en, this message translates to:
  /// **'Gender'**
  String get gender;

  /// No description provided for @saveChanges.
  ///
  /// In en, this message translates to:
  /// **'Save Changes'**
  String get saveChanges;

  /// No description provided for @changePassword.
  ///
  /// In en, this message translates to:
  /// **'Change Password'**
  String get changePassword;

  /// No description provided for @currentPassword.
  ///
  /// In en, this message translates to:
  /// **'Current Password'**
  String get currentPassword;

  /// No description provided for @newPassword.
  ///
  /// In en, this message translates to:
  /// **'New Password'**
  String get newPassword;

  /// No description provided for @confirmPassword.
  ///
  /// In en, this message translates to:
  /// **'Confirm New Password'**
  String get confirmPassword;

  /// No description provided for @medicationReminders.
  ///
  /// In en, this message translates to:
  /// **'Medication Reminders'**
  String get medicationReminders;

  /// No description provided for @appointmentReminders.
  ///
  /// In en, this message translates to:
  /// **'Appointment Reminders'**
  String get appointmentReminders;

  /// No description provided for @reminderTiming.
  ///
  /// In en, this message translates to:
  /// **'Reminder Timing Preferences'**
  String get reminderTiming;

  /// No description provided for @pushNotifications.
  ///
  /// In en, this message translates to:
  /// **'Push Notifications'**
  String get pushNotifications;

  /// No description provided for @email.
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get email;

  /// No description provided for @phoneNumberStr.
  ///
  /// In en, this message translates to:
  /// **'Phone Number'**
  String get phoneNumberStr;

  /// No description provided for @provNavPatients.
  ///
  /// In en, this message translates to:
  /// **'Patients'**
  String get provNavPatients;

  /// No description provided for @provNavAppointments.
  ///
  /// In en, this message translates to:
  /// **'Appointments'**
  String get provNavAppointments;

  /// No description provided for @provNavDashboard.
  ///
  /// In en, this message translates to:
  /// **'Dashboard'**
  String get provNavDashboard;

  /// No description provided for @provNavAlerts.
  ///
  /// In en, this message translates to:
  /// **'Alerts'**
  String get provNavAlerts;

  /// No description provided for @provNavProfile.
  ///
  /// In en, this message translates to:
  /// **'Profile'**
  String get provNavProfile;

  /// No description provided for @provDailySummary.
  ///
  /// In en, this message translates to:
  /// **'Here is your daily patient summary.'**
  String get provDailySummary;

  /// No description provided for @provLinkedPatients.
  ///
  /// In en, this message translates to:
  /// **'Linked Patients'**
  String get provLinkedPatients;

  /// No description provided for @provNoLinkedPatients.
  ///
  /// In en, this message translates to:
  /// **'No linked patients yet.'**
  String get provNoLinkedPatients;

  /// No description provided for @provGoToPatients.
  ///
  /// In en, this message translates to:
  /// **'Go to the Patients tab to add your first patient.'**
  String get provGoToPatients;

  /// No description provided for @provAddPatient.
  ///
  /// In en, this message translates to:
  /// **'Add Patient'**
  String get provAddPatient;

  /// No description provided for @provMyPatients.
  ///
  /// In en, this message translates to:
  /// **'My Patients'**
  String get provMyPatients;

  /// No description provided for @provNoPatients.
  ///
  /// In en, this message translates to:
  /// **'No patients yet.'**
  String get provNoPatients;

  /// No description provided for @provRetry.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get provRetry;

  /// No description provided for @provNoAlerts.
  ///
  /// In en, this message translates to:
  /// **'No alerts'**
  String get provNoAlerts;

  /// No description provided for @provMissedDoseAlerts.
  ///
  /// In en, this message translates to:
  /// **'Patient missed-dose alerts will appear here.'**
  String get provMissedDoseAlerts;

  /// No description provided for @provNoAppointments.
  ///
  /// In en, this message translates to:
  /// **'No appointments yet.'**
  String get provNoAppointments;

  /// No description provided for @provAppointmentsEmpty.
  ///
  /// In en, this message translates to:
  /// **'Appointments you schedule for patients will appear here.'**
  String get provAppointmentsEmpty;

  /// No description provided for @provUpcoming.
  ///
  /// In en, this message translates to:
  /// **'Upcoming'**
  String get provUpcoming;

  /// No description provided for @provPast.
  ///
  /// In en, this message translates to:
  /// **'Past'**
  String get provPast;

  /// No description provided for @provProfileSettings.
  ///
  /// In en, this message translates to:
  /// **'Profile & Settings'**
  String get provProfileSettings;

  /// No description provided for @provDarkMode.
  ///
  /// In en, this message translates to:
  /// **'Dark Mode'**
  String get provDarkMode;

  /// No description provided for @provPrivacySecurity.
  ///
  /// In en, this message translates to:
  /// **'Password & Security'**
  String get provPrivacySecurity;

  /// No description provided for @provLogout.
  ///
  /// In en, this message translates to:
  /// **'Logout'**
  String get provLogout;

  /// No description provided for @provAddMedication.
  ///
  /// In en, this message translates to:
  /// **'Add Medication'**
  String get provAddMedication;

  /// No description provided for @provAddAppointment.
  ///
  /// In en, this message translates to:
  /// **'Add Appointment'**
  String get provAddAppointment;

  /// No description provided for @provAdherence7Days.
  ///
  /// In en, this message translates to:
  /// **'Adherence – Last 7 Days'**
  String get provAdherence7Days;

  /// No description provided for @provMedicationPlans.
  ///
  /// In en, this message translates to:
  /// **'Medication Plans'**
  String get provMedicationPlans;

  /// No description provided for @provNoMedicationPlans.
  ///
  /// In en, this message translates to:
  /// **'No medication plans yet.'**
  String get provNoMedicationPlans;

  /// No description provided for @provAddNewPatient.
  ///
  /// In en, this message translates to:
  /// **'Add New Patient'**
  String get provAddNewPatient;

  /// No description provided for @provEnterPatientIdDesc.
  ///
  /// In en, this message translates to:
  /// **'Enter the unique Patient ID to link them to your account.'**
  String get provEnterPatientIdDesc;

  /// No description provided for @provPatientIdLabel.
  ///
  /// In en, this message translates to:
  /// **'Patient ID'**
  String get provPatientIdLabel;

  /// No description provided for @provEnterPatientIdHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. 1, 2, 3'**
  String get provEnterPatientIdHint;

  /// No description provided for @pendingRequests.
  ///
  /// In en, this message translates to:
  /// **'Pending Requests'**
  String get pendingRequests;

  /// No description provided for @approveRequest.
  ///
  /// In en, this message translates to:
  /// **'Approve'**
  String get approveRequest;

  /// No description provided for @rejectRequest.
  ///
  /// In en, this message translates to:
  /// **'Reject'**
  String get rejectRequest;

  /// No description provided for @caregiverPendingApproval.
  ///
  /// In en, this message translates to:
  /// **'Waiting for Patient Approval'**
  String get caregiverPendingApproval;

  /// No description provided for @caregiverPendingDesc.
  ///
  /// In en, this message translates to:
  /// **'Your request was sent. The patient will approve or reject it.'**
  String get caregiverPendingDesc;

  /// No description provided for @requestSent.
  ///
  /// In en, this message translates to:
  /// **'Request Sent'**
  String get requestSent;

  /// No description provided for @noInviteCode.
  ///
  /// In en, this message translates to:
  /// **'No Invite Code'**
  String get noInviteCode;

  /// No description provided for @refreshStatus.
  ///
  /// In en, this message translates to:
  /// **'Refresh Status'**
  String get refreshStatus;

  /// No description provided for @addCaregiver.
  ///
  /// In en, this message translates to:
  /// **'Add Caregiver'**
  String get addCaregiver;

  /// No description provided for @joinCaregiver.
  ///
  /// In en, this message translates to:
  /// **'Join as Caregiver'**
  String get joinCaregiver;

  /// No description provided for @addCaregiverDesc.
  ///
  /// In en, this message translates to:
  /// **'Enter the caregiver\'s Patient ID to invite them to monitor you.'**
  String get addCaregiverDesc;

  /// No description provided for @joinCaregiverDesc.
  ///
  /// In en, this message translates to:
  /// **'Enter the patient\'s Patient ID to request to monitor them.'**
  String get joinCaregiverDesc;

  /// No description provided for @enterPatientIdLabel.
  ///
  /// In en, this message translates to:
  /// **'Patient ID'**
  String get enterPatientIdLabel;

  /// No description provided for @enterPatientIdHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. 1, 2, 3'**
  String get enterPatientIdHint;

  /// No description provided for @sendRequest.
  ///
  /// In en, this message translates to:
  /// **'Send Request'**
  String get sendRequest;

  /// No description provided for @myActiveLinks.
  ///
  /// In en, this message translates to:
  /// **'My Caregivers'**
  String get myActiveLinks;

  /// No description provided for @caringForLinks.
  ///
  /// In en, this message translates to:
  /// **'Patients I\'m Caring For'**
  String get caringForLinks;

  /// No description provided for @noLinkedCaregivers.
  ///
  /// In en, this message translates to:
  /// **'No caregivers linked yet.'**
  String get noLinkedCaregivers;

  /// No description provided for @noLinkedPatients.
  ///
  /// In en, this message translates to:
  /// **'No patients linked yet.'**
  String get noLinkedPatients;

  /// No description provided for @caregiverSummary.
  ///
  /// In en, this message translates to:
  /// **'Patient Summary'**
  String get caregiverSummary;

  /// No description provided for @someoneCaregiverRequest.
  ///
  /// In en, this message translates to:
  /// **'Wants to be your caregiver'**
  String get someoneCaregiverRequest;

  /// No description provided for @someoneCareForRequest.
  ///
  /// In en, this message translates to:
  /// **'Invited you to care for them'**
  String get someoneCareForRequest;

  /// No description provided for @removeLink.
  ///
  /// In en, this message translates to:
  /// **'Remove'**
  String get removeLink;

  /// No description provided for @viewSummary.
  ///
  /// In en, this message translates to:
  /// **'View Summary'**
  String get viewSummary;

  /// No description provided for @selectLanguage.
  ///
  /// In en, this message translates to:
  /// **'Select Your Language'**
  String get selectLanguage;

  /// No description provided for @forgotPassword.
  ///
  /// In en, this message translates to:
  /// **'Forgot Password?'**
  String get forgotPassword;

  /// No description provided for @resetYourPassword.
  ///
  /// In en, this message translates to:
  /// **'Reset Your Password'**
  String get resetYourPassword;

  /// No description provided for @enterRegisteredEmail.
  ///
  /// In en, this message translates to:
  /// **'Email Address'**
  String get enterRegisteredEmail;

  /// No description provided for @registeredEmailHint.
  ///
  /// In en, this message translates to:
  /// **'Enter the email address you used to register'**
  String get registeredEmailHint;

  /// No description provided for @sendResetLink.
  ///
  /// In en, this message translates to:
  /// **'Send Reset Code'**
  String get sendResetLink;

  /// No description provided for @checkYourEmail.
  ///
  /// In en, this message translates to:
  /// **'Check Your Email'**
  String get checkYourEmail;

  /// No description provided for @resetLinkSentDesc.
  ///
  /// In en, this message translates to:
  /// **'A 6-digit reset code has been sent to {email}. Enter it below to continue.'**
  String resetLinkSentDesc(String email);

  /// No description provided for @createNewPassword.
  ///
  /// In en, this message translates to:
  /// **'Create New Password'**
  String get createNewPassword;

  /// No description provided for @passwordsDoNotMatch.
  ///
  /// In en, this message translates to:
  /// **'Passwords do not match'**
  String get passwordsDoNotMatch;

  /// No description provided for @updatePassword.
  ///
  /// In en, this message translates to:
  /// **'Update Password'**
  String get updatePassword;

  /// No description provided for @provRemovePatient.
  ///
  /// In en, this message translates to:
  /// **'Remove Patient'**
  String get provRemovePatient;

  /// No description provided for @provRemovePatientBody.
  ///
  /// In en, this message translates to:
  /// **'This will only remove this patient from your linked list. Their account, profile, and medical data will not be affected.'**
  String get provRemovePatientBody;

  /// No description provided for @provPatientUnlinked.
  ///
  /// In en, this message translates to:
  /// **'Patient removed from your list.'**
  String get provPatientUnlinked;

  /// No description provided for @provEditMedication.
  ///
  /// In en, this message translates to:
  /// **'Edit Medication'**
  String get provEditMedication;

  /// No description provided for @provDeleteMedication.
  ///
  /// In en, this message translates to:
  /// **'Delete Plan'**
  String get provDeleteMedication;

  /// No description provided for @provDeleteMedicationBody.
  ///
  /// In en, this message translates to:
  /// **'This will permanently remove the medication plan and all its scheduled doses.'**
  String get provDeleteMedicationBody;

  /// No description provided for @provMedicationDeleted.
  ///
  /// In en, this message translates to:
  /// **'Medication plan deleted.'**
  String get provMedicationDeleted;

  /// No description provided for @provMedicationUpdated.
  ///
  /// In en, this message translates to:
  /// **'Medication plan updated.'**
  String get provMedicationUpdated;

  /// No description provided for @provEditAppointment.
  ///
  /// In en, this message translates to:
  /// **'Edit Appointment'**
  String get provEditAppointment;

  /// No description provided for @provDeleteAppointment.
  ///
  /// In en, this message translates to:
  /// **'Delete Appointment'**
  String get provDeleteAppointment;

  /// No description provided for @provDeleteAppointmentBody.
  ///
  /// In en, this message translates to:
  /// **'This will permanently remove this appointment.'**
  String get provDeleteAppointmentBody;

  /// No description provided for @provAppointmentDeleted.
  ///
  /// In en, this message translates to:
  /// **'Appointment deleted.'**
  String get provAppointmentDeleted;

  /// No description provided for @provAppointmentUpdated.
  ///
  /// In en, this message translates to:
  /// **'Appointment updated.'**
  String get provAppointmentUpdated;

  /// No description provided for @provConditionNone.
  ///
  /// In en, this message translates to:
  /// **'No condition'**
  String get provConditionNone;

  /// No description provided for @provConditionBeforeMeal.
  ///
  /// In en, this message translates to:
  /// **'Before meal'**
  String get provConditionBeforeMeal;

  /// No description provided for @provConditionAfterMeal.
  ///
  /// In en, this message translates to:
  /// **'After meal'**
  String get provConditionAfterMeal;

  /// No description provided for @provConditionBeforeSleep.
  ///
  /// In en, this message translates to:
  /// **'Before sleep'**
  String get provConditionBeforeSleep;

  /// No description provided for @provConditionMorning.
  ///
  /// In en, this message translates to:
  /// **'Morning'**
  String get provConditionMorning;

  /// No description provided for @provConditionEvening.
  ///
  /// In en, this message translates to:
  /// **'Evening'**
  String get provConditionEvening;

  /// No description provided for @bsMethod.
  ///
  /// In en, this message translates to:
  /// **'Method'**
  String get bsMethod;

  /// No description provided for @bsContext.
  ///
  /// In en, this message translates to:
  /// **'Context'**
  String get bsContext;

  /// No description provided for @readingDateTime.
  ///
  /// In en, this message translates to:
  /// **'Reading Date & Time'**
  String get readingDateTime;

  /// No description provided for @readingDateTimeNow.
  ///
  /// In en, this message translates to:
  /// **'Now (tap to change)'**
  String get readingDateTimeNow;

  /// No description provided for @weightGoalTitle.
  ///
  /// In en, this message translates to:
  /// **'Weight Goal'**
  String get weightGoalTitle;

  /// No description provided for @weightGoalNotSet.
  ///
  /// In en, this message translates to:
  /// **'No goal set. Tap + to add a goal.'**
  String get weightGoalNotSet;

  /// No description provided for @weightGoalSaved.
  ///
  /// In en, this message translates to:
  /// **'Weight goal saved.'**
  String get weightGoalSaved;

  /// No description provided for @weightRemaining.
  ///
  /// In en, this message translates to:
  /// **'Remaining'**
  String get weightRemaining;

  /// No description provided for @saveGoal.
  ///
  /// In en, this message translates to:
  /// **'Save Goal'**
  String get saveGoal;

  /// No description provided for @noMedToday.
  ///
  /// In en, this message translates to:
  /// **'No medications scheduled for today'**
  String get noMedToday;

  /// No description provided for @changeStatus.
  ///
  /// In en, this message translates to:
  /// **'Change'**
  String get changeStatus;

  /// No description provided for @provWelcome.
  ///
  /// In en, this message translates to:
  /// **'Welcome, {name}'**
  String provWelcome(String name);

  /// No description provided for @provPatientsTotal.
  ///
  /// In en, this message translates to:
  /// **'{count} total'**
  String provPatientsTotal(int count);

  /// No description provided for @noAppointmentsScheduled.
  ///
  /// In en, this message translates to:
  /// **'No appointments scheduled'**
  String get noAppointmentsScheduled;

  /// No description provided for @deleteAccount.
  ///
  /// In en, this message translates to:
  /// **'Delete Account'**
  String get deleteAccount;

  /// No description provided for @deleteAccountWarning.
  ///
  /// In en, this message translates to:
  /// **'This action is permanent and cannot be undone. All your data will be deleted.'**
  String get deleteAccountWarning;

  /// No description provided for @deleteAccountPasswordLabel.
  ///
  /// In en, this message translates to:
  /// **'Enter your password to confirm'**
  String get deleteAccountPasswordLabel;

  /// No description provided for @deleteAccountConfirmBtn.
  ///
  /// In en, this message translates to:
  /// **'Delete My Account'**
  String get deleteAccountConfirmBtn;

  /// No description provided for @deleteAccountWrongPassword.
  ///
  /// In en, this message translates to:
  /// **'Incorrect password. Please try again.'**
  String get deleteAccountWrongPassword;

  /// No description provided for @deleteAccountDeleting.
  ///
  /// In en, this message translates to:
  /// **'Deleting account...'**
  String get deleteAccountDeleting;

  /// No description provided for @deleteAccountError.
  ///
  /// In en, this message translates to:
  /// **'Failed to delete account. Please try again.'**
  String get deleteAccountError;

  /// No description provided for @settingsHelp.
  ///
  /// In en, this message translates to:
  /// **'Help'**
  String get settingsHelp;

  /// No description provided for @settingsPrivacy.
  ///
  /// In en, this message translates to:
  /// **'Privacy Policy'**
  String get settingsPrivacy;

  /// No description provided for @settingsTerms.
  ///
  /// In en, this message translates to:
  /// **'Terms & Conditions'**
  String get settingsTerms;

  /// No description provided for @alertSkipCount.
  ///
  /// In en, this message translates to:
  /// **'{count} doses skipped today'**
  String alertSkipCount(int count);

  /// No description provided for @patientNavReport.
  ///
  /// In en, this message translates to:
  /// **'Report'**
  String get patientNavReport;

  /// No description provided for @patientNavHome.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get patientNavHome;

  /// No description provided for @patientNavHealth.
  ///
  /// In en, this message translates to:
  /// **'Health'**
  String get patientNavHealth;

  /// No description provided for @patientNavAppointments.
  ///
  /// In en, this message translates to:
  /// **'Schedule'**
  String get patientNavAppointments;

  /// No description provided for @apptTypeGeneral.
  ///
  /// In en, this message translates to:
  /// **'General Checkup'**
  String get apptTypeGeneral;

  /// No description provided for @apptTypeFollowUp.
  ///
  /// In en, this message translates to:
  /// **'Follow-up'**
  String get apptTypeFollowUp;

  /// No description provided for @apptTypeConsultation.
  ///
  /// In en, this message translates to:
  /// **'Consultation'**
  String get apptTypeConsultation;

  /// No description provided for @apptTypeLabResults.
  ///
  /// In en, this message translates to:
  /// **'Lab Results'**
  String get apptTypeLabResults;

  /// No description provided for @apptTypeEmergency.
  ///
  /// In en, this message translates to:
  /// **'Emergency'**
  String get apptTypeEmergency;

  /// No description provided for @changeEmail.
  ///
  /// In en, this message translates to:
  /// **'Change Email'**
  String get changeEmail;

  /// No description provided for @newEmailAddress.
  ///
  /// In en, this message translates to:
  /// **'New Email Address'**
  String get newEmailAddress;

  /// No description provided for @sendVerificationCode.
  ///
  /// In en, this message translates to:
  /// **'Send Code'**
  String get sendVerificationCode;

  /// No description provided for @emailCodeSent.
  ///
  /// In en, this message translates to:
  /// **'A verification code was sent to {email}'**
  String emailCodeSent(String email);

  /// No description provided for @enterCodeLabel.
  ///
  /// In en, this message translates to:
  /// **'Enter verification code'**
  String get enterCodeLabel;

  /// No description provided for @verifyAndUpdate.
  ///
  /// In en, this message translates to:
  /// **'Verify & Update Email'**
  String get verifyAndUpdate;

  /// No description provided for @emailUpdatedSuccess.
  ///
  /// In en, this message translates to:
  /// **'Email updated successfully'**
  String get emailUpdatedSuccess;

  /// No description provided for @cancelLabel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancelLabel;

  /// No description provided for @editAction.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get editAction;

  /// No description provided for @accountDetails.
  ///
  /// In en, this message translates to:
  /// **'Account Details'**
  String get accountDetails;

  /// No description provided for @nameUpdatedSuccess.
  ///
  /// In en, this message translates to:
  /// **'Name updated successfully.'**
  String get nameUpdatedSuccess;

  /// No description provided for @verifyCurrentEmailTitle.
  ///
  /// In en, this message translates to:
  /// **'Verify Current Email'**
  String get verifyCurrentEmailTitle;

  /// No description provided for @currentEmailCodeSentDesc.
  ///
  /// In en, this message translates to:
  /// **'A code was sent to {email}. Enter it to confirm you own this account.'**
  String currentEmailCodeSentDesc(String email);

  /// No description provided for @verifyAndContinue.
  ///
  /// In en, this message translates to:
  /// **'Verify & Continue'**
  String get verifyAndContinue;

  /// No description provided for @enterNewEmailTitle.
  ///
  /// In en, this message translates to:
  /// **'Enter New Email'**
  String get enterNewEmailTitle;

  /// No description provided for @verifyNewEmailTitle.
  ///
  /// In en, this message translates to:
  /// **'Verify New Email'**
  String get verifyNewEmailTitle;

  /// No description provided for @newEmailCodeSentDesc.
  ///
  /// In en, this message translates to:
  /// **'A code was sent to {email}. Enter it to complete the change.'**
  String newEmailCodeSentDesc(String email);

  /// No description provided for @useDifferentEmail.
  ///
  /// In en, this message translates to:
  /// **'Use a different email'**
  String get useDifferentEmail;

  /// No description provided for @emailChangeLinkSentDesc.
  ///
  /// In en, this message translates to:
  /// **'A confirmation link was sent to {email}. Open it from that device to confirm your new address.'**
  String emailChangeLinkSentDesc(String email);

  /// No description provided for @multiRoleSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Your account has multiple roles. Choose how to continue.'**
  String get multiRoleSubtitle;

  /// No description provided for @passwordChangedSuccess.
  ///
  /// In en, this message translates to:
  /// **'Password changed successfully.'**
  String get passwordChangedSuccess;

  /// No description provided for @age.
  ///
  /// In en, this message translates to:
  /// **'Age'**
  String get age;

  /// No description provided for @years.
  ///
  /// In en, this message translates to:
  /// **'years'**
  String get years;

  /// No description provided for @completeProfile.
  ///
  /// In en, this message translates to:
  /// **'Complete Profile'**
  String get completeProfile;

  /// No description provided for @completeProfileSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Please complete your personal information before continuing.'**
  String get completeProfileSubtitle;

  /// No description provided for @regPatientTitle.
  ///
  /// In en, this message translates to:
  /// **'Join Jurah'**
  String get regPatientTitle;

  /// No description provided for @regPatientSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Create a patient account to manage your health.'**
  String get regPatientSubtitle;

  /// No description provided for @regNameHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. Ahmed Ali'**
  String get regNameHint;

  /// No description provided for @regEmailHint.
  ///
  /// In en, this message translates to:
  /// **'Enter your email address'**
  String get regEmailHint;

  /// No description provided for @regPasswordHint.
  ///
  /// In en, this message translates to:
  /// **'Create a strong password'**
  String get regPasswordHint;

  /// No description provided for @regConfirmPasswordHint.
  ///
  /// In en, this message translates to:
  /// **'Re-enter your password'**
  String get regConfirmPasswordHint;

  /// No description provided for @regProviderTitle.
  ///
  /// In en, this message translates to:
  /// **'Provider Registration'**
  String get regProviderTitle;

  /// No description provided for @regProviderHeadline.
  ///
  /// In en, this message translates to:
  /// **'Join as a Provider'**
  String get regProviderHeadline;

  /// No description provided for @regProviderSubtitle.
  ///
  /// In en, this message translates to:
  /// **'We will review your credentials before granting access.'**
  String get regProviderSubtitle;

  /// No description provided for @regProviderNameHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. Dr. Sarah Ahmed'**
  String get regProviderNameHint;

  /// No description provided for @regLicenseNumber.
  ///
  /// In en, this message translates to:
  /// **'License Number'**
  String get regLicenseNumber;

  /// No description provided for @regLicenseHint.
  ///
  /// In en, this message translates to:
  /// **'Enter your medical license number'**
  String get regLicenseHint;

  /// No description provided for @regSubmitApplication.
  ///
  /// In en, this message translates to:
  /// **'Submit Application'**
  String get regSubmitApplication;

  /// No description provided for @otpVerifyEmailTitle.
  ///
  /// In en, this message translates to:
  /// **'Verify Email'**
  String get otpVerifyEmailTitle;

  /// No description provided for @otpSentCodeTo.
  ///
  /// In en, this message translates to:
  /// **'We sent a 6-digit verification code to:'**
  String get otpSentCodeTo;

  /// No description provided for @otpDidntReceive.
  ///
  /// In en, this message translates to:
  /// **'Didn\'t receive the code? '**
  String get otpDidntReceive;

  /// No description provided for @otpResend.
  ///
  /// In en, this message translates to:
  /// **'Resend'**
  String get otpResend;

  /// No description provided for @otpResendSuccess.
  ///
  /// In en, this message translates to:
  /// **'A new code has been sent to {email}.'**
  String otpResendSuccess(String email);

  /// No description provided for @otpResendFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed to resend. Please try again.'**
  String get otpResendFailed;

  /// No description provided for @pwStrengthWeak.
  ///
  /// In en, this message translates to:
  /// **'Weak'**
  String get pwStrengthWeak;

  /// No description provided for @pwStrengthMedium.
  ///
  /// In en, this message translates to:
  /// **'Medium'**
  String get pwStrengthMedium;

  /// No description provided for @pwStrengthStrong.
  ///
  /// In en, this message translates to:
  /// **'Strong'**
  String get pwStrengthStrong;

  /// No description provided for @pwStrengthHint.
  ///
  /// In en, this message translates to:
  /// **'Use 8+ chars, upper/lower & numbers'**
  String get pwStrengthHint;

  /// No description provided for @bsStatusCriticalLow.
  ///
  /// In en, this message translates to:
  /// **'Critical Low'**
  String get bsStatusCriticalLow;

  /// No description provided for @bsStatusLow.
  ///
  /// In en, this message translates to:
  /// **'Low'**
  String get bsStatusLow;

  /// No description provided for @bsStatusNormal.
  ///
  /// In en, this message translates to:
  /// **'Normal'**
  String get bsStatusNormal;

  /// No description provided for @bsStatusElevated.
  ///
  /// In en, this message translates to:
  /// **'Elevated'**
  String get bsStatusElevated;

  /// No description provided for @bsStatusHigh.
  ///
  /// In en, this message translates to:
  /// **'High'**
  String get bsStatusHigh;

  /// No description provided for @bsStatusCriticalHigh.
  ///
  /// In en, this message translates to:
  /// **'Critical High'**
  String get bsStatusCriticalHigh;

  /// No description provided for @bsRecCriticalLow.
  ///
  /// In en, this message translates to:
  /// **'Critically low blood sugar. Seek immediate medical attention.'**
  String get bsRecCriticalLow;

  /// No description provided for @bsRecLow.
  ///
  /// In en, this message translates to:
  /// **'Blood sugar is low. Have a fast-acting carbohydrate and recheck soon.'**
  String get bsRecLow;

  /// No description provided for @bsRecNormal.
  ///
  /// In en, this message translates to:
  /// **'Blood sugar is within the normal range. Keep it up!'**
  String get bsRecNormal;

  /// No description provided for @bsRecElevated.
  ///
  /// In en, this message translates to:
  /// **'Blood sugar is slightly above target. Monitor your diet and speak with your provider.'**
  String get bsRecElevated;

  /// No description provided for @bsRecHigh.
  ///
  /// In en, this message translates to:
  /// **'Blood sugar is high. Drink water, avoid sugar, and consult your provider.'**
  String get bsRecHigh;

  /// No description provided for @bsRecCriticalHigh.
  ///
  /// In en, this message translates to:
  /// **'Critically high blood sugar. Seek immediate medical attention.'**
  String get bsRecCriticalHigh;

  /// No description provided for @bpStatusLow.
  ///
  /// In en, this message translates to:
  /// **'Low'**
  String get bpStatusLow;

  /// No description provided for @bpStatusNormal.
  ///
  /// In en, this message translates to:
  /// **'Normal'**
  String get bpStatusNormal;

  /// No description provided for @bpStatusElevated.
  ///
  /// In en, this message translates to:
  /// **'Elevated'**
  String get bpStatusElevated;

  /// No description provided for @bpStatusStage1.
  ///
  /// In en, this message translates to:
  /// **'High – Stage 1'**
  String get bpStatusStage1;

  /// No description provided for @bpStatusStage2.
  ///
  /// In en, this message translates to:
  /// **'High – Stage 2'**
  String get bpStatusStage2;

  /// No description provided for @bpStatusCrisis.
  ///
  /// In en, this message translates to:
  /// **'Hypertensive Crisis'**
  String get bpStatusCrisis;

  /// No description provided for @bpRecNormal.
  ///
  /// In en, this message translates to:
  /// **'Blood pressure is within the healthy range. Keep it up!'**
  String get bpRecNormal;

  /// No description provided for @bpRecLow.
  ///
  /// In en, this message translates to:
  /// **'Blood pressure is low. Stay hydrated and consult your provider if symptoms occur.'**
  String get bpRecLow;

  /// No description provided for @bpRecElevated.
  ///
  /// In en, this message translates to:
  /// **'Blood pressure is slightly elevated. Reduce sodium and monitor regularly.'**
  String get bpRecElevated;

  /// No description provided for @bpRecStage1.
  ///
  /// In en, this message translates to:
  /// **'Stage 1 hypertension. Lifestyle changes and medical consultation are recommended.'**
  String get bpRecStage1;

  /// No description provided for @bpRecStage2.
  ///
  /// In en, this message translates to:
  /// **'Stage 2 hypertension. Consult your provider promptly for treatment.'**
  String get bpRecStage2;

  /// No description provided for @bpRecCrisis.
  ///
  /// In en, this message translates to:
  /// **'Hypertensive crisis. Seek emergency medical care immediately.'**
  String get bpRecCrisis;

  /// No description provided for @bpRecOutOfRange.
  ///
  /// In en, this message translates to:
  /// **'Blood pressure is out of the normal range. Monitor closely and consult your provider.'**
  String get bpRecOutOfRange;

  /// No description provided for @bpRecCritical.
  ///
  /// In en, this message translates to:
  /// **'Critically abnormal blood pressure. Seek immediate medical attention.'**
  String get bpRecCritical;

  /// No description provided for @noReportYet.
  ///
  /// In en, this message translates to:
  /// **'No report data yet.'**
  String get noReportYet;

  /// No description provided for @previousReadings.
  ///
  /// In en, this message translates to:
  /// **'Previous Readings'**
  String get previousReadings;

  /// No description provided for @nextCheckLabel.
  ///
  /// In en, this message translates to:
  /// **'Next check: {date}'**
  String nextCheckLabel(String date);

  /// No description provided for @noBloodSugarReadings.
  ///
  /// In en, this message translates to:
  /// **'No blood sugar readings yet.'**
  String get noBloodSugarReadings;

  /// No description provided for @noBloodPressureReadings.
  ///
  /// In en, this message translates to:
  /// **'No blood pressure readings yet.'**
  String get noBloodPressureReadings;

  /// No description provided for @totalDosesThisWeek.
  ///
  /// In en, this message translates to:
  /// **'Total doses this week'**
  String get totalDosesThisWeek;

  /// No description provided for @allMedications.
  ///
  /// In en, this message translates to:
  /// **'All Medications'**
  String get allMedications;

  /// No description provided for @noAdherenceData.
  ///
  /// In en, this message translates to:
  /// **'No adherence data yet.'**
  String get noAdherenceData;

  /// No description provided for @adherenceOnTrack.
  ///
  /// In en, this message translates to:
  /// **'On Track'**
  String get adherenceOnTrack;

  /// No description provided for @adherenceNeedsAttention.
  ///
  /// In en, this message translates to:
  /// **'Needs Attention'**
  String get adherenceNeedsAttention;

  /// No description provided for @adherenceBelowTarget.
  ///
  /// In en, this message translates to:
  /// **'Below Target'**
  String get adherenceBelowTarget;

  /// No description provided for @enterValidNumber.
  ///
  /// In en, this message translates to:
  /// **'Please enter a valid number.'**
  String get enterValidNumber;

  /// No description provided for @enterValidBpValues.
  ///
  /// In en, this message translates to:
  /// **'Please enter valid blood pressure values.'**
  String get enterValidBpValues;

  /// No description provided for @goalReached.
  ///
  /// In en, this message translates to:
  /// **'Goal reached!'**
  String get goalReached;

  /// No description provided for @systolicHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. 120'**
  String get systolicHint;

  /// No description provided for @diastolicHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. 80'**
  String get diastolicHint;

  /// No description provided for @weightHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. 70'**
  String get weightHint;

  /// No description provided for @editGoalTooltip.
  ///
  /// In en, this message translates to:
  /// **'Edit goal'**
  String get editGoalTooltip;

  /// No description provided for @setGoalTooltip.
  ///
  /// In en, this message translates to:
  /// **'Set goal'**
  String get setGoalTooltip;

  /// No description provided for @mmoll.
  ///
  /// In en, this message translates to:
  /// **'mmol/L'**
  String get mmoll;

  /// No description provided for @unitLb.
  ///
  /// In en, this message translates to:
  /// **'lb'**
  String get unitLb;

  /// No description provided for @bsMethodFingerstick.
  ///
  /// In en, this message translates to:
  /// **'Fingerstick'**
  String get bsMethodFingerstick;

  /// No description provided for @bsMethodCGM.
  ///
  /// In en, this message translates to:
  /// **'CGM'**
  String get bsMethodCGM;

  /// No description provided for @bsMethodLabTest.
  ///
  /// In en, this message translates to:
  /// **'Lab Test'**
  String get bsMethodLabTest;

  /// No description provided for @bsContextFasting.
  ///
  /// In en, this message translates to:
  /// **'Fasting'**
  String get bsContextFasting;

  /// No description provided for @bsContextBeforeBreakfast.
  ///
  /// In en, this message translates to:
  /// **'Before Breakfast'**
  String get bsContextBeforeBreakfast;

  /// No description provided for @bsContextAfterBreakfast.
  ///
  /// In en, this message translates to:
  /// **'After Breakfast'**
  String get bsContextAfterBreakfast;

  /// No description provided for @bsContextBeforeLunch.
  ///
  /// In en, this message translates to:
  /// **'Before Lunch'**
  String get bsContextBeforeLunch;

  /// No description provided for @bsContextAfterLunch.
  ///
  /// In en, this message translates to:
  /// **'After Lunch'**
  String get bsContextAfterLunch;

  /// No description provided for @bsContextBeforeDinner.
  ///
  /// In en, this message translates to:
  /// **'Before Dinner'**
  String get bsContextBeforeDinner;

  /// No description provided for @bsContextAfterDinner.
  ///
  /// In en, this message translates to:
  /// **'After Dinner'**
  String get bsContextAfterDinner;

  /// No description provided for @bsContextBedtime.
  ///
  /// In en, this message translates to:
  /// **'Bedtime'**
  String get bsContextBedtime;

  /// No description provided for @bsContextRandom.
  ///
  /// In en, this message translates to:
  /// **'Random'**
  String get bsContextRandom;

  /// No description provided for @allDosesToday.
  ///
  /// In en, this message translates to:
  /// **'All Doses Today'**
  String get allDosesToday;

  /// No description provided for @noDosesToday.
  ///
  /// In en, this message translates to:
  /// **'No doses scheduled for today.'**
  String get noDosesToday;

  /// No description provided for @pending.
  ///
  /// In en, this message translates to:
  /// **'Pending'**
  String get pending;

  /// No description provided for @linkedSince.
  ///
  /// In en, this message translates to:
  /// **'Linked since {date}'**
  String linkedSince(String date);

  /// No description provided for @patientLabel.
  ///
  /// In en, this message translates to:
  /// **'Patient #{id}'**
  String patientLabel(String id);

  /// No description provided for @durationDays.
  ///
  /// In en, this message translates to:
  /// **'Days'**
  String get durationDays;

  /// No description provided for @durationWeeks.
  ///
  /// In en, this message translates to:
  /// **'Weeks'**
  String get durationWeeks;

  /// No description provided for @durationMonths.
  ///
  /// In en, this message translates to:
  /// **'Months'**
  String get durationMonths;

  /// No description provided for @addMedicationPlanTitle.
  ///
  /// In en, this message translates to:
  /// **'Add Medication Plan'**
  String get addMedicationPlanTitle;

  /// No description provided for @medicationCreatedSuccess.
  ///
  /// In en, this message translates to:
  /// **'Medication plan created successfully.'**
  String get medicationCreatedSuccess;

  /// No description provided for @bloodSugarReadings.
  ///
  /// In en, this message translates to:
  /// **'Blood Sugar Readings'**
  String get bloodSugarReadings;

  /// No description provided for @bloodPressureReadings.
  ///
  /// In en, this message translates to:
  /// **'Blood Pressure Readings'**
  String get bloodPressureReadings;

  /// No description provided for @takenLabel.
  ///
  /// In en, this message translates to:
  /// **'Taken'**
  String get takenLabel;

  /// No description provided for @skippedLabel.
  ///
  /// In en, this message translates to:
  /// **'Skipped'**
  String get skippedLabel;

  /// No description provided for @missedLabel.
  ///
  /// In en, this message translates to:
  /// **'Missed'**
  String get missedLabel;

  /// No description provided for @medBasicInfo.
  ///
  /// In en, this message translates to:
  /// **'Medication Basic Info'**
  String get medBasicInfo;

  /// No description provided for @medPlanDetails.
  ///
  /// In en, this message translates to:
  /// **'Medication Plan Details'**
  String get medPlanDetails;

  /// No description provided for @medMedicationName.
  ///
  /// In en, this message translates to:
  /// **'Medication Name'**
  String get medMedicationName;

  /// No description provided for @medMedicationNameHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. Paracetamol'**
  String get medMedicationNameHint;

  /// No description provided for @medMedicationType.
  ///
  /// In en, this message translates to:
  /// **'Medication Type'**
  String get medMedicationType;

  /// No description provided for @medTypeInjection.
  ///
  /// In en, this message translates to:
  /// **'Injection'**
  String get medTypeInjection;

  /// No description provided for @medTypeLiquid.
  ///
  /// In en, this message translates to:
  /// **'Liquid'**
  String get medTypeLiquid;

  /// No description provided for @medTypePills.
  ///
  /// In en, this message translates to:
  /// **'Pills / Tabs'**
  String get medTypePills;

  /// No description provided for @medTypeInhaler.
  ///
  /// In en, this message translates to:
  /// **'Inhaler / Spray'**
  String get medTypeInhaler;

  /// No description provided for @medAmount.
  ///
  /// In en, this message translates to:
  /// **'Amount'**
  String get medAmount;

  /// No description provided for @medAmountHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. 500'**
  String get medAmountHint;

  /// No description provided for @medUnit.
  ///
  /// In en, this message translates to:
  /// **'Unit'**
  String get medUnit;

  /// No description provided for @medFrequencyPerDay.
  ///
  /// In en, this message translates to:
  /// **'Frequency per day'**
  String get medFrequencyPerDay;

  /// No description provided for @medTimesPerDay.
  ///
  /// In en, this message translates to:
  /// **'{count} times per day'**
  String medTimesPerDay(int count);

  /// No description provided for @medScheduleTimesOpt.
  ///
  /// In en, this message translates to:
  /// **'Schedule Times (Optional)'**
  String get medScheduleTimesOpt;

  /// No description provided for @medSelectTime.
  ///
  /// In en, this message translates to:
  /// **'Select Time'**
  String get medSelectTime;

  /// No description provided for @medCondition.
  ///
  /// In en, this message translates to:
  /// **'Condition'**
  String get medCondition;

  /// No description provided for @medDuration.
  ///
  /// In en, this message translates to:
  /// **'Duration'**
  String get medDuration;

  /// No description provided for @medDuration7Days.
  ///
  /// In en, this message translates to:
  /// **'7 Days'**
  String get medDuration7Days;

  /// No description provided for @medDuration2Weeks.
  ///
  /// In en, this message translates to:
  /// **'2 Weeks'**
  String get medDuration2Weeks;

  /// No description provided for @medDuration1Month.
  ///
  /// In en, this message translates to:
  /// **'1 Month'**
  String get medDuration1Month;

  /// No description provided for @medDurationCustom.
  ///
  /// In en, this message translates to:
  /// **'Custom'**
  String get medDurationCustom;

  /// No description provided for @medDurationValue.
  ///
  /// In en, this message translates to:
  /// **'Value'**
  String get medDurationValue;

  /// No description provided for @medInjectionSiteOpt.
  ///
  /// In en, this message translates to:
  /// **'Injection Sites (Optional)'**
  String get medInjectionSiteOpt;

  /// No description provided for @medInjectionSiteHint.
  ///
  /// In en, this message translates to:
  /// **'Select one or more sites in order. They will rotate across doses.'**
  String get medInjectionSiteHint;

  /// No description provided for @medInjRightArm.
  ///
  /// In en, this message translates to:
  /// **'Right Arm'**
  String get medInjRightArm;

  /// No description provided for @medInjLeftArm.
  ///
  /// In en, this message translates to:
  /// **'Left Arm'**
  String get medInjLeftArm;

  /// No description provided for @medInjRightLeg.
  ///
  /// In en, this message translates to:
  /// **'Right Leg'**
  String get medInjRightLeg;

  /// No description provided for @medInjLeftLeg.
  ///
  /// In en, this message translates to:
  /// **'Left Leg'**
  String get medInjLeftLeg;

  /// No description provided for @medInjAbdomen.
  ///
  /// In en, this message translates to:
  /// **'Abdomen'**
  String get medInjAbdomen;

  /// No description provided for @medInjSiteLabel.
  ///
  /// In en, this message translates to:
  /// **'Injection site'**
  String get medInjSiteLabel;

  /// No description provided for @medNotesOpt.
  ///
  /// In en, this message translates to:
  /// **'Notes (Optional)'**
  String get medNotesOpt;

  /// No description provided for @medNotesHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. Take with water, avoid sunlight...'**
  String get medNotesHint;

  /// No description provided for @savePrescription.
  ///
  /// In en, this message translates to:
  /// **'Save Prescription'**
  String get savePrescription;

  /// No description provided for @continueAction.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get continueAction;

  /// No description provided for @backAction.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get backAction;

  /// No description provided for @myMedications.
  ///
  /// In en, this message translates to:
  /// **'My Medications'**
  String get myMedications;

  /// No description provided for @testNotification.
  ///
  /// In en, this message translates to:
  /// **'Test Notification'**
  String get testNotification;

  /// No description provided for @endsInDays.
  ///
  /// In en, this message translates to:
  /// **'Ends in {days} days'**
  String endsInDays(int days);

  /// No description provided for @endsToday.
  ///
  /// In en, this message translates to:
  /// **'Ends today'**
  String get endsToday;

  /// No description provided for @oncePerDay.
  ///
  /// In en, this message translates to:
  /// **'1 time / day'**
  String get oncePerDay;

  /// No description provided for @mgUnit.
  ///
  /// In en, this message translates to:
  /// **'mg'**
  String get mgUnit;

  /// No description provided for @doctorPrefix.
  ///
  /// In en, this message translates to:
  /// **'Dr.'**
  String get doctorPrefix;

  /// No description provided for @flexibleTime.
  ///
  /// In en, this message translates to:
  /// **'Flexible time'**
  String get flexibleTime;

  /// No description provided for @medicationOngoing.
  ///
  /// In en, this message translates to:
  /// **'Ongoing'**
  String get medicationOngoing;

  /// No description provided for @medicationCompleted.
  ///
  /// In en, this message translates to:
  /// **'Completed'**
  String get medicationCompleted;

  /// No description provided for @noMedicationPlansYet.
  ///
  /// In en, this message translates to:
  /// **'No medication plans yet'**
  String get noMedicationPlansYet;

  /// No description provided for @validEmailRequired.
  ///
  /// In en, this message translates to:
  /// **'Email is required'**
  String get validEmailRequired;

  /// No description provided for @validEmailInvalid.
  ///
  /// In en, this message translates to:
  /// **'Invalid email format'**
  String get validEmailInvalid;

  /// No description provided for @validPasswordRequired.
  ///
  /// In en, this message translates to:
  /// **'Password is required'**
  String get validPasswordRequired;

  /// No description provided for @validNameRequired.
  ///
  /// In en, this message translates to:
  /// **'Full name is required'**
  String get validNameRequired;

  /// No description provided for @validLicenseRequired.
  ///
  /// In en, this message translates to:
  /// **'License number is required'**
  String get validLicenseRequired;

  /// No description provided for @validIdentifierRequired.
  ///
  /// In en, this message translates to:
  /// **'Patient ID is required'**
  String get validIdentifierRequired;

  /// No description provided for @validDateRequired.
  ///
  /// In en, this message translates to:
  /// **'Please select a date'**
  String get validDateRequired;

  /// No description provided for @validTimeRequired.
  ///
  /// In en, this message translates to:
  /// **'Please select a time'**
  String get validTimeRequired;

  /// No description provided for @validValueRequired.
  ///
  /// In en, this message translates to:
  /// **'Please enter a value'**
  String get validValueRequired;

  /// No description provided for @validInvalidNumber.
  ///
  /// In en, this message translates to:
  /// **'Please enter a valid number'**
  String get validInvalidNumber;

  /// No description provided for @validValueTooLow.
  ///
  /// In en, this message translates to:
  /// **'Value is too low'**
  String get validValueTooLow;

  /// No description provided for @validValueTooHigh.
  ///
  /// In en, this message translates to:
  /// **'Value is too high'**
  String get validValueTooHigh;

  /// No description provided for @errNoInternet.
  ///
  /// In en, this message translates to:
  /// **'No internet connection. Please check your connection.'**
  String get errNoInternet;

  /// No description provided for @errServerUnreachable.
  ///
  /// In en, this message translates to:
  /// **'Could not connect to server. Please try again.'**
  String get errServerUnreachable;

  /// No description provided for @errSessionExpired.
  ///
  /// In en, this message translates to:
  /// **'Session expired. Please sign in again.'**
  String get errSessionExpired;

  /// No description provided for @errUnexpected.
  ///
  /// In en, this message translates to:
  /// **'An unexpected error occurred. Please try again.'**
  String get errUnexpected;

  /// No description provided for @errFailedToLoad.
  ///
  /// In en, this message translates to:
  /// **'Failed to load data. Please try again.'**
  String get errFailedToLoad;

  /// No description provided for @errFailedToSave.
  ///
  /// In en, this message translates to:
  /// **'Failed to save. Please try again.'**
  String get errFailedToSave;

  /// No description provided for @errIdentifierNotFound.
  ///
  /// In en, this message translates to:
  /// **'Identifier not found. Please check and try again.'**
  String get errIdentifierNotFound;

  /// No description provided for @errProviderPendingApproval.
  ///
  /// In en, this message translates to:
  /// **'Your provider account is pending approval.'**
  String get errProviderPendingApproval;

  /// No description provided for @errIncorrectPassword.
  ///
  /// In en, this message translates to:
  /// **'Incorrect email or password.'**
  String get errIncorrectPassword;

  /// No description provided for @errEmailAlreadyInUse.
  ///
  /// In en, this message translates to:
  /// **'This email is already in use.'**
  String get errEmailAlreadyInUse;

  /// No description provided for @errOtpInvalidOrExpired.
  ///
  /// In en, this message translates to:
  /// **'Verification code is invalid or expired.'**
  String get errOtpInvalidOrExpired;

  /// No description provided for @errLinkAlreadyExists.
  ///
  /// In en, this message translates to:
  /// **'This link already exists.'**
  String get errLinkAlreadyExists;

  /// No description provided for @errLinkFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed to send request. Please try again.'**
  String get errLinkFailed;

  /// No description provided for @addAppointmentTitle.
  ///
  /// In en, this message translates to:
  /// **'Add New Appointment'**
  String get addAppointmentTitle;

  /// No description provided for @editAppointmentTitle.
  ///
  /// In en, this message translates to:
  /// **'Edit Appointment'**
  String get editAppointmentTitle;

  /// No description provided for @schedulingFor.
  ///
  /// In en, this message translates to:
  /// **'Scheduling for'**
  String get schedulingFor;

  /// No description provided for @apptTypeSectionTitle.
  ///
  /// In en, this message translates to:
  /// **'Appointment Type'**
  String get apptTypeSectionTitle;

  /// No description provided for @apptDate.
  ///
  /// In en, this message translates to:
  /// **'Date'**
  String get apptDate;

  /// No description provided for @apptTime.
  ///
  /// In en, this message translates to:
  /// **'Time'**
  String get apptTime;

  /// No description provided for @apptSelectPlaceholder.
  ///
  /// In en, this message translates to:
  /// **'Select'**
  String get apptSelectPlaceholder;

  /// No description provided for @setReminder.
  ///
  /// In en, this message translates to:
  /// **'Set Reminder'**
  String get setReminder;

  /// No description provided for @setReminderSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Get notified before the appointment'**
  String get setReminderSubtitle;

  /// No description provided for @reminderTime.
  ///
  /// In en, this message translates to:
  /// **'Reminder Time'**
  String get reminderTime;

  /// No description provided for @selectTimePlaceholder.
  ///
  /// In en, this message translates to:
  /// **'Select Time'**
  String get selectTimePlaceholder;

  /// No description provided for @apptNotesHint.
  ///
  /// In en, this message translates to:
  /// **'Any special instructions...'**
  String get apptNotesHint;

  /// No description provided for @saveAppointment.
  ///
  /// In en, this message translates to:
  /// **'Save Appointment'**
  String get saveAppointment;

  /// No description provided for @updateAppointment.
  ///
  /// In en, this message translates to:
  /// **'Update Appointment'**
  String get updateAppointment;

  /// No description provided for @apptSavedSuccess.
  ///
  /// In en, this message translates to:
  /// **'Appointment scheduled successfully'**
  String get apptSavedSuccess;

  /// No description provided for @apptUpdatedSuccess.
  ///
  /// In en, this message translates to:
  /// **'Appointment updated successfully'**
  String get apptUpdatedSuccess;

  /// No description provided for @caregiverLogin.
  ///
  /// In en, this message translates to:
  /// **'Caregiver Login'**
  String get caregiverLogin;

  /// No description provided for @signInMonitorPatient.
  ///
  /// In en, this message translates to:
  /// **'Sign in to monitor your patient\'s health.'**
  String get signInMonitorPatient;

  /// No description provided for @regCaregiverTitle.
  ///
  /// In en, this message translates to:
  /// **'Caregiver Registration'**
  String get regCaregiverTitle;

  /// No description provided for @joinAsCaregiverTitle.
  ///
  /// In en, this message translates to:
  /// **'Join as a Caregiver'**
  String get joinAsCaregiverTitle;

  /// No description provided for @joinAsCaregiverSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Create an account to monitor your patient\'s medications and health.'**
  String get joinAsCaregiverSubtitle;

  /// No description provided for @successRequestSentCaregiver.
  ///
  /// In en, this message translates to:
  /// **'Request sent to caregiver.'**
  String get successRequestSentCaregiver;

  /// No description provided for @successRequestSentPatient.
  ///
  /// In en, this message translates to:
  /// **'Request sent to patient.'**
  String get successRequestSentPatient;

  /// No description provided for @successCaregiverApproved.
  ///
  /// In en, this message translates to:
  /// **'Caregiver approved.'**
  String get successCaregiverApproved;

  /// No description provided for @successRequestRejected.
  ///
  /// In en, this message translates to:
  /// **'Request rejected.'**
  String get successRequestRejected;

  /// No description provided for @successLinkRemoved.
  ///
  /// In en, this message translates to:
  /// **'Link removed.'**
  String get successLinkRemoved;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['ar', 'en'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'ar':
      return AppLocalizationsAr();
    case 'en':
      return AppLocalizationsEn();
  }

  throw FlutterError(
      'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
      'an issue with the localizations generation tool. Please file an issue '
      'on GitHub with a reproducible sample app and the gen-l10n configuration '
      'that was used.');
}
