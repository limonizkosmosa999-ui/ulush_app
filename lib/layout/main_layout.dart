import 'package:flutter/material.dart';
import '../screens/home/home_screen.dart';
import '../core/services/auth_service.dart';

/// Корневой экран приложения с главной лентой сборов.
class MainLayout extends StatelessWidget {
  final bool isAuthenticated;
  final bool isFoundationAccount;
  final AppSession? session;

  const MainLayout({
    super.key,
    this.isAuthenticated = false,
    this.isFoundationAccount = false,
    this.session,
  });

  @override
  Widget build(BuildContext context) {
    return HomeScreen(
      isAuthenticated: isAuthenticated,
      isFoundationAccount: isFoundationAccount,
      session: session,
    );
  }
}
