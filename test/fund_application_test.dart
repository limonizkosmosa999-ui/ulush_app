import 'dart:async';

import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:ulush/screens/foundations/fund_application_screen.dart';
import 'package:ulush/core/services/auth_service.dart';
import 'fake_auth_service.dart';

void main() {
  setUpAll(() {
    GoogleFonts.config.allowRuntimeFetching = false;
  });

  Widget app(Widget screen) => RepositoryProvider<AuthService>.value(
        value: FakeAuthService()
          ..session = const AppSession(
            uid: 'applicant',
            email: 'a@example.com',
            name: 'Applicant',
          ),
        child: MaterialApp(home: screen),
      );

  Future<void> fillForm(WidgetTester tester) async {
    await tester.enterText(find.byType(TextFormField).at(0), '  Помощь  ');
    await tester.enterText(find.byType(TextFormField).at(1), '  Алия  ');
    await tester.enterText(find.byType(TextFormField).at(2), 'a@example.com');
    await tester.enterText(find.byType(TextFormField).at(3), '+996 555 123 456');
    await tester.ensureVisible(find.text('Отправить заявку'));
  }

  testWidgets('validates contact information before submitting', (tester) async {
    var called = false;
    await tester.pumpWidget(app(
      FundApplicationScreen(
        submitApplication: ({
          required foundationName,
          required contactName,
          required email,
          required phone,
        }) async {
          called = true;
        },
      ),
    ));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Отправить заявку'));
    await tester.tap(find.text('Отправить заявку'));
    await tester.pump();

    expect(called, isFalse);
    expect(find.text('Заполните поле'), findsNWidgets(2));
    expect(find.text('Введите корректную почту'), findsOneWidget);
    expect(find.text('Введите корректный номер телефона'), findsOneWidget);
  });

  testWidgets('waits for confirmation and sends trimmed contact details',
      (tester) async {
    final request = Completer<void>();
    Map<String, String>? submitted;
    await tester.pumpWidget(app(
      FundApplicationScreen(
        submitApplication: ({
          required foundationName,
          required contactName,
          required email,
          required phone,
        }) {
          submitted = {
            'foundation': foundationName,
            'contact': contactName,
            'email': email,
            'phone': phone,
          };
          return request.future;
        },
      ),
    ));
    await tester.pumpAndSettle();
    await fillForm(tester);
    await tester.tap(find.text('Отправить заявку'));
    await tester.pump();
    expect(find.text('Отправляем…'), findsOneWidget);
    expect(find.text('Заявка отправлена'), findsNothing);
    expect(submitted, {
      'foundation': 'Помощь',
      'contact': 'Алия',
      'email': 'a@example.com',
      'phone': '+996 555 123 456',
    });

    request.complete();
    await tester.pumpAndSettle();
    expect(find.text('Заявка отправлена'), findsOneWidget);
    expect(find.textContaining('только после одобрения'), findsOneWidget);
  });

  testWidgets('reports a failed write without claiming success', (tester) async {
    await tester.pumpWidget(app(
      FundApplicationScreen(
        submitApplication: ({
          required foundationName,
          required contactName,
          required email,
          required phone,
        }) async {
          throw const PostgrestException(message: 'unavailable', code: 'unavailable');
        },
      ),
    ));
    await tester.pumpAndSettle();
    await fillForm(tester);
    await tester.tap(find.text('Отправить заявку'));
    await tester.pumpAndSettle();

    expect(find.textContaining('Не удалось отправить заявку'), findsOneWidget);
    expect(find.text('Заявка отправлена'), findsNothing);
    expect(find.text('Отправить заявку'), findsOneWidget);
  });
}
