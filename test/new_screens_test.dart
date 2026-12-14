import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ulush/core/services/auth_service.dart';
import 'package:ulush/core/services/fundraiser_service.dart';
import 'package:ulush/screens/fundraisers/fundraiser_detail_screen.dart';
import 'package:ulush/screens/fundraisers/payment_screen.dart';
import 'package:ulush/screens/foundations/foundations_screen.dart';
import 'package:ulush/screens/profile/profile_history_screen.dart';
import 'package:ulush/screens/profile/profile_screen.dart';
import 'package:ulush/screens/profile/profile_settings_screen.dart';
import 'package:ulush/screens/auth/auth_screen.dart';
import 'package:ulush/screens/profile/video_report_detail_screen.dart';
import 'package:ulush/screens/profile/video_reports_screen.dart';
import 'auth_test_helpers.dart';
import 'fake_fundraiser_service.dart';

void main() {
  testWidgets('real foundations and campaigns remain available beside demos',
      (tester) async {
    final service = FakeFundraiserService();
    service.foundations
        .add(const PublicFoundation(id: 'real', name: 'Реальный фонд'));
    await service.publish(
        const AppSession(
            uid: 'fund',
            email: 'f@example.com',
            name: 'F',
            foundationId: 'real'),
        const FundraiserDraft(
            title: 'Реальный сбор',
            beneficiary: 'Получатели',
            target: 1000,
            deadline: 'Без срока',
            categoryId: 'food',
            budget: []));
    await launchAuthenticatedApp(tester, fundraiserService: service);
    await tester.tap(find.byTooltip('Profile'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Фонды'));
    await tester.pumpAndSettle();
    expect(find.text('Реальный фонд'), findsOneWidget);
    expect(find.text('Фонд «Умут»'), findsOneWidget);
    await tester.tap(find.text('Реальный фонд'));
    await tester.pumpAndSettle();
    expect(find.text('Реальный сбор'), findsOneWidget);
  });

  testWidgets('profile menu opens donations and their video reports',
      (tester) async {
    await launchAuthenticatedApp(tester);

    expect(find.text('Все сборы'), findsOneWidget);

    await tester.tap(find.byTooltip('Profile'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Мои пожертвования'));
    await tester.pumpAndSettle();

    expect(find.byType(ProfileHistoryScreen), findsOneWidget);
    expect(find.text('Мои пожертвования'), findsOneWidget);
    expect(find.text('1 650 сом'), findsOneWidget);
    expect(find.text('всего пожертвовано'), findsOneWidget);
    expect(find.text('4'), findsOneWidget);
    expect(find.text('Продукты для д/д №2'), findsOneWidget);
    expect(find.text('Школьные принадлежности'), findsOneWidget);
    expect(find.text('Операция для Гульсары'), findsOneWidget);
    await tester.scrollUntilVisible(find.text('Тёплая зима'), 200,
        scrollable: find.byType(Scrollable).last);
    expect(find.text('Тёплая зима'), findsOneWidget);
    await tester.scrollUntilVisible(find.text('Продукты для д/д №2'), -200,
        scrollable: find.byType(Scrollable).last);

    await tester.tap(find.text('Продукты для д/д №2'));
    await tester.pumpAndSettle();
    expect(find.byType(VideoReportDetailScreen), findsOneWidget);
    expect(find.text('Фонд «Умут»'), findsOneWidget);
    expect(find.text('Чек и накладная'), findsOneWidget);
    await tester.ensureVisible(find.byTooltip('Назад'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Назад'));
    await tester.pumpAndSettle();

    await tester.ensureVisible(find.byTooltip('Назад'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Назад'));
    await tester.pumpAndSettle();
    expect(find.text('Все сборы'), findsOneWidget);
  });

  testWidgets('donation filters show matching statuses', (tester) async {
    await launchAuthenticatedApp(tester);

    await tester.tap(find.byTooltip('Profile'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Мои пожертвования'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Ждём отчёт'));
    await tester.pumpAndSettle();
    expect(find.text('Школьные принадлежности'), findsOneWidget);
    expect(find.text('Продукты для д/д №2'), findsNothing);
    expect(find.text('Операция для Гульсары'), findsNothing);

    await tester.tap(find.text('С видео'));
    await tester.pumpAndSettle();
    expect(find.text('Продукты для д/д №2'), findsOneWidget);
    expect(find.text('Тёплая зима'), findsOneWidget);
    expect(find.text('Школьные принадлежности'), findsNothing);
  });

  testWidgets('profile menu opens searchable foundations and their campaigns',
      (tester) async {
    await launchAuthenticatedApp(tester);

    await tester.tap(find.byTooltip('Profile'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Фонды'));
    await tester.pumpAndSettle();

    expect(find.byType(FoundationsScreen), findsOneWidget);
    expect(find.text('Фонды'), findsOneWidget);
    expect(find.text('Фонд «Умут»'), findsOneWidget);
    expect(find.text('Фонд «Балаалык»'), findsOneWidget);
    expect(find.text('Фонд «Кайрымдуулук»'), findsOneWidget);
    expect(find.text('Фонд «Ак-Жол»'), findsOneWidget);
    expect(find.text('Фонд «Сайкал»'), findsOneWidget);

    await tester.tap(find.text('Фонд «Умут»'));
    await tester.pumpAndSettle();

    expect(find.text('Сборы фонда'), findsOneWidget);
    expect(find.text('Продукты для детского дома №2'), findsOneWidget);
    expect(find.text('Игрушки и книги для 30 детей'), findsOneWidget);

    expect(tester.getSize(find.byTooltip('Назад')).height, 52.0);
  });

  testWidgets('profile menu matches donation-focused labels', (tester) async {
    await launchAuthenticatedApp(tester);

    await tester.tap(find.byTooltip('Profile'));
    await tester.pumpAndSettle();

    expect(find.text('Тестовый пользователь'), findsOneWidget);
    expect(find.text('Мой профиль'), findsOneWidget);
    expect(find.text('Мои пожертвования'), findsOneWidget);
    expect(find.text('Фонды'), findsOneWidget);
    expect(find.text('КАБИНЕТ ФОНДА'), findsNothing);
    expect(find.text('Создать сбор'), findsNothing);
    expect(find.text('Сборы'), findsNothing);
    expect(find.text('Связаться с нами'), findsOneWidget);
    expect(find.text('Наши соцсети'), findsOneWidget);
    expect(find.text('Мой вклад'), findsNothing);
    expect(find.text('Собрать набор самому'), findsNothing);
  });

  testWidgets(
      'fundraiser details show foundation, budget and one-time donation',
      (tester) async {
    await launchAuthenticatedApp(tester);

    await tester.tap(find.text('Продукты для детского дома №2').first);
    await tester.pumpAndSettle();

    expect(find.byType(FundraiserDetailScreen), findsOneWidget);
    expect(find.text('Что купит фонд'), findsOneWidget);
    expect(find.text('Молочные продукты'), findsOneWidget);
    expect(find.text('Помочь 300 сом'), findsOneWidget);

    await tester.tap(find.text('Помочь 300 сом'));
    await tester.pumpAndSettle();
    expect(find.byType(PaymentScreen), findsOneWidget);
    expect(find.text('300 сом'), findsOneWidget);
  });

  testWidgets('profile history opens detailed delivery information',
      (tester) async {
    await launchAuthenticatedApp(tester);

    await tester.tap(find.byTooltip('Profile'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Мой профиль'));
    await tester.pumpAndSettle();

    expect(find.byType(ProfileScreen), findsOneWidget);
    expect(find.text('1 650'), findsOneWidget);
    expect(find.text('Видеоотчёты'), findsOneWidget);

    await tester.tap(find.text('Продукты для д/д №2'));
    await tester.pumpAndSettle();
    expect(find.byType(VideoReportDetailScreen), findsOneWidget);
    expect(find.text('Продукты для детского дома №2'), findsOneWidget);
    expect(find.text('Смотреть на YouTube'), findsOneWidget);
  });

  testWidgets('profile video reports open their test detail page',
      (tester) async {
    await launchAuthenticatedApp(tester);

    await tester.tap(find.byTooltip('Profile'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Мой профиль'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Все').last);
    await tester.tap(find.text('Все').last);
    await tester.pumpAndSettle();

    expect(find.byType(VideoReportsScreen), findsOneWidget);
    expect(find.text('Продукты для детского дома №2'), findsOneWidget);
    await tester.tap(find.text('Продукты для детского дома №2'));
    await tester.pumpAndSettle();

    expect(find.byType(VideoReportDetailScreen), findsOneWidget);
    expect(find.text('Чек и накладная'), findsOneWidget);
    await tester.ensureVisible(find.text('Открыть'));
    await tester.tap(find.text('Открыть'));
    await tester.pumpAndSettle();
    expect(find.text('ЧЕК'), findsOneWidget);
    expect(find.text('Закрыть'), findsOneWidget);
    await tester.ensureVisible(find.text('Закрыть'));
    await tester.tap(find.text('Закрыть'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Воспроизвести'));
    await tester.pumpAndSettle();
    expect(
      find.textContaining('воспроизведение пока не подключено'),
      findsOneWidget,
    );
  });

  testWidgets('profile settings support toggles, language and sign out',
      (tester) async {
    await launchAuthenticatedApp(tester);

    await tester.tap(find.byTooltip('Profile'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Мой профиль'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Настройки'));
    await tester.pumpAndSettle();

    expect(find.byType(ProfileSettingsScreen), findsOneWidget);
    expect(find.text('Пожертвовать анонимно'), findsOneWidget);
    expect(find.text('Видеоотчёты'), findsOneWidget);
    await tester.tap(find.text('Язык'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('English'));
    await tester.pumpAndSettle();
    expect(find.text('English'), findsOneWidget);

    await tester.ensureVisible(find.text('Выйти').last);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Выйти').last);
    await tester.pumpAndSettle();
    expect(find.text('Выйти из профиля?'), findsOneWidget);
    await tester.tap(find.text('Выйти').last);
    await tester.pumpAndSettle();
    expect(find.byType(AuthScreen), findsOneWidget);
  });

  testWidgets('profile supports phone without payment card selection',
      (tester) async {
    await launchAuthenticatedApp(tester);

    await tester.tap(find.byTooltip('Profile'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Мой профиль'));
    await tester.pumpAndSettle();

    await tester.drag(find.byType(ListView).first, const Offset(0, -700));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Личные данные'));
    expect(find.text('Личные данные'), findsOneWidget);
    expect(find.text('Телефон'), findsOneWidget);
    expect(find.text('Не указан'), findsOneWidget);
    expect(find.text('Банковская карта'), findsNothing);
    expect(find.text('Visa ···· 4242'), findsNothing);

    await tester.tap(find.text('Изменить').last);
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).last, '+996 555 123 456');
    await tester.tap(find.text('Сохранить'));
    await tester.pumpAndSettle();
    expect(find.text('+996 555 123 456'), findsOneWidget);
  });

  testWidgets('contact menu offers phone call or WhatsApp', (tester) async {
    await launchAuthenticatedApp(tester);

    await tester.tap(find.byTooltip('Profile'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Связаться с нами'));
    await tester.tap(find.text('Связаться с нами'));
    await tester.pumpAndSettle();

    expect(find.text('Позвонить'), findsOneWidget);
    expect(find.text('Написать в WhatsApp'), findsOneWidget);
    expect(find.text('+996 706 406 011'), findsNWidgets(2));
  });
}
