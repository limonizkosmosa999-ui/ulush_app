import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:ulush/core/services/auth_service.dart';
import 'package:ulush/core/services/fundraiser_service.dart';
import 'package:ulush/screens/onboarding/onboarding_screen.dart';
import 'package:ulush/screens/splash/splash_screen.dart';
import 'package:ulush/layout/session_home.dart';
import 'package:ulush/logic/feed/feed_cubit.dart';
import 'package:ulush/logic/impact/impact_cubit.dart';
import 'package:ulush/logic/notifications/notifications_cubit.dart';

import 'fake_auth_service.dart';
import 'fake_fundraiser_service.dart';

Widget _app() => MultiRepositoryProvider(
      providers: [
        RepositoryProvider<AuthService>.value(value: FakeAuthService()),
        RepositoryProvider<FundraiserService>.value(
            value: FakeFundraiserService()),
      ],
      child: MultiBlocProvider(
        providers: [
          BlocProvider(create: (_) => NotificationsCubit()),
          BlocProvider(create: (_) => GlobalFeedCubit()),
          BlocProvider(create: (_) => ImpactCubit()),
        ],
        child: const MaterialApp(home: OnboardingGate()),
      ),
    );

void main() {
  testWidgets('splash transitions to the next screen promptly', (tester) async {
    await tester.pumpWidget(const MaterialApp(
      home: SplashScreen(nextScreen: Text('Следующий экран')),
    ));
    for (var elapsed = 0; elapsed < 2200; elapsed += 50) {
      await tester.pump(const Duration(milliseconds: 50));
    }
    expect(find.text('Следующий экран'), findsOneWidget);
  });

  testWidgets('onboarding completes and is skipped on the next launch',
      (tester) async {
    SharedPreferences.setMockInitialValues({});
    await tester.pumpWidget(_app());
    await tester.pumpAndSettle();
    expect(find.text('Помощь начинается с тебя'), findsOneWidget);

    await tester.tap(find.text('Далее'));
    await tester.pumpAndSettle();
    expect(find.text('Каждый вклад важен'), findsOneWidget);
    await tester.tap(find.text('Далее'));
    await tester.pumpAndSettle();
    expect(find.text('Добро объединяет'), findsOneWidget);
    await tester.tap(find.text('Начать'));
    await tester.pumpAndSettle();
    expect(find.byType(SessionHome), findsOneWidget);

    await tester.pumpWidget(const SizedBox());
    await tester.pumpWidget(_app());
    await tester.pumpAndSettle();
    expect(find.byType(OnboardingScreen), findsNothing);
    expect(find.byType(SessionHome), findsOneWidget);
  });

  testWidgets('skip saves onboarding completion', (tester) async {
    SharedPreferences.setMockInitialValues({});
    await tester.pumpWidget(_app());
    await tester.pumpAndSettle();
    await tester.tap(find.text('Пропустить'));
    await tester.pumpAndSettle();
    expect(
        (await SharedPreferences.getInstance()).getBool('onboarding_completed'),
        isTrue);
    expect(find.byType(SessionHome), findsOneWidget);
  });
}
