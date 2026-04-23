import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:timezone/data/latest_all.dart' as tz;
import 'package:timezone/timezone.dart' as tz;

import '../models/appointment_model.dart';
import '../models/dose_model.dart';

class NotificationService {
  static final _plugin = FlutterLocalNotificationsPlugin();

  static const _langKey = 'app_language';
  static const _prefPush = 'notif_push';
  static const _prefMed = 'notif_med';
  static const _prefAppt = 'notif_appt';

  static const _channelId = 'jurah_reminders_alarm_v3';
  static const _channelName = 'Jurah Reminders';

  static int _dosePre(String id) => (id.hashCode & 0x7fffffff) % 100000;
  static int _doseAt(String id) =>
      (id.hashCode & 0x7fffffff) % 100000 + 100000;
  static int _patApptPre(String id) =>
      (id.hashCode & 0x7fffffff) % 100000 + 200000;
  static int _patApptAt(String id) =>
      (id.hashCode & 0x7fffffff) % 100000 + 300000;
  static int _provApptPre(String id) =>
      (id.hashCode & 0x7fffffff) % 100000 + 400000;
  static int _provApptAt(String id) =>
      (id.hashCode & 0x7fffffff) % 100000 + 500000;

  static const _bsNextId = 600000;
  static const _weightNextId = 600001;
  static const _testNotificationId = 999999;

  static Future<void> initialize() async {
    tz.initializeTimeZones();

    try {
      final localTz = await FlutterTimezone.getLocalTimezone();
      tz.setLocalLocation(tz.getLocation(localTz.identifier));
      debugPrint('NotificationService: timezone set to ${localTz.identifier}');
    } catch (e, s) {
      debugPrint('NotificationService: timezone init failed: $e');
      debugPrintStack(stackTrace: s);
    }

    const androidSettings = AndroidInitializationSettings('@mipmap/ic_launcher');

    const iosSettings = DarwinInitializationSettings(
      requestAlertPermission: false,
      requestBadgePermission: false,
      requestSoundPermission: false,
    );

    try {
      await _plugin.initialize(
        const InitializationSettings(
          android: androidSettings,
          iOS: iosSettings,
        ),
      );
      debugPrint('NotificationService: plugin initialized');
    } catch (e, s) {
      debugPrint('NotificationService: plugin initialize failed: $e');
      debugPrintStack(stackTrace: s);
    }

    try {
      final ios = _plugin.resolvePlatformSpecificImplementation<
          IOSFlutterLocalNotificationsPlugin>();

      final granted = await ios?.requestPermissions(
        alert: true,
        badge: true,
        sound: true,
      );

      debugPrint('NotificationService: iOS permission granted = $granted');
    } catch (e, s) {
      debugPrint('NotificationService: iOS permission request failed: $e');
      debugPrintStack(stackTrace: s);
    }

    try {
      final android = _plugin.resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin>();

      final notifGranted = await android?.requestNotificationsPermission();
      debugPrint(
        'NotificationService: Android notification permission granted = $notifGranted',
      );

      final exactAlarmGranted = await android?.requestExactAlarmsPermission();
      debugPrint(
        'NotificationService: Android exact alarm permission granted = $exactAlarmGranted',
      );

      const channel = AndroidNotificationChannel(
        _channelId,
        _channelName,
        description: 'Jurah reminders with custom sound',
        importance: Importance.max,
        playSound: true,
        sound: RawResourceAndroidNotificationSound('alarm'),
        enableVibration: true,
      );

      await android?.createNotificationChannel(channel);
      debugPrint('NotificationService: Android channel created');
    } catch (e, s) {
      debugPrint('NotificationService: Android permission/channel failed: $e');
      debugPrintStack(stackTrace: s);
    }
  }

  static Future<bool> isPushEnabled() async =>
      (await SharedPreferences.getInstance()).getBool(_prefPush) ?? true;

  static Future<bool> isMedEnabled() async =>
      (await SharedPreferences.getInstance()).getBool(_prefMed) ?? true;

  static Future<bool> isApptEnabled() async =>
      (await SharedPreferences.getInstance()).getBool(_prefAppt) ?? true;

  static Future<void> setPushEnabled(bool v) async =>
      (await SharedPreferences.getInstance()).setBool(_prefPush, v);

  static Future<void> setMedEnabled(bool v) async =>
      (await SharedPreferences.getInstance()).setBool(_prefMed, v);

