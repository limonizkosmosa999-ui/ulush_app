import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ulush/screens/fundraisers/fundraiser_detail_screen.dart';
import 'package:ulush/screens/fundraisers/payment_screen.dart';
import 'package:ulush/screens/fundraisers/payment_failure_screen.dart';
import 'package:ulush/screens/fundraisers/payment_success_screen.dart';
import 'package:ulush/screens/home/home_screen.dart';
import 'package:ulush/screens/home/widgets/fundraiser_card.dart';
import 'package:ulush/screens/home/widgets/header.dart';
import 'auth_test_helpers.dart';

void main() {
  testWidgets('home shows foundation campaigns and recent reports',
      (tester) async {
    await launchAuthenticatedApp(tester);

    expect(find.byType(HomeScreen), findsOneWidget);
    expect(find.byType(HomeHeader), findsOneWidget);
    expect(find.text('Ulush'), findsOneWidget);
    expect(find.byTooltip('Поиск'), findsOneWidget);
    expect(find.text('Все сборы'), findsOneWidget);
    expect(find.text('Мои избранные'), findsOneWidget);
    expect(find.text('Продукты для детского дома №2'), findsOneWidget);
    expect(find.text('Фонд «Умут»'), findsWidgets);
    expect(find.text('Недавние видеоотчёты'), findsOneWidget);
    expect(find.byType(FundraiserCard), findsNWidgets(12));
    expect(find.text('Ready–made Help Kits'), findsNothing);
  });

  testWidgets('campaign category chips filter fundraiser cards',
      (tester) async {
    await launchAuthenticatedApp(tester);

    await tester.tap(find.text('Еда'));
    await tester.pumpAndSettle();

    expect(find.byType(FundraiserCard), findsNWidgets(3));
    expect(find.text('Продукты для детского дома №2'), findsOneWidget);
    expect(find.text('Горячее питание для школьников'), findsOneWidget);
    expect(find.text('Питание для семей с детьми'), findsOneWidget);
    expect(find.text('Школьные принадлежности для 18 ребят'), findsNothing);

    for (final (category, title) in [
      ('Тепло', 'Тёплые одеяла для семей'),
      ('Школа', 'Учебники для сельской школы'),
      ('Игрушки', 'Развивающие игры для малышей'),
      ('Другое', 'Гигиенические наборы для семей'),
    ]) {
      await tester.ensureVisible(find.text(category));
      await tester.pumpAndSettle();
      await tester.tap(find.text(category));
      await tester.pumpAndSettle();
      expect(find.text(title), findsOneWidget);
    }

    await tester.ensureVisible(find.text('Все'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Все'));
    await tester.pumpAndSettle();
    expect(find.byType(FundraiserCard), findsNWidgets(12));
  });

  testWidgets('Gulsara appears in the first row on a laptop', (tester) async {
    tester.view.physicalSize = const Size(1024, 768);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await launchAuthenticatedApp(tester);

    final firstCard = tester.getRect(find.byType(FundraiserCard).at(0));
    final gulsara = find.ancestor(
      of: find.text('Операция для Гульсары, 71 год'),
      matching: find.byType(FundraiserCard),
    );
    final gulsaraCard = tester.getRect(gulsara);
    expect(gulsaraCard.top, firstCard.top);
    expect(gulsaraCard.bottom, lessThan(768));
  });

  testWidgets('donation opens payment and payment success screens',
      (tester) async {
    await launchAuthenticatedApp(tester);

    await tester.tap(find.byType(FundraiserCard).first);
    await tester.pumpAndSettle();

    expect(find.byType(FundraiserDetailScreen), findsOneWidget);
    expect(find.text('Фонд «Умут»'), findsOneWidget);
    expect(find.text('✓ Проверенный фонд · 31 отчёт'), findsOneWidget);
    expect(find.text('Что купит фонд'), findsOneWidget);
    expect(find.text('Крупы и макароны'), findsOneWidget);
    expect(find.text('Что будет дальше'), findsOneWidget);
    await tester.tap(find.text('Помочь 300 сом'));
    await tester.pumpAndSettle();
    expect(find.byType(PaymentScreen), findsOneWidget);
    expect(find.text('Оплата'), findsOneWidget);
    expect(find.text('300 сом'), findsOneWidget);
    expect(find.byKey(const ValueKey('payment-qr-code')), findsOneWidget);
    expect(find.text('Банковская карта'), findsNothing);
    expect(find.text('MBank'), findsNothing);
    expect(find.text('Оплатить 309 сом'), findsNothing);
    expect(find.text('Посмотреть демо подтверждения'), findsOneWidget);
    expect(find.text('Оплата не прошла?'), findsOneWidget);

    await tester.tap(find.text('Посмотреть демо подтверждения'));
    await tester.pumpAndSettle();
    expect(find.byType(PaymentSuccessScreen), findsOneWidget);
    expect(find.text('Демонстрация оплаты'), findsOneWidget);
    expect(find.text('300 сом'), findsOneWidget);
    expect(find.text('Скачать'), findsOneWidget);
    expect(find.text('Включить пуш о видеоотчёте'), findsNothing);
    expect(find.textContaining('Платёж не выполнялся'), findsOneWidget);

    await tester.tap(find.text('К сборам'));
    await tester.pumpAndSettle();
    expect(find.byType(HomeScreen), findsOneWidget);
  });

  testWidgets('failed payment can return to the QR and retry', (tester) async {
    await launchAuthenticatedApp(tester);
    await tester.tap(find.byType(FundraiserCard).first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Помочь 300 сом'));
    await tester.pumpAndSettle();

    await tester.ensureVisible(find.text('Оплата не прошла?'));
    await tester.tap(find.text('Оплата не прошла?'));
    await tester.pumpAndSettle();
    expect(find.byType(PaymentFailureScreen), findsOneWidget);
    expect(find.text('Оплата не прошла'), findsOneWidget);
    expect(find.text('Попробовать снова'), findsOneWidget);

    await tester.tap(find.text('Попробовать снова'));
    await tester.pumpAndSettle();
    expect(find.byType(PaymentFailureScreen), findsNothing);
    expect(find.byType(PaymentScreen), findsOneWidget);
    expect(find.byKey(const ValueKey('payment-qr-code')), findsOneWidget);
  });

  testWidgets('category chip labels fit their tappable areas', (tester) async {
    await launchAuthenticatedApp(tester);

    final labelSize = tester.getSize(find.text('Все'));
    final chip = find.ancestor(
      of: find.text('Все'),
      matching: find.byType(InkWell),
    );

    expect(tester.getSize(chip.first).width, greaterThan(labelSize.width));
    expect(tester.getSize(chip.first).height, lessThan(40));
    expect(find.text('Еда'), findsOneWidget);

    final scopeButton = find.ancestor(
      of: find.text('Все сборы'),
      matching: find.byType(InkWell),
    );
    expect(tester.getSize(scopeButton.first).height, 36);
    expect(
      tester.getSize(find.byTooltip('Поиск')).height,
      44,
    );
    expect(
      tester.getSize(find.byTooltip('Notifications')).height,
      44,
    );
  });

  testWidgets('home search expands inline and filters campaigns',
      (tester) async {
    await launchAuthenticatedApp(tester);

    await tester.tap(find.byTooltip('Поиск'));
    await tester.pumpAndSettle();
    expect(find.byType(TextField), findsOneWidget);
    expect(find.byType(HomeScreen), findsOneWidget);

    await tester.enterText(find.byType(TextField), 'продукты');
    await tester.pumpAndSettle();
    expect(find.text('Продукты для детского дома №2'), findsOneWidget);
    expect(find.text('Продукты и уголь для приюта «Закат»'), findsOneWidget);
    expect(find.text('Горячее питание для школьников'), findsOneWidget);
    expect(find.byType(FundraiserCard), findsNWidgets(3));

    await tester.tap(find.byTooltip('Закрыть поиск'));
    await tester.pumpAndSettle();
    expect(find.byType(TextField), findsNothing);
    expect(find.byType(FundraiserCard), findsNWidgets(12));
  });

  testWidgets('home favorites filter toggles fundraiser cards', (tester) async {
    await launchAuthenticatedApp(tester);
    expect(find.byType(FundraiserCard), findsNWidgets(12));

    await tester.tap(find.byTooltip('В избранное').first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Мои избранные'));
    await tester.pumpAndSettle();
    expect(find.byType(FundraiserCard), findsOneWidget);
    expect(find.byTooltip('Убрать из избранного'), findsOneWidget);
  });

  testWidgets('home help button opens fundraiser details', (tester) async {
    await launchAuthenticatedApp(tester);

    await tester.tap(find.widgetWithText(FilledButton, 'Помочь').first);
    await tester.pumpAndSettle();

    expect(find.byType(FundraiserDetailScreen), findsOneWidget);
    expect(find.text('Что будет дальше'), findsOneWidget);
    expect(find.text('Разовое пожертвование · без аккаунта'), findsNothing);
    expect(find.textContaining('Уже помогли'), findsNothing);
  });

  testWidgets('custom donation amount opens payment with entered amount',
      (tester) async {
    await launchAuthenticatedApp(tester);
    await tester.tap(find.byType(FundraiserCard).first);
    await tester.pumpAndSettle();

    await tester.tap(find.text('Своя'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), '700');
    await tester.tap(find.text('Выбрать'));
    await tester.pumpAndSettle();
    expect(find.text('Помочь 700 сом'), findsOneWidget);

    await tester.tap(find.text('Помочь 700 сом'));
    await tester.pumpAndSettle();
    expect(find.byType(PaymentScreen), findsOneWidget);
    expect(find.text('700 сом'), findsOneWidget);
    expect(find.text('Посмотреть демо подтверждения'), findsOneWidget);
    expect(find.text('700 сом'), findsOneWidget);
  });
}
