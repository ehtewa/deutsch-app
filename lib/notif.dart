import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest_all.dart' as tzdata;
import 'package:timezone/timezone.dart' as tz;

class NotifService {
  static final NotifService instance = NotifService._();
  NotifService._();

  final FlutterLocalNotificationsPlugin _plugin = FlutterLocalNotificationsPlugin();
  bool _ready = false;

  Future<void> init() async {
    try {
      tzdata.initializeTimeZones();
      try {
        tz.setLocalLocation(tz.getLocation('Africa/Cairo'));
      } catch (_) {}
      const android = AndroidInitializationSettings('@mipmap/ic_launcher');
      const settings = InitializationSettings(
        android: android,
        iOS: DarwinInitializationSettings(),
      );
      await _plugin.initialize(settings);
      final impl = _plugin.resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>();
      await impl?.requestNotificationsPermission();
      await impl?.createNotificationChannel(const AndroidNotificationChannel(
        'daily_lesson',
        'درس يومي',
        description: 'تنبيه بدرس الألماني اليومي',
        importance: Importance.high,
      ));
      _ready = true;
    } catch (_) {}
  }

  Future<void> scheduleDaily(String hhmm, bool on) async {
    if (!_ready) return;
    try {
      await _plugin.cancelAll();
      if (!on) return;
      final parts = hhmm.split(':');
      if (parts.length != 2) return;
      final h = int.tryParse(parts[0]) ?? 20;
      final m = int.tryParse(parts[1]) ?? 0;
      final now = tz.TZDateTime.now(tz.local);
      var when = tz.TZDateTime(tz.local, now.year, now.month, now.day, h, m);
      if (!when.isAfter(now)) when = when.add(const Duration(days: 1));
      await _plugin.zonedSchedule(
        1,
        'درس النهاردة مستنيك',
        '١٠ دقايق ألماني وخلاص. افتح وابدأ.',
        when,
        const NotificationDetails(
          android: AndroidNotificationDetails(
            'daily_lesson',
            'درس يومي',
            channelDescription: 'تنبيه بدرس الألماني اليومي',
            importance: Importance.high,
            priority: Priority.high,
          ),
        ),
        androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
        uiLocalNotificationDateInterpretation: UILocalNotificationDateInterpretation.absoluteTime,
        matchDateTimeComponents: DateTimeComponents.time,
      );
    } catch (_) {}
  }
}
