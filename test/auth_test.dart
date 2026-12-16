import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ulush/core/services/auth_service.dart';
import 'package:ulush/core/services/fundraiser_service.dart';
import 'package:ulush/models/fundraiser.dart';
import 'package:ulush/main.dart';
import 'package:ulush/screens/auth/auth_screen.dart';
import 'package:ulush/screens/foundations/fund_auth_screen.dart';
import 'package:ulush/screens/foundations/fund_application_screen.dart';
import 'package:ulush/screens/foundations/fund_dashboard_screen.dart';
import 'package:ulush/screens/foundations/fundraiser_form_screen.dart';
import 'package:ulush/screens/fundraisers/fundraiser_detail_screen.dart';
import 'package:ulush/screens/foundations/fund_section_screens.dart';
import 'package:ulush/screens/home/home_screen.dart';
import 'fake_auth_service.dart';
import 'fake_fundraiser_service.dart';

void main() {
  testWidgets('recovery requires matching passwords and saves the new one',
      (tester) async {
    final auth = FakeAuthService();
    await tester.pumpWidget(UlushApp(
      authService: auth,
      fundraiserService: FakeFundraiserService(),
      recoveryLink: true,
    ));
    await tester.enterText(find.byType(TextFormField).at(0), 'newpassword');
    await tester.enterText(find.byType(TextFormField).at(1), 'different');
    await tester.tap(find.text('Сохранить пароль'));
    await tester.pumpAndSettle();
    expect(find.text('Пароли не совпадают'), findsOneWidget);
    expect(auth.updatedPassword, isNull);
    await tester.enterText(find.byType(TextFormField).at(1), 'newpassword');
    await tester.tap(find.text('Сохранить пароль'));
    await tester.pumpAndSettle();
    expect(auth.updatedPassword, 'newpassword');
    expect(find.text('Пароль изменён.'), findsOneWidget);
  });

  testWidgets('failed email link leads to sign-in', (tester) async {
    await tester.pumpWidget(UlushApp(
      authService: FakeAuthService(),
      fundraiserService: FakeFundraiserService(),
      callbackError: 'Ошибка ссылки',
    ));
    expect(find.text('Ошибка ссылки'), findsOneWidget);
    await tester.tap(find.text('Войти'));
    await tester.pumpAndSettle();
    expect(find.byType(AuthScreen), findsOneWidget);
  });

  testWidgets('recovery displays update failures', (tester) async {
    final auth = FakeAuthService()..failPasswordUpdate = true;
    await tester.pumpWidget(UlushApp(
      authService: auth,
      fundraiserService: FakeFundraiserService(),
      recoveryLink: true,
    ));
    await tester.enterText(find.byType(TextFormField).at(0), 'newpassword');
    await tester.enterText(find.byType(TextFormField).at(1), 'newpassword');
    await tester.tap(find.text('Сохранить пароль'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Не удалось изменить пароль'), findsOneWidget);
  });

  testWidgets('foundation sign-in opens the application form', (tester) async {
    await tester.pumpWidget(RepositoryProvider<AuthService>.value(
      value: FakeAuthService(),
      child: const MaterialApp(home: FundAuthScreen()),
    ));
    await tester.tap(find.text('Подать заявку от фонда'));
    await tester.pumpAndSettle();

    expect(find.byType(FundApplicationScreen), findsOneWidget);
    expect(find.text('Войти или зарегистрироваться'), findsOneWidget);
    expect(find.text('Контактное лицо'), findsNothing);
  });

  for (final button in ['Войти как клиент', 'Назад']) {
    testWidgets('foundation sign-in $button works without a previous route',
        (tester) async {
      await tester.pumpWidget(RepositoryProvider<AuthService>.value(
        value: FakeAuthService(),
        child: const MaterialApp(home: FundAuthScreen()),
      ));
      if (button == 'Назад') {
        await tester.tap(find.byTooltip(button));
      } else {
        await tester.tap(find.text(button));
      }
      await tester.pumpAndSettle();
      expect(find.byType(AuthScreen), findsOneWidget);
      expect(find.byType(FundAuthScreen), findsNothing);
    });
  }

  testWidgets('signing out of foundation opens the main sign-in screen',
      (tester) async {
    final auth = FakeAuthService();
    await auth.signInFoundation('fund@ulush.kg', 'UlushFund2026!');
    await tester.pumpWidget(MultiRepositoryProvider(
      providers: [
        RepositoryProvider<AuthService>.value(value: auth),
        RepositoryProvider<FundraiserService>.value(
            value: FakeFundraiserService()),
      ],
      child: const MaterialApp(home: FundSettingsScreen()),
    ));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(
      find.text('Выйти из кабинета'),
      300,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Выйти из кабинета'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Выйти'));
    await tester.pumpAndSettle();
    expect(auth.session, isNull);
    expect(find.byType(AuthScreen), findsOneWidget);
    expect(find.byType(FundAuthScreen), findsNothing);
    await tester.tap(find.text('Войти как фонд'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Войти как клиент'));
    await tester.pumpAndSettle();
    expect(find.byType(AuthScreen), findsOneWidget);
  });

  testWidgets('app starts on the guest home and profile opens sign in',
      (tester) async {
    await tester.pumpWidget(UlushApp(
        showSplash: false,
        authService: FakeAuthService(),
        fundraiserService: FakeFundraiserService()));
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
    await tester.tap(find.text('Подать заявку от фонда'));
    await tester.pumpAndSettle();
    expect(find.byType(FundApplicationScreen), findsOneWidget);
    expect(find.text('Контактное лицо'), findsOneWidget);
  });

  testWidgets('foundation has a separate sign-in and cabinet', (tester) async {
    tester.view.physicalSize = const Size(360, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(UlushApp(
        showSplash: false,
        authService: FakeAuthService(),
        fundraiserService: FakeFundraiserService()));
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
    expect(find.text('Неверная почта или пароль.'), findsOneWidget);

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
    expect(find.text('Мои сборы'), findsNothing);
    expect(find.text('Создать сбор'), findsOneWidget);
    expect(find.text('Мои пожертвования'), findsOneWidget);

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
    expect(find.text('Мои сборы'), findsNothing);
  });

  testWidgets('foundation can submit a report and publish a fundraiser',
      (tester) async {
    tester.view.physicalSize = const Size(360, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final fundraiserService = FakeFundraiserService();
    await tester.pumpWidget(UlushApp(
        showSplash: false,
        authService: FakeAuthService(),
        fundraiserService: fundraiserService));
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

    expect(tester.takeException(), isNull);
    final dashboardList = find
        .descendant(
          of: find.byType(FundDashboardScreen),
          matching: find.byType(ListView),
        )
        .first;
    expect(tester.getBottomLeft(dashboardList).dy,
        greaterThan(tester.getTopLeft(find.text('Новый сбор')).dy));
    await tester.scrollUntilVisible(
      find.text('Счёт для выплат'),
      500,
      scrollable: find
          .descendant(
            of: find.byType(FundDashboardScreen),
            matching: find.byType(Scrollable),
          )
          .first,
    );
    await tester.drag(dashboardList, const Offset(0, -600));
    await tester.pumpAndSettle();
    final createButton = find
        .ancestor(
          of: find.text('Новый сбор'),
          matching: find.byType(FilledButton),
        )
        .first;
    expect(tester.getBottomLeft(find.text('Счёт для выплат')).dy,
        lessThan(tester.getTopLeft(createButton).dy));
    expect(find.text('Новый сбор'), findsOneWidget);
    await tester.tap(find.text('Новый сбор'));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    await tester.enterText(
        find.byType(TextField).at(0), 'Новый настоящий сбор');
    await tester.enterText(find.byType(TextField).at(1), 'Получатель');
    await tester.enterText(find.byType(TextField).at(2), 'Продукты');
    await tester.enterText(find.byType(TextField).at(3), '15000');
    await tester.pump();
    expect(find.text('Итого по товарам: 15000 сом'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text('СУММА СБОРА'),
      200,
      scrollable: find
          .descendant(
            of: find.byType(FundraiserFormScreen),
            matching: find.byType(Scrollable),
          )
          .first,
    );
    expect(tester.takeException(), isNull);
    await tester.enterText(
      find.byType(TextField).at(4),
      '20000',
    );
    await tester.ensureVisible(find.text('Без срока'));
    await tester.tap(find.text('Без срока'));
    await tester.pumpAndSettle();
    expect(find.byType(DatePickerDialog), findsOneWidget);
    await tester.tap(find.text('OK'));
    await tester.pumpAndSettle();
    expect(find.byTooltip('Убрать срок'), findsOneWidget);
    await tester.tap(find.byTooltip('Убрать срок'));
    await tester.pumpAndSettle();
    expect(find.text('Без срока'), findsOneWidget);
    await tester.tap(find.text('Опубликовать сбор'));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(find.byType(FundDashboardScreen), findsOneWidget);
    await tester.drag(dashboardList, const Offset(0, 3000));
    await tester.pumpAndSettle();
    expect(find.text('Новый настоящий сбор'), findsOneWidget);
    await tester.tap(find.text('Новый настоящий сбор'));
    await tester.pumpAndSettle();
    expect(find.text('Изменить собранную сумму'), findsOneWidget);
    await tester.tap(find.text('Изменить собранную сумму'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).last, '1000000001');
    await tester.tap(find.text('Сохранить'));
    await tester.pumpAndSettle();
    expect(
        find.text('Введите сумму от 0 до 1 000 000 000 сом'), findsOneWidget);
    await tester.enterText(find.byType(TextField).last, '15000');
    await tester.tap(find.text('Сохранить'));
    await tester.pumpAndSettle();
    expect(find.text('Собрано 15 000 сом'), findsOneWidget);
    final progress = tester.widget<LinearProgressIndicator>(find.descendant(
        of: find.byType(FundraiserDetailScreen),
        matching: find.byType(LinearProgressIndicator)));
    expect(progress.value, 0.75);
    expect(fundraiserService.items.single.collectedAmount, 15000);
    fundraiserService.failProgressUpdate = true;
    await tester.tap(find.text('Изменить собранную сумму'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).last, '20000');
    await tester.tap(find.text('Сохранить'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Не удалось сохранить сумму'), findsOneWidget);
    expect(find.text('Собрано 15 000 сом'), findsOneWidget);
    fundraiserService.failProgressUpdate = false;
    await tester.tap(find.byTooltip('Назад'));
    await tester.pumpAndSettle();
    expect(find.text('15000 / 20000 сом'), findsOneWidget);
    await tester.ensureVisible(find.text('Новый настоящий сбор'));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    await tester.ensureVisible(find.text('Отправить отчёт'));
    expect(tester.takeException(), isNull);
    await tester.tap(find.text('Отправить отчёт'));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(find.text('Фонд: Тестовый фонд'), findsOneWidget);
    expect(find.text('Продукты — 15000 сом'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text('ССЫЛКА НА ВИДЕО (YOUTUBE)'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    expect(tester.takeException(), isNull);
    await tester.enterText(
      find.byType(TextField).at(0),
      'youtube.com/watch?v=ulush-report',
    );
    await tester.enterText(find.byType(TextField).at(1), '19000');
    await tester.tap(find.text('Отправить на проверку'));
    await tester.pumpAndSettle();
    expect(fundraiserService.reports, hasLength(1));
    expect(fundraiserService.reports.single.campaignId, 'real-0');
    expect(fundraiserService.reports.single.status, 'pending');
    expect(fundraiserService.reports.single.videoUrl,
        'https://youtube.com/watch?v=ulush-report');
    expect(fundraiserService.items.single.budget.single.amount, 15000);
    expect(fundraiserService.items.single.targetAmount, 20000);
  });

  testWidgets('public fundraiser details receive live progress updates',
      (tester) async {
    final service = FakeFundraiserService();
    final auth = FakeAuthService();
    const owner = AppSession(
        uid: 'owner',
        email: 'fund@example.org',
        name: 'Фонд',
        foundationId: 'approved-foundation');
    await service.publish(
      owner,
      const FundraiserDraft(
        title: 'Реальный сбор',
        beneficiary: 'Получатель',
        target: 20000,
        deadline: 'Без срока',
        categoryId: 'food',
        budget: [FundraiserBudgetItem(title: 'Продукты', amount: 20000)],
      ),
    );
    await tester.pumpWidget(MultiRepositoryProvider(
      providers: [
        RepositoryProvider<FundraiserService>.value(value: service),
        RepositoryProvider<AuthService>.value(value: auth),
      ],
      child: MaterialApp(
          home: FundraiserDetailScreen(fundraiser: service.items.single)),
    ));
    await tester.pumpAndSettle();
    expect(find.text('Изменить собранную сумму'), findsNothing);
    await auth.signInFoundation('fund@ulush.kg', 'UlushFund2026!');
    await tester.pumpAndSettle();
    expect(find.text('Изменить собранную сумму'), findsOneWidget);
    await auth.signOut();
    await tester.pumpAndSettle();
    expect(find.text('Изменить собранную сумму'), findsNothing);
    await service.updateCollectedAmount(owner, service.items.single.id, 25000);
    await tester.pumpAndSettle();
    expect(find.text('Собрано 25 000 сом'), findsOneWidget);
    expect(
        tester
            .widget<LinearProgressIndicator>(
                find.byType(LinearProgressIndicator))
            .value,
        1);
    await service.updateCollectedAmount(owner, service.items.single.id, 0);
    await tester.pumpAndSettle();
    expect(find.text('Собрано 0 сом'), findsOneWidget);
    expect(
        tester
            .widget<LinearProgressIndicator>(
                find.byType(LinearProgressIndicator))
            .value,
        0);
  });

  testWidgets('guest can return to home without signing in', (tester) async {
    await tester.pumpWidget(UlushApp(
        showSplash: false,
        authService: FakeAuthService(),
        fundraiserService: FakeFundraiserService()));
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
    await tester.pumpWidget(UlushApp(
        showSplash: false,
        authService: FakeAuthService(),
        fundraiserService: FakeFundraiserService()));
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

    expect(find.byType(HomeScreen), findsOneWidget);
  });
}
