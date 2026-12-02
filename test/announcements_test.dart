import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ulush/core/services/auth_service.dart';
import 'package:ulush/core/services/fundraiser_service.dart';
import 'package:ulush/main.dart';
import 'package:ulush/logic/notifications/notifications_cubit.dart';
import 'package:ulush/screens/foundations/fund_announcements_screen.dart';
import 'package:ulush/screens/notifications/notifications_screen.dart';

import 'fake_auth_service.dart';
import 'fake_fundraiser_service.dart';

void main() {
  const foundation = AppSession(
    uid: 'foundation',
    email: 'fund@example.com',
    name: 'Фонд',
    foundationId: 'approved-foundation',
  );
  const donor = AppSession(uid: 'donor', email: 'a@example.com', name: 'A');

  testWidgets('foundation publishes globally and saves targeted draft',
      (tester) async {
    tester.view.physicalSize = const Size(360, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final auth = FakeAuthService()..session = foundation;
    final service = FakeFundraiserService();
    await service.publish(
        foundation,
        const FundraiserDraft(
          title: 'Сбор',
          beneficiary: 'Получатели',
          target: 1000,
          deadline: '2027-01-01',
          categoryId: 'food',
          budget: [],
        ));
    await tester.pumpWidget(MultiRepositoryProvider(
      providers: [
        RepositoryProvider<AuthService>.value(value: auth),
        RepositoryProvider<FundraiserService>.value(value: service),
      ],
      child: const MaterialApp(home: FundAnnouncementsScreen()),
    ));
    await tester.pumpAndSettle();
    expect(find.text('ДЕМО: примеры объявлений'), findsOneWidget);
    expect(find.text('Примеры не отправлены и не сохранены в Supabase.'),
        findsOneWidget);
    await tester.tap(find.text('Опубликовать'));
    await tester.pumpAndSettle();
    expect(service.announcements, isEmpty);

    await tester.enterText(find.byType(TextField), 'Общая новость');
    await tester.tap(find.text('Опубликовать'));
    await tester.pumpAndSettle();
    expect(service.announcements.single.status, 'published');
    expect(service.announcements.single.message, 'Общая новость');

    await tester.tap(find.text('Все пользователи').first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Сбор').last);
    await tester.pumpAndSettle();
    expect(find.textContaining('не будет отправлено'), findsOneWidget);
    await tester.enterText(find.byType(TextField), 'Новость сбора');
    await tester.tap(find.text('Сохранить черновик'));
    await tester.pumpAndSettle();
    expect(service.announcements.last.status, 'draft');
    expect(service.announcements.last.campaignId, 'real-0');
    expect((await service.watchAnnouncements('donor').first).length, 1);
    expect(tester.takeException(), isNull);
  });

  testWidgets('notifications mark only the current user as read',
      (tester) async {
    final service = FakeFundraiserService();
    await service.createAnnouncement(foundation, 'Общая новость', null);
    await service.createAnnouncement(foundation, 'Черновик', 'real-0');
    await tester.pumpWidget(RepositoryProvider<FundraiserService>.value(
      value: service,
      child: BlocProvider(
        create: (_) => NotificationsCubit(),
        child: const MaterialApp(
          home: Scaffold(body: NotificationsScreen(session: donor)),
        ),
      ),
    ));
    await tester.pumpAndSettle();
    expect(find.text('Общая новость'), findsOneWidget);
    expect(find.text('Черновик'), findsNothing);
    await tester.tap(find.text('Прочитать все'));
    await tester.pumpAndSettle();
    expect((await service.watchAnnouncements('donor').first).single.isRead,
        isTrue);
    expect((await service.watchAnnouncements('other').first).single.isRead,
        isFalse);
  });

  testWidgets('unread indicator survives search and clears after reading',
      (tester) async {
    final service = FakeFundraiserService();
    await service.createAnnouncement(foundation, 'Общая новость', null);
    final auth = FakeAuthService()..session = donor;
    await tester.pumpWidget(UlushApp(
        showSplash: false, authService: auth, fundraiserService: service));
    await tester.pumpAndSettle();
    final indicator = find.byKey(const ValueKey('home-unread-indicator'));
    expect(indicator, findsOneWidget);
    await tester.tap(find.byTooltip('Поиск'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Закрыть поиск'));
    await tester.pumpAndSettle();
    expect(indicator, findsOneWidget);
    await tester.tap(find.byTooltip('Notifications'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Прочитать все'));
    await tester.pumpAndSettle();
    expect(indicator, findsNothing);
    await auth.signOut();
    await tester.pumpAndSettle();
    expect(indicator, findsNothing);
    expect(tester.takeException(), isNull);
  });
}
