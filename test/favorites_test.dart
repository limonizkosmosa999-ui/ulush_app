import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ulush/core/services/auth_service.dart';
import 'package:ulush/core/services/fundraiser_service.dart';
import 'package:ulush/logic/notifications/notifications_cubit.dart';
import 'package:ulush/screens/home/home_screen.dart';
import 'package:ulush/screens/home/widgets/fundraiser_card.dart';

import 'fake_fundraiser_service.dart';

const firstUser = AppSession(uid: 'first', email: 'a@example.com', name: 'A');
const secondUser = AppSession(uid: 'second', email: 'b@example.com', name: 'B');

Widget home(FakeFundraiserService service, AppSession session) =>
    RepositoryProvider<FundraiserService>.value(
      value: service,
      child: BlocProvider(
        create: (_) => NotificationsCubit(),
        child: MaterialApp(
          home: HomeScreen(isAuthenticated: true, session: session),
        ),
      ),
    );

Finder card(String id) => find.byWidgetPredicate(
      (widget) => widget is FundraiserCard && widget.fundraiser.id == id,
    );

Future<void> toggle(WidgetTester tester, String id) async {
  final finder = find.descendant(
    of: card(id),
    matching: find.byType(IconButton),
  );
  await tester.ensureVisible(finder);
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

class DelayedFavoritesService extends FakeFundraiserService {
  final firstLoad = Completer<Set<String>>();

  @override
  Future<Set<String>> loadFavorites(String userId) =>
      userId == firstUser.uid ? firstLoad.future : super.loadFavorites(userId);
}

void main() {
  testWidgets(
      'favorites survive a new home, include real items, and are private',
      (tester) async {
    final service = FakeFundraiserService();
    await service.publish(
      const AppSession(
          uid: 'fund', email: 'f@example.com', name: 'F', foundationId: 'f'),
      const FundraiserDraft(
          title: 'Реальный сбор',
          beneficiary: 'Получатели',
          target: 1000,
          deadline: 'Без срока',
          categoryId: 'food',
          budget: []),
    );
    await tester.pumpWidget(home(service, firstUser));
    await tester.pumpAndSettle();
    await toggle(tester, 'real-0');
    await toggle(tester, 'fundraiser_gulsara');
    expect(service.favorites[firstUser.uid], {'real-0', 'fundraiser_gulsara'});

    await tester.pumpWidget(const SizedBox());
    await tester.pumpWidget(home(service, firstUser));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Мои избранные'));
    await tester.tap(find.text('Мои избранные'));
    await tester.pumpAndSettle();
    expect(card('real-0'), findsOneWidget);
    expect(card('fundraiser_gulsara'), findsOneWidget);
    expect(find.byType(FundraiserCard), findsNWidgets(2));
    await toggle(tester, 'real-0');
    expect(card('real-0'), findsNothing);
    expect(service.favorites[firstUser.uid], {'fundraiser_gulsara'});

    await tester.pumpWidget(home(service, secondUser));
    await tester.pumpAndSettle();
    expect(find.byType(FundraiserCard), findsNothing);
    expect(find.text('Добавьте сборы в избранное, чтобы видеть их здесь'),
        findsOneWidget);
    await tester.tap(find.text('Все сборы'));
    await tester.pumpAndSettle();
    await toggle(tester, 'fundraiser_food_home');
    expect(service.favorites[secondUser.uid], {'fundraiser_food_home'});

    await tester.pumpWidget(home(service, firstUser));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Мои избранные'));
    await tester.tap(find.text('Мои избранные'));
    await tester.pumpAndSettle();
    expect(card('fundraiser_gulsara'), findsOneWidget);
    expect(find.byType(FundraiserCard), findsOneWidget);
  });

  testWidgets('loading and saving failures are visible and can be retried',
      (tester) async {
    final service = FakeFundraiserService()..failFavoritesLoad = true;
    await tester.pumpWidget(home(service, firstUser));
    await tester.pumpAndSettle();
    expect(find.text('Не удалось загрузить избранное.'), findsOneWidget);
    expect(
      tester
          .widget<FundraiserCard>(card('fundraiser_food_home'))
          .onToggleFavorite,
      isNull,
    );
    service.failFavoritesLoad = false;
    await tester.tap(find.text('Повторить'));
    await tester.pumpAndSettle();
    expect(find.text('Не удалось загрузить избранное.'), findsNothing);

    service.failFavoritesSave = true;
    await toggle(tester, 'fundraiser_food_home');
    expect(find.text('Не удалось сохранить избранное. Попробуйте ещё раз.'),
        findsOneWidget);
    expect(
        tester.widget<FundraiserCard>(card('fundraiser_food_home')).isFavorite,
        isFalse);
    service.failFavoritesSave = false;
    await toggle(tester, 'fundraiser_food_home');
    expect(service.favorites[firstUser.uid], {'fundraiser_food_home'});
  });

  testWidgets('a late response from another account cannot replace favorites',
      (tester) async {
    final service = DelayedFavoritesService();
    service.favorites[secondUser.uid] = {'fundraiser_food_home'};
    await tester.pumpWidget(home(service, firstUser));
    await tester.pump();
    await tester.pumpWidget(home(service, secondUser));
    await tester.pumpAndSettle();
    service.firstLoad.complete({'fundraiser_gulsara'});
    await tester.pumpAndSettle();
    await tester.tap(find.text('Мои избранные'));
    await tester.pumpAndSettle();
    expect(card('fundraiser_food_home'), findsOneWidget);
    expect(card('fundraiser_gulsara'), findsNothing);
  });
}
