import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:timezone/data/latest.dart' as tzdata;
import 'package:timezone/timezone.dart' as tz;

/// Pengingat harian 20.00 (PRD): otomatis, tanpa pengaturan.
class Notifications {
  static final _plugin = FlutterLocalNotificationsPlugin();
  static bool _ready = false;

  /// Dipanggil saat notifikasi diketuk -> buka sheet tambah transaksi.
  static void Function()? onTap;

  static Future<void> init({String? timezone}) async {
    if (kIsWeb) return;
    try {
      tzdata.initializeTimeZones();
      final tzName = timezone ?? (await FlutterTimezone.getLocalTimezone()).identifier;
      try {
        tz.setLocalLocation(tz.getLocation(tzName));
      } catch (_) {
        tz.setLocalLocation(tz.getLocation('Asia/Jakarta'));
      }
      const android = AndroidInitializationSettings('@mipmap/ic_launcher');
      await _plugin.initialize(
        settings: const InitializationSettings(android: android),
        onDidReceiveNotificationResponse: (_) => onTap?.call(),
      );
      final androidPlugin = _plugin.resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>();
      await androidPlugin?.requestNotificationsPermission();
      await androidPlugin?.requestExactAlarmsPermission();
      _ready = true;
      await scheduleDaily();
    } catch (e) {
      debugPrint('notif init: $e');
    }
  }

  static Future<void> scheduleDaily() async {
    if (!_ready) return;
    try {
      await _plugin.cancel(id: 2000);
      final now = tz.TZDateTime.now(tz.local);
      var next = tz.TZDateTime(tz.local, now.year, now.month, now.day, 20);
      if (!next.isAfter(now)) next = next.add(const Duration(days: 1));
      const details = NotificationDetails(
        android: AndroidNotificationDetails(
          'harian',
          'Pengingat harian',
          channelDescription: 'Pengingat mencatat pengeluaran setiap hari pukul 20.00',
          importance: Importance.high,
          priority: Priority.high,
        ),
      );
      await _plugin.zonedSchedule(
        id: 2000,
        title: 'Sudah catat pengeluaran hari ini?',
        body: 'Ketuk untuk langsung mencatat.',
        scheduledDate: next,
        notificationDetails: details,
        androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
        matchDateTimeComponents: DateTimeComponents.time,
        payload: 'add',
      );
    } catch (e) {
      debugPrint('notif schedule: $e');
    }
  }
}
