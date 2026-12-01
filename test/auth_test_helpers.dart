import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ulush/main.dart';
import 'fake_auth_service.dart';
import 'fake_fundraiser_service.dart';

Future<void> launchAuthenticatedApp(WidgetTester tester,
    {FakeFundraiserService? fundraiserService}) async {
  await tester.pumpWidget(UlushApp(
    showSplash: false,
    authService: FakeAuthService(),
    fundraiserService: fundraiserService ?? FakeFundraiserService(),
  ));
  await tester.pumpAndSettle();
  await tester.tap(find.byTooltip('Profile'));
  await tester.pumpAndSettle();
  await tester.enterText(
    find.byType(TextFormField).at(0),
    'demo@ulush.kg',
  );
  await tester.enterText(find.byType(TextFormField).at(1), 'ulush123');
  final signInButton = find.widgetWithText(FilledButton, 'Войти');
  await tester.ensureVisible(signInButton);
  await tester.tap(signInButton);
  await tester.pumpAndSettle();
}
