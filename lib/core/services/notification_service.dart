import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';

// Обработчик фоновых пушей (обязательно вне классов и с @pragma)
@pragma('vm:entry-point')
Future<void> _firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  print("Фоновый пуш: ${message.messageId}");
}

class NotificationService {
  final FirebaseMessaging _messaging = FirebaseMessaging.instance;
  final FlutterLocalNotificationsPlugin _localNotifications =
      FlutterLocalNotificationsPlugin();

  Future<void> init() async {
    // 1. Запрашиваем разрешение у пользователя
    NotificationSettings settings = await _messaging.requestPermission(
      alert: true,
      badge: true,
      sound: true,
    );

    if (settings.authorizationStatus != AuthorizationStatus.authorized) {
      print('Разрешение на пуши не выдано');
      return;
    }

    // 2. Получаем FCM-токен устройства (его потом нужно отправлять на твой бэкенд)
    String? token = await _messaging.getToken();
    print('=== FCM TOKEN ===\n$token\n=================');

    _messaging.onTokenRefresh.listen((newToken) {
      print('Новый FCM Token: $newToken');
      // TODO: отправить newToken на бэкенд (Django / Supabase)
    });

    // 3. Инициализируем локальные уведомления для показа при открытом приложении
    const androidSettings = AndroidInitializationSettings('@mipmap/ic_launcher');
    const iosSettings = DarwinInitializationSettings();

    await _localNotifications.initialize(
      const InitializationSettings(android: androidSettings, iOS: iosSettings),
    );

    const channel = AndroidNotificationChannel(
      'high_importance_channel',
      'Важные уведомления',
      importance: Importance.max,
    );

    await _localNotifications
        .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>()
        ?.createNotificationChannel(channel);

    // 4. Подписываемся на входящие пуши
    FirebaseMessaging.onBackgroundMessage(_firebaseMessagingBackgroundHandler);

    // Приложение открыто на экране (Foreground)
    FirebaseMessaging.onMessage.listen((RemoteMessage message) {
      final notification = message.notification;
      final android = message.notification?.android;

      if (notification != null && android != null) {
        _localNotifications.show(
          notification.hashCode,
          notification.title,
          notification.body,
          NotificationDetails(
            android: AndroidNotificationDetails(
              channel.id,
              channel.name,
              icon: '@mipmap/ic_launcher',
            ),
          ),
        );
      }
    });

    // Пользователь тапнул по уведомлению, когда приложение было свёрнуто
    FirebaseMessaging.onMessageOpenedApp.listen((RemoteMessage message) {
      print('Открыли пуш с данными: ${message.data}');
      // Здесь можно сделать переход на нужный экран (например, на отчёт по набору)
    });
  }
}