import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'core/theme/app_theme.dart';
import 'logic/feed/feed_cubit.dart';
import 'logic/impact/impact_cubit.dart';
import 'logic/notifications/notifications_cubit.dart';
import 'screens/auth/auth_screen.dart';

/// Точка входа в мобильное приложение благотворительной платформы «Ulush».
void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const UlushApp());
}

/// Корневой виджет приложения.
///
/// Регистрирует менеджеры состояний в корне дерева:
/// Регистрирует ленту, уведомления и историю личного вклада.
class UlushApp extends StatelessWidget {
  const UlushApp({super.key});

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
        home: const AuthScreen(),
      ),
    );
  }
}
