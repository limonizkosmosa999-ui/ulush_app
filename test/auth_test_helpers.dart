import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ulush/main.dart';

Future<void> launchAuthenticatedApp(WidgetTester tester) async {
  await tester.pumpWidget(const UlushApp(showSplash: false));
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
