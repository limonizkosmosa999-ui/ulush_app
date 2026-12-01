import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ulush/logic/notifications/notifications_cubit.dart';
import 'package:ulush/screens/home/widgets/header.dart';
import 'package:ulush/screens/notifications/notifications_screen.dart';
import 'auth_test_helpers.dart';

void main() {
  for (final size in [const Size(390, 844), const Size(1024, 768)]) {
    testWidgets('notification sheet stays at the bottom on $size',
        (tester) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = size;
      tester.view.padding = const FakeViewPadding(bottom: 24);
      addTearDown(tester.view.resetDevicePixelRatio);
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetPadding);

      await tester.pumpWidget(
        BlocProvider(
          create: (_) => NotificationsCubit(),
          child: MaterialApp(
            home: Scaffold(
              body: HomeHeader(onSearchChanged: (_) {}),
            ),
          ),
        ),
      );
      await tester.tap(find.byTooltip('Notifications'));
      await tester.pumpAndSettle();

      final sheet = tester.getRect(
        find.byKey(const ValueKey('notifications-sheet')),
      );
      expect(sheet.bottom, size.height - 24);
      expect(sheet.width, size.width < 580 ? size.width : 580);
      expect(sheet.center.dx, size.width / 2);
    });
  }

  testWidgets('notification bell opens the designed bottom sheet',
      (tester) async {
    await launchAuthenticatedApp(tester);

    final notificationButton = find.byTooltip('Notifications');
    expect(notificationButton, findsOneWidget);
    final notificationIcon = tester.getRect(
      find.byIcon(Icons.notifications_none_rounded),
    );
    final unreadIndicator =
        tester.getRect(find.byKey(const ValueKey('home-unread-indicator')));
    expect(unreadIndicator.center.dx, greaterThan(notificationIcon.center.dx));
    expect(unreadIndicator.center.dy, lessThan(notificationIcon.center.dy));

    await tester.tap(notificationButton);
    await tester.pumpAndSettle();

    expect(find.byType(NotificationsScreen), findsOneWidget);
    expect(find.text('Уведомления'), findsOneWidget);
    expect(find.text('Прочитать все'), findsOneWidget);
    expect(
      find.text('Видеоотчёт готов: продукты для детского дома №2'),
      findsOneWidget,
    );
    expect(find.text('Сбор закрыт: школьные принадлежности'), findsOneWidget);
    expect(find.text('Платёж 300 сом получен'), findsOneWidget);
    expect(find.text('Смотреть видео'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text('Сбор для Гульсары собрал 64%'),
      200,
      scrollable: find
          .descendant(
            of: find.byType(NotificationsScreen),
            matching: find.byType(Scrollable),
          )
          .first,
    );
    expect(find.text('Сбор для Гульсары собрал 64%'), findsOneWidget);

    await tester.tap(find.text('Прочитать все'));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('home-unread-indicator')), findsNothing);

    await tester.tapAt(const Offset(20.0, 20.0));
    await tester.pumpAndSettle();
    expect(find.byType(NotificationsScreen), findsNothing);
  });
}