  static Future<void> setApptEnabled(bool v) async =>
      (await SharedPreferences.getInstance()).setBool(_prefAppt, v);

  static Future<String> _langCode() async =>
      (await SharedPreferences.getInstance()).getString(_langKey) ?? 'en';

  static Future<void> cancelAll() => _plugin.cancelAll();

  static Future<void> _cancelRange(int lo, int hi) async {
    try {
      final pending = await _plugin.pendingNotificationRequests();
      for (final n in pending) {
        if (n.id >= lo && n.id < hi) {
          await _plugin.cancel(n.id);
        }
      }
      debugPrint('NotificationService: cancelled range [$lo, $hi)');
    } catch (e, s) {
      debugPrint('NotificationService: cancel range failed: $e');
      debugPrintStack(stackTrace: s);
    }
  }

  static Future<void> cancelDoseReminders() => _cancelRange(0, 200000);

  static Future<void> cancelPatientApptReminders() =>
      _cancelRange(200000, 400000);

  static Future<void> cancelProviderApptReminders() =>
      _cancelRange(400000, 600000);

  static Future<void> cancelMeasurementReminder(String readingType) =>
      _plugin.cancel(readingType == 'weight' ? _weightNextId : _bsNextId);

  static const _details = NotificationDetails(
    android: AndroidNotificationDetails(
      _channelId,
      _channelName,
      channelDescription: 'Jurah reminders with custom sound',
      importance: Importance.max,
      priority: Priority.high,
      playSound: true,
      sound: RawResourceAndroidNotificationSound('alarm'),
      enableVibration: true,
    ),
    iOS: DarwinNotificationDetails(
      presentAlert: true,
      presentBadge: true,
      presentSound: true,
      sound: 'alarm.aiff',
    ),
  );

  static Future<void> _schedule(
    int id,
    String title,
    String body,
    DateTime when,
  ) async {
    final now = DateTime.now();

    if (when.isBefore(now)) {
      debugPrint(
        'NotificationService: skipped past notification id=$id when=$when now=$now',
      );
      return;
    }

    try {
      final zonedWhen = tz.TZDateTime.from(when, tz.local);

      debugPrint(
        'NotificationService: scheduling id=$id title="$title" body="$body" at=$zonedWhen',
      );

      await _plugin.zonedSchedule(
        id,
        title,
        body,
        zonedWhen,
        _details,
        androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
        uiLocalNotificationDateInterpretation:
            UILocalNotificationDateInterpretation.absoluteTime,
      );

      final pending = await _plugin.pendingNotificationRequests();
      debugPrint(
        'NotificationService: scheduled successfully. pending count = ${pending.length}',
      );
    } catch (e, s) {
      debugPrint('NotificationService: schedule failed for id=$id: $e');
      debugPrintStack(stackTrace: s);
    }
  }

  static Future<void> testNotificationIn10Seconds() async {
    final when = DateTime.now().add(const Duration(seconds: 10));
    await _schedule(
      _testNotificationId,
      'Test Notification',
      'If you see this, local notifications are working.',
      when,
    );
  }

  static Future<void> printPendingNotifications() async {
    try {
      final pending = await _plugin.pendingNotificationRequests();
      debugPrint(
        'NotificationService: pending notifications = ${pending.length}',
      );
      for (final n in pending) {
        debugPrint(
          'Pending -> id=${n.id}, title=${n.title}, body=${n.body}, payload=${n.payload}',
        );
      }
    } catch (e, s) {
      debugPrint(
        'NotificationService: failed to read pending notifications: $e',
      );
      debugPrintStack(stackTrace: s);
    }
  }

  static Future<void> scheduleDoseReminders(List<DoseModel> doses) async {
    if (!await isPushEnabled() || !await isMedEnabled()) {
      debugPrint('NotificationService: dose reminders skipped بسبب الإعدادات');
      return;
    }

    final lang = await _langCode();
    final n = _strings(lang);
    final now = DateTime.now();

    for (final dose in doses) {
      if (!dose.isPending) continue;

      final st = dose.scheduledTime;
      if (st.isBefore(now)) continue;

      final pre = st.subtract(const Duration(minutes: 30));

      if (pre.isAfter(now)) {
        await _schedule(
          _dosePre(dose.id),
          n.dosePreTitle,
          n.dosePreBody(dose.medicationName),
          pre,
        );
      }

      await _schedule(
        _doseAt(dose.id),
        n.doseAtTitle,
        n.doseAtBody(dose.medicationName),
        st,
      );
    }
  }

