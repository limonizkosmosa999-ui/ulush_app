import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../core/services/auth_service.dart';
import 'main_layout.dart';

class SessionHome extends StatelessWidget {
  const SessionHome({super.key});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<AppSession?>(
      stream: context.read<AuthService>().watchSession(),
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return const Scaffold(
            body: Center(
              child: Text(
                'Не удалось загрузить аккаунт. Проверьте соединение и '
                'перезапустите приложение.',
              ),
            ),
          );
        }
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(body: Center(child: CircularProgressIndicator()));
        }
        final session = snapshot.data;
        return MainLayout(
          isAuthenticated: session != null,
          isFoundationAccount: session?.isFoundation ?? false,
          session: session,
        );
      },
    );
  }
}
