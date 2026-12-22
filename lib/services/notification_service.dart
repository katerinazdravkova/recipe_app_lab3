import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:timezone/data/latest_all.dart' as tz_data;
import 'package:timezone/timezone.dart' as tz;

/// Време на дневното потсетување.
const reminderHour = 12;
const reminderMinute = 00;

@pragma('vm:entry-point')
Future<void> firebaseBackgroundHandler(RemoteMessage message) async {
  // Системот сам ја прикажува нотификацијата кога апликацијата е во позадина.
  debugPrint('Порака во позадина: ${message.messageId}');
}

class NotificationService {
  static final _local = FlutterLocalNotificationsPlugin();

  static const _details = NotificationDetails(
    android: AndroidNotificationDetails(
      'daily_recipe',
      'Рецепт на денот',
      importance: Importance.high,
      priority: Priority.high,
    ),
    iOS: DarwinNotificationDetails(),
  );

  /// [onOpen] се повикува кога корисникот ќе допре нотификација.
  static Future<void> init(VoidCallback onOpen) async {
    tz_data.initializeTimeZones();
    final zone = await FlutterTimezone.getLocalTimezone();
    tz.setLocalLocation(tz.getLocation(zone));

    await _local.initialize(
      const InitializationSettings(
        android: AndroidInitializationSettings('@mipmap/ic_launcher'),
        iOS: DarwinInitializationSettings(),
      ),
      onDidReceiveNotificationResponse: (_) => onOpen(),
    );

    final messaging = FirebaseMessaging.instance;
    await messaging.requestPermission();
    await _scheduleDaily();

    // FCM: допир од позадина, од затворена апликација и порака во преден план.
    FirebaseMessaging.onMessageOpenedApp.listen((_) => onOpen());
    FirebaseMessaging.onMessage.listen((m) {
      final n = m.notification;
      if (n != null) _local.show(1, n.title, n.body, _details);
    });
    final launch = await _local.getNotificationAppLaunchDetails();
    if (await messaging.getInitialMessage() != null ||
        (launch?.didNotificationLaunchApp ?? false)) {
      onOpen();
    }

    // Токенот служи за тест порака од Firebase конзолата.
    try {
      debugPrint('FCM token: ${await messaging.getToken()}');
    } catch (e) {
      debugPrint('FCM token не е достапен: $e');
    }
  }

  static Future<void> _scheduleDaily() async {
    final now = tz.TZDateTime.now(tz.local);
    var time = tz.TZDateTime(tz.local, now.year, now.month, now.day,
        reminderHour, reminderMinute);
    if (!time.isAfter(now)) {
      time = tz.TZDateTime(tz.local, now.year, now.month, now.day + 1,
          reminderHour, reminderMinute);
    }
    await _local.zonedSchedule(
      0,
      'Рецепт на денот',
      'Отвори ја апликацијата и види што да готвиш денес!',
      time,
      _details,
      androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
      matchDateTimeComponents: DateTimeComponents.time, // секој ден
    );
  }
}
