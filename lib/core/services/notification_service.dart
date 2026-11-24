import 'package:flutter/foundation.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import '../../../firebase_options.dart';

/// Обработчик фоновых пуш-уведомлений (обязательно top-level с @pragma('vm:entry-point')).
@pragma('vm:entry-point')
Future<void> firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  if (kDebugMode) {
    print("Фоновый пуш: ${message.messageId}");
  }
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
      if (kDebugMode) {
        print('Разрешение на пуши не выдано');
      }
      return;
    }

    // 2. Получаем FCM-токен устройства
    String? token = await _messaging.getToken();
    if (kDebugMode) {
      print('=== FCM TOKEN ===\n$token\n=================');
    }

    _messaging.onTokenRefresh.listen((newToken) {
      if (kDebugMode) {
        print('Новый FCM Token: $newToken');
      }
      // TODO: отправить newToken на бэкенд
    });

    // 3. Инициализируем локальные уведомления только на поддерживаемых платформах (не Web)
    const channelId = 'high_importance_channel';
    const channelName = 'Важные уведомления';

    if (!kIsWeb) {
      const androidSettings = AndroidInitializationSettings('@mipmap/ic_launcher');
      const iosSettings = DarwinInitializationSettings();

      await _localNotifications.initialize(
        settings: const InitializationSettings(android: androidSettings, iOS: iosSettings),
      );

      const channel = AndroidNotificationChannel(
        channelId,
        channelName,
        importance: Importance.max,
      );

      await _localNotifications
          .resolvePlatformSpecificImplementation<
              AndroidFlutterLocalNotificationsPlugin>()
          ?.createNotificationChannel(channel);
    }

    // 4. Слушаем пуши в Foreground
    FirebaseMessaging.onMessage.listen((RemoteMessage message) {
      final notification = message.notification;
      final android = message.notification?.android;

      if (!kIsWeb && notification != null && android != null) {
        _localNotifications.show(
          id: notification.hashCode,
          title: notification.title,
          body: notification.body,
          notificationDetails: const NotificationDetails(
            android: AndroidNotificationDetails(
              channelId,
              channelName,
              icon: '@mipmap/ic_launcher',
            ),
          ),
        );
      }
    });

    // Пользователь тапнул по уведомлению, когда приложение было свёрнуто
    FirebaseMessaging.onMessageOpenedApp.listen((RemoteMessage message) {
      if (kDebugMode) {
        print('Открыли пуш с данными: ${message.data}');
      }
    });
  }
}
