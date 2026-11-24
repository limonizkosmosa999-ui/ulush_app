import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ulush/main.dart';
import 'package:ulush/screens/auth/auth_screen.dart';
import 'package:ulush/screens/foundations/fund_auth_screen.dart';
import 'package:ulush/screens/foundations/fund_dashboard_screen.dart';
import 'package:ulush/screens/foundations/fund_section_screens.dart';
import 'package:ulush/screens/home/home_screen.dart';

void main() {
  testWidgets('app starts on the guest home and profile opens sign in',
      (tester) async {
    await tester.pumpWidget(const UlushApp(showSplash: false));
    await tester.pumpAndSettle();

    expect(find.byType(HomeScreen), findsOneWidget);
    expect(find.byType(AuthScreen), findsNothing);
    await tester.tap(find.byTooltip('Profile'));
    await tester.pumpAndSettle();
    expect(find.byType(AuthScreen), findsOneWidget);
    expect(find.byType(Image), findsOneWidget);
    expect(find.textContaining('demo@ulush.kg'), findsNothing);
    expect(find.textContaining('ulush123'), findsNothing);
    expect(find.text('Войти как фонд'), findsOneWidget);

    await tester.enterText(
      find.byType(TextFormField).at(0),
      'wrong@ulush.kg',
    );
    await tester.enterText(find.byType(TextFormField).at(1), 'wrongpass');
    final signInButton = find.widgetWithText(FilledButton, 'Войти');
    await tester.ensureVisible(signInButton);
    await tester.tap(signInButton);
    await tester.pumpAndSettle();
    expect(find.text('Неверная почта или пароль.'), findsOneWidget);

    await tester.enterText(
      find.byType(TextFormField).at(0),
      'demo@ulush.kg',
    );
    await tester.enterText(find.byType(TextFormField).at(1), 'ulush123');
    await tester.ensureVisible(signInButton);
    await tester.tap(signInButton);
    await tester.pumpAndSettle();

    expect(find.byType(HomeScreen), findsOneWidget);
    await tester.tap(find.byTooltip('Profile'));
    await tester.pumpAndSettle();
    expect(find.byType(AuthScreen), findsNothing);
    expect(find.text('Мои пожертвования'), findsOneWidget);
    expect(find.text('Мои сборы'), findsNothing);
  });

  testWidgets('foundation has a separate sign-in and cabinet', (tester) async {
    await tester.pumpWidget(const UlushApp(showSplash: false));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Profile'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Войти как фонд'));
    await tester.pumpAndSettle();
    expect(find.byType(FundAuthScreen), findsOneWidget);
    expect(find.byType(FundDashboardScreen), findsNothing);
    await tester.tap(find.text('Войти как клиент'));
    await tester.pumpAndSettle();
    expect(find.byType(AuthScreen), findsOneWidget);
    await tester.tap(find.text('Войти как фонд'));
    await tester.pumpAndSettle();
    expect(find.byType(FundAuthScreen), findsOneWidget);

    await tester.enterText(
      find.byType(TextFormField).at(0),
      'wrong@ulush.kg',
    );
    await tester.enterText(find.byType(TextFormField).at(1), 'wrongpass');
    await tester.tap(find.text('Войти в кабинет'));
    await tester.pumpAndSettle();
    expect(find.text('Неверная почта или пароль фонда.'), findsOneWidget);

    await tester.enterText(find.byType(TextFormField).at(0), 'fund@ulush.kg');
    await tester.enterText(
      find.byType(TextFormField).at(1),
      'UlushFund2026!',
    );
    await tester.tap(find.text('Войти в кабинет'));
    await tester.pumpAndSettle();

    expect(find.byType(FundAuthScreen), findsNothing);
    expect(find.byType(FundDashboardScreen), findsOneWidget);

    await tester.tap(find.byTooltip('Назад'));
    await tester.pumpAndSettle();
    expect(find.byType(FundDashboardScreen), findsNothing);
    expect(find.byType(HomeScreen), findsOneWidget);
    expect(find.byType(AuthScreen), findsNothing);

    await tester.tap(find.byTooltip('Profile'));
    await tester.pumpAndSettle();
    expect(find.byType(AuthScreen), findsNothing);
    expect(find.text('Фонд «Умут»'), findsWidgets);
    expect(find.text('Мои сборы'), findsOneWidget);
    expect(find.text('Создать сбор'), findsOneWidget);
    expect(find.text('Мои пожертвования'), findsOneWidget);

    await tester.tap(find.text('Мои сборы'));
    await tester.pumpAndSettle();
    expect(find.byType(FundCampaignsScreen), findsOneWidget);
    await tester.tap(find.byTooltip('Назад'));
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Profile'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Отчёты'));
    await tester.pumpAndSettle();
    expect(find.byType(FundReportsScreen), findsOneWidget);
    await tester.tap(find.byTooltip('Назад'));
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Profile'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Выплаты'));
    await tester.pumpAndSettle();
    expect(find.byType(FundPayoutsScreen), findsOneWidget);
    await tester.tap(find.byTooltip('Назад'));
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Profile'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Мой профиль'));
    await tester.pumpAndSettle();
    expect(find.byType(FundProfileScreen), findsOneWidget);
    await tester.tap(find.byTooltip('Настройки фонда'));
    await tester.pumpAndSettle();
    expect(find.byType(FundSettingsScreen), findsOneWidget);
    await tester.tap(find.byTooltip('Назад'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Назад'));
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Profile'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Кабинет фонда'));
    await tester.pumpAndSettle();
    expect(find.byType(FundDashboardScreen), findsOneWidget);
    await tester.tap(find.byTooltip('Назад'));
    await tester.pumpAndSettle();
    expect(find.byType(HomeScreen), findsOneWidget);
    await tester.tap(find.byTooltip('Profile'));
    await tester.pumpAndSettle();
    expect(find.text('Мои сборы'), findsOneWidget);
  });

  testWidgets('foundation can submit a report and publish a fundraiser',
      (tester) async {
    await tester.pumpWidget(const UlushApp(showSplash: false));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Profile'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Войти как фонд'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextFormField).at(0), 'fund@ulush.kg');
    await tester.enterText(
      find.byType(TextFormField).at(1),
      'UlushFund2026!',
    );
    await tester.tap(find.text('Войти в кабинет'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Загрузить отчёт'));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byType(TextField).at(0),
      'https://youtube.com/watch?v=ulush-report',
    );
    await tester.tap(find.text('Добавить фото чеков'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Опубликовать и отправить пуш'));
    await tester.pumpAndSettle();
    expect(find.text('Отчёт отправлен на проверку'), findsOneWidget);

    await tester.tap(find.text('Новый сбор'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Опубликовать сбор'));
    await tester.pumpAndSettle();
    expect(find.byType(FundDashboardScreen), findsOneWidget);
    expect(find.text('Продукты для детского дома №2'), findsOneWidget);
  });

  testWidgets('guest can return to home without signing in', (tester) async {
    await tester.pumpWidget(const UlushApp(showSplash: false));
    await tester.pumpAndSettle();

    expect(find.byType(HomeScreen), findsOneWidget);
    await tester.tap(find.byTooltip('Profile'));
    await tester.pumpAndSettle();
    expect(find.byType(AuthScreen), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('continue-as-guest')));
    await tester.pumpAndSettle();

    expect(find.byType(HomeScreen), findsOneWidget);
    expect(find.byType(AuthScreen), findsNothing);
  });

  testWidgets('client registration is separate from the foundation account',
      (tester) async {
    await tester.pumpWidget(const UlushApp(showSplash: false));
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Profile'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Регистрация').first);
    await tester.pumpAndSettle();
    expect(find.text('Ваше имя'), findsOneWidget);
    expect(find.text('Фонд'), findsNothing);

    await tester.enterText(find.byType(TextFormField).at(0), 'Айгерим');
    await tester.enterText(
      find.byType(TextFormField).at(1),
      'aigerim@example.com',
    );
    await tester.enterText(find.byType(TextFormField).at(2), 'password123');
    await tester.ensureVisible(
      find.widgetWithText(FilledButton, 'Зарегистрироваться'),
    );
    await tester.tap(find.widgetWithText(FilledButton, 'Зарегистрироваться'));
    await tester.pumpAndSettle();

    expect(find.text('Пока недоступно'), findsOneWidget);
    expect(find.textContaining('через сервер'), findsOneWidget);
  });
}
