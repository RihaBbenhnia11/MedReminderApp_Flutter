import 'package:flutter_local_notifications/flutter_local_notifications.dart';

class ServiceNotification {
  static final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();

  Future<void> initialiser() async {
    const androidSettings =
        AndroidInitializationSettings('@mipmap/ic_launcher');

    const settings = InitializationSettings(
      android: androidSettings,
    );

    await _plugin.initialize(
      settings: settings,
    );

    await _plugin
        .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>()
        ?.requestNotificationsPermission();
  }

  Future<void> afficherNotification({
    required int id,
    required String titre,
    required String message,
  }) async {
    const details = NotificationDetails(
      android: AndroidNotificationDetails(
        'rappels_medicaments',
        'Rappels médicaments',
        importance: Importance.max,
        priority: Priority.high,
      ),
    );

    await _plugin.show(
      id: id,
      title: titre,
      body: message,
      notificationDetails: details,
    );
  }
}