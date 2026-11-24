import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'core/theme/app_theme.dart';
import 'logic/feed/feed_cubit.dart';
import 'logic/impact/impact_cubit.dart';
import 'logic/notifications/notifications_cubit.dart';
import 'layout/main_layout.dart';
import 'firebase_options.dart';
import 'core/services/notification_service.dart';
import 'screens/splash/splash_screen.dart';

/// Точка входа в мобильное приложение благотворительной платформы «Ulush».
void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  // Регистрируем фоновый обработчик сразу после инициализации Firebase
  FirebaseMessaging.onBackgroundMessage(firebaseMessagingBackgroundHandler);

  await NotificationService().init();

  runApp(const UlushApp());
}

/// Корневой виджет приложения.
///
/// Регистрирует менеджеры состояний в корне дерева:
/// Регистрирует ленту, уведомления и историю личного вклада.
class UlushApp extends StatelessWidget {
  final bool showSplash;

  const UlushApp({super.key, this.showSplash = true});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(create: (_) => NotificationsCubit()),
        BlocProvider(create: (_) => GlobalFeedCubit()),
        BlocProvider(create: (_) => ImpactCubit()),
      ],
      child: MaterialApp(
        title: 'Ulush',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.lightTheme,
        home: showSplash
            ? const SplashScreen(nextScreen: MainLayout())
            : const MainLayout(),
      ),
    );
  }
}