  static Future<void> schedulePatientApptReminders(
    List<AppointmentModel> appointments,
  ) async {
    if (!await isPushEnabled() || !await isApptEnabled()) {
      debugPrint(
        'NotificationService: patient appointment reminders skipped بسبب الإعدادات',
      );
      return;
    }

    final lang = await _langCode();
    final n = _strings(lang);
    final now = DateTime.now();

    for (final appt in appointments) {
      if (!appt.isUpcoming) continue;

      final st = appt.dateTime;
      final pre = st.subtract(const Duration(hours: 1));

      if (pre.isAfter(now)) {
        await _schedule(
          _patApptPre(appt.id),
          n.apptPreTitle,
          n.apptPreBody,
          pre,
        );
      }

      if (st.isAfter(now)) {
        await _schedule(
          _patApptAt(appt.id),
          n.apptAtTitle,
          n.apptAtBody,
          st,
        );
      }
    }
  }

  static Future<void> scheduleProviderApptReminders(
    List<AppointmentModel> appointments,
  ) async {
    if (!await isPushEnabled()) {
      debugPrint(
        'NotificationService: provider appointment reminders skipped بسبب الإعدادات',
      );
      return;
    }

    final lang = await _langCode();
    final n = _strings(lang);
    final now = DateTime.now();

    for (final appt in appointments) {
      if (!appt.isUpcoming) continue;

      final st = appt.dateTime;
      final pre = st.subtract(const Duration(hours: 1));

      if (pre.isAfter(now)) {
        await _schedule(
          _provApptPre(appt.id),
          n.apptPreTitle,
          n.apptPreBody,
          pre,
        );
      }

      if (st.isAfter(now)) {
        await _schedule(
          _provApptAt(appt.id),
          n.apptAtTitle,
          n.apptAtBody,
          st,
        );
      }
    }
  }

  static Future<void> scheduleMeasurementReminder(
    DateTime when,
    String readingType,
  ) async {
    if (!await isPushEnabled()) {
      debugPrint(
        'NotificationService: measurement reminder skipped بسبب الإعدادات',
      );
      return;
    }

    final lang = await _langCode();
    final n = _strings(lang);
    final id = readingType == 'weight' ? _weightNextId : _bsNextId;

    await _schedule(id, n.measureTitle, n.measureBody(readingType), when);
  }

  static _Strings _strings(String langCode) =>
      langCode == 'ar' ? const _ArStrings() : const _EnStrings();
}

abstract class _Strings {
  String get dosePreTitle;
  String dosePreBody(String med);
  String get doseAtTitle;
  String doseAtBody(String med);
  String get apptPreTitle;
  String get apptPreBody;
  String get apptAtTitle;
  String get apptAtBody;
  String get measureTitle;
  String measureBody(String type);
}

class _EnStrings implements _Strings {
  const _EnStrings();

  @override
  String get dosePreTitle => 'Medication Reminder';

  @override
  String dosePreBody(String m) => '$m in 30 minutes';

  @override
  String get doseAtTitle => 'Time to Take Medication';

  @override
  String doseAtBody(String m) => 'Take $m now';

  @override
  String get apptPreTitle => 'Appointment Reminder';

  @override
  String get apptPreBody => 'Your appointment is in 1 hour';

  @override
  String get apptAtTitle => 'Appointment Now';

  @override
  String get apptAtBody => 'Your appointment is starting now';

  @override
  String get measureTitle => 'Measurement Reminder';

  @override
  String measureBody(String t) =>
      t == 'weight'
          ? 'Time to record your weight'
          : 'Time to check your blood sugar';
}

class _ArStrings implements _Strings {
  const _ArStrings();

  @override
  String get dosePreTitle => 'تذكير بالدواء';

  @override
  String dosePreBody(String m) => '$m خلال 30 دقيقة';

  @override
  String get doseAtTitle => 'حان وقت الدواء';

  @override
  String doseAtBody(String m) => 'تناول $m الآن';

  @override
  String get apptPreTitle => 'تذكير بالموعد';

  @override
  String get apptPreBody => 'موعدك بعد ساعة واحدة';

  @override
  String get apptAtTitle => 'موعدك الآن';

  @override
  String get apptAtBody => 'يبدأ موعدك الآن';

  @override
  String get measureTitle => 'تذكير بالقياس';

  @override
  String measureBody(String t) =>
      t == 'weight' ? 'حان وقت تسجيل وزنك' : 'حان وقت قياس سكر الدم';
}