import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ulush/main.dart';
import 'package:ulush/screens/auth/auth_screen.dart';
import 'package:ulush/screens/home/home_screen.dart';

void main() {
  testWidgets('demo credentials sign in and open the home screen',
      (tester) async {
    await tester.pumpWidget(const UlushApp());
    await tester.pumpAndSettle();

    expect(find.byType(AuthScreen), findsOneWidget);
    expect(find.byType(Image), findsOneWidget);
    expect(find.textContaining('demo@ulush.kg'), findsOneWidget);
    expect(find.textContaining('ulush123'), findsOneWidget);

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
  });

  testWidgets('guest continues to the home screen without signing in',
      (tester) async {
    await tester.pumpWidget(const UlushApp());
    await tester.pumpAndSettle();

    expect(find.byType(AuthScreen), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('continue-as-guest')));
    await tester.pumpAndSettle();

    expect(find.byType(HomeScreen), findsOneWidget);
    expect(find.byType(AuthScreen), findsNothing);
  });

  testWidgets('foundation registration selects a foundation and reports status',
      (tester) async {
    await tester.pumpWidget(const UlushApp());
    await tester.pumpAndSettle();

    await tester.tap(find.text('Регистрация').first);
    await tester.pumpAndSettle();
    expect(find.text('Ваше имя'), findsOneWidget);
    expect(find.text('Фонд'), findsOneWidget);

    await tester.enterText(find.byType(TextFormField).at(0), 'Айгерим');
    await tester.enterText(
      find.byType(TextFormField).at(1),
      'aigerim@example.com',
    );
    await tester.enterText(find.byType(TextFormField).at(2), 'password123');
    final foundationPicker = find.byType(DropdownButtonFormField<String>);
    await tester.ensureVisible(foundationPicker);
    await tester.tap(foundationPicker);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Фонд «Умут»').last);
    await tester.pumpAndSettle();
    await tester.ensureVisible(
      find.widgetWithText(FilledButton, 'Зарегистрироваться'),
    );
    await tester.tap(find.widgetWithText(FilledButton, 'Зарегистрироваться'));
    await tester.pumpAndSettle();

    expect(find.text('Пока недоступно'), findsOneWidget);
    expect(find.textContaining('Регистрация аккаунтов'), findsOneWidget);
  });
}
