import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ulush/screens/notifications/notifications_screen.dart';
import 'auth_test_helpers.dart';

void main() {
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
    expect(find.text('Сбор для Гульсары собрал 64%'), findsOneWidget);
    expect(find.text('Смотреть видео'), findsOneWidget);

    await tester.tap(find.text('Прочитать все'));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('home-unread-indicator')), findsNothing);

    await tester.tapAt(const Offset(20.0, 20.0));
    await tester.pumpAndSettle();
    expect(find.byType(NotificationsScreen), findsNothing);
  });
}
