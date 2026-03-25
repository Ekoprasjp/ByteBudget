import 'dart:developer';
import 'package:bytebudget/core/constants/routes.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:timezone/data/latest.dart' as tz;
import 'package:timezone/timezone.dart' as tz;

final FlutterLocalNotificationsPlugin localNotif =
    FlutterLocalNotificationsPlugin();

final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();

const String highImportanceChannelId = 'high_importance_channel';
const String highImportanceChannelName = 'High Importance Notifications';
const String highImportanceChannelDescription =
    'Used for important notifications';

const int dailyReminderId = 1001;
const String _dailyReminderHourKey = 'daily_reminder_hour';
const String _dailyReminderMinuteKey = 'daily_reminder_minute';

bool _timezoneReady = false;

@pragma('vm:entry-point')
Future<void> firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  await Firebase.initializeApp();
  log('Background message: ${message.messageId}');
}

Future<void> initLocalNotif() async {
  _ensureTimezoneReady();

  const androidSettings = AndroidInitializationSettings('@mipmap/ic_launcher');
  const iosSettings = DarwinInitializationSettings();

  const settings = InitializationSettings(
    android: androidSettings,
    iOS: iosSettings,
  );

  await localNotif.initialize(
    settings: settings,
    onDidReceiveNotificationResponse: (details) {
      navigatorKey.currentState?.pushNamed(AppRoutes.addExpenses);
      log('Local Notification clicked: ${details.payload}');
    },
  );

  const channel = AndroidNotificationChannel(
    highImportanceChannelId,
    highImportanceChannelName,
    description: highImportanceChannelDescription,
    importance: Importance.max,
  );

  await localNotif
      .resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin
      >()
      ?.createNotificationChannel(channel);

  await _requestNotificationPermissions();

  await _restoreDailyReminderFromPrefs();
}

Future<void> scheduleDailyReminder(TimeOfDay time) async {
  _ensureTimezoneReady();
  await _requestNotificationPermissions();
  try {
    await _scheduleWithMode(
      time: time,
      mode: AndroidScheduleMode.exactAllowWhileIdle,
    );
  } catch (_) {
    await _scheduleWithMode(
      time: time,
      mode: AndroidScheduleMode.inexactAllowWhileIdle,
    );
  }

  await _saveDailyReminderTime(time);

  // Quick feedback that channel/permission is working on device.
  await localNotif.show(
    id: dailyReminderId + 1,
    title: 'Reminder aktif',
    body: 'Notifikasi harian disetel ${_formatTime(time)}',
    notificationDetails: const NotificationDetails(
      android: AndroidNotificationDetails(
        highImportanceChannelId,
        highImportanceChannelName,
        channelDescription: highImportanceChannelDescription,
        importance: Importance.max,
        priority: Priority.high,
      ),
      iOS: DarwinNotificationDetails(),
    ),
  );
}

Future<void> cancelDailyReminder() async {
  await localNotif.cancel(id: dailyReminderId);
  await _clearDailyReminderTime();
}

Future<TimeOfDay?> getSavedDailyReminderTime() async {
  final prefs = await SharedPreferences.getInstance();
  final hour = prefs.getInt(_dailyReminderHourKey);
  final minute = prefs.getInt(_dailyReminderMinuteKey);
  if (hour == null || minute == null) return null;
  return TimeOfDay(hour: hour, minute: minute);
}

tz.TZDateTime _nextInstance(TimeOfDay time) {
  final now = tz.TZDateTime.now(tz.local);
  var scheduled = tz.TZDateTime(
    tz.local,
    now.year,
    now.month,
    now.day,
    time.hour,
    time.minute,
  );

  if (scheduled.isBefore(now)) {
    scheduled = scheduled.add(const Duration(days: 1));
  }
  return scheduled;
}

void _ensureTimezoneReady() {
  if (_timezoneReady) return;
  tz.initializeTimeZones();
  tz.setLocalLocation(tz.getLocation('Asia/Jakarta'));
  _timezoneReady = true;
}

Future<void> _saveDailyReminderTime(TimeOfDay time) async {
  final prefs = await SharedPreferences.getInstance();
  await prefs.setInt(_dailyReminderHourKey, time.hour);
  await prefs.setInt(_dailyReminderMinuteKey, time.minute);
}

Future<void> _clearDailyReminderTime() async {
  final prefs = await SharedPreferences.getInstance();
  await prefs.remove(_dailyReminderHourKey);
  await prefs.remove(_dailyReminderMinuteKey);
}

Future<void> _restoreDailyReminderFromPrefs() async {
  final saved = await getSavedDailyReminderTime();
  if (saved == null) return;
  await scheduleDailyReminder(saved);
}

Future<void> _requestNotificationPermissions() async {
  final androidPlugin = localNotif.resolvePlatformSpecificImplementation<
    AndroidFlutterLocalNotificationsPlugin
  >();
  try {
    await androidPlugin?.requestNotificationsPermission();
  } catch (e) {
    log('requestNotificationsPermission skipped: $e');
  }
  try {
    await androidPlugin?.requestExactAlarmsPermission();
  } catch (e) {
    log('requestExactAlarmsPermission skipped: $e');
  }

  final iosPlugin = localNotif.resolvePlatformSpecificImplementation<
    IOSFlutterLocalNotificationsPlugin
  >();
  try {
    await iosPlugin?.requestPermissions(alert: true, badge: true, sound: true);
  } catch (e) {
    log('iOS requestPermissions skipped: $e');
  }
}

Future<void> _scheduleWithMode({
  required TimeOfDay time,
  required AndroidScheduleMode mode,
}) async {
  await localNotif.zonedSchedule(
    id: dailyReminderId,
    title: 'Reminder ByteBudget',
    body: 'Jangan lupa catat transaksi hari ini',
    scheduledDate: _nextInstance(time),
    notificationDetails: const NotificationDetails(
      android: AndroidNotificationDetails(
        highImportanceChannelId,
        highImportanceChannelName,
        channelDescription: highImportanceChannelDescription,
        importance: Importance.max,
        priority: Priority.high,
      ),
      iOS: DarwinNotificationDetails(),
    ),
    androidScheduleMode: mode,
    matchDateTimeComponents: DateTimeComponents.time,
  );
}

String _formatTime(TimeOfDay time) {
  final h = time.hourOfPeriod == 0 ? 12 : time.hourOfPeriod;
  final m = time.minute.toString().padLeft(2, '0');
  final p = time.period == DayPeriod.am ? 'AM' : 'PM';
  return '$h:$m $p';
}
