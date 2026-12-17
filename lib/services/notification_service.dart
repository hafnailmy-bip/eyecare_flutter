
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest.dart' as tz;
import 'package:timezone/timezone.dart' as tz;

class NotificationService {
  NotificationService._();

  static final NotificationService instance = NotificationService._();

  final FlutterLocalNotificationsPlugin _notifications =
      FlutterLocalNotificationsPlugin();

  static const int _firstNotificationId = 2001;

  Future<void> initialize() async {
    tz.initializeTimeZones();

    const androidSettings =
        AndroidInitializationSettings('@mipmap/ic_launcher');

    const settings = InitializationSettings(
      android: androidSettings,
    );

    await _notifications.initialize(settings: settings);

    final androidPlugin = _notifications
        .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>();

    await androidPlugin?.requestNotificationsPermission();
  }

  Future<void> showReminder() async {
    const details = NotificationDetails(
      android: AndroidNotificationDetails(
        'eyecare_reminder_channel',
        'Smart Eye Reminder',
        channelDescription: 'Pengingat istirahat mata dari EyeCare.',
        importance: Importance.max,
        priority: Priority.high,
        playSound: true,
      ),
    );

    await _notifications.show(
      id: _firstNotificationId,
      title: 'Waktunya Istirahat Mata! 👀',
      body: 'Alihkan pandangan ke objek sejauh sekitar 6 meter '
          'selama 20 detik.',
      notificationDetails: details,
    );
  }

  Future<void> scheduleReminder(int intervalMinutes) async {
    await cancelReminder();

    const details = NotificationDetails(
      android: AndroidNotificationDetails(
        'eyecare_reminder_channel',
        'Smart Eye Reminder',
        channelDescription: 'Pengingat istirahat mata dari EyeCare.',
        importance: Importance.max,
        priority: Priority.high,
        playSound: true,
      ),
    );

    final now = tz.TZDateTime.now(tz.local);

    // Menjadwalkan 36 notifikasi ke depan.
    for (int i = 1; i <= 36; i++) {
      final scheduledDate = now.add(
        Duration(minutes: intervalMinutes * i),
      );

      await _notifications.zonedSchedule(
        id: _firstNotificationId + i,
        title: 'Waktunya Istirahat Mata! 👀',
        body: 'Istirahatkan mata selama 20 detik. '
            'Lihat objek sejauh sekitar 6 meter.',
        scheduledDate: scheduledDate,
        notificationDetails: details,
        androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
      );
    }
  }

  Future<void> cancelReminder() async {
    for (int i = 1; i <= 36; i++) {
      await _notifications.cancel(
        id: _firstNotificationId + i,
      );
    }

    await _notifications.cancel(
      id: _firstNotificationId,
    );
  }
}
