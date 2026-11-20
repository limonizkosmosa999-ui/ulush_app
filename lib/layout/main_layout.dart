import 'package:flutter/material.dart';
import '../screens/home/home_screen.dart';

/// Корневой экран приложения с главной лентой сборов.
class MainLayout extends StatelessWidget {
  final bool isAuthenticated;
  final bool isFoundationAccount;

  const MainLayout({
    super.key,
    this.isAuthenticated = false,
    this.isFoundationAccount = false,
  });

  @override
  Widget build(BuildContext context) {
    return HomeScreen(
      isAuthenticated: isAuthenticated,
      isFoundationAccount: isFoundationAccount,
    );
  }
}
