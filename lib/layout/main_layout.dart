import 'package:flutter/material.dart';
import '../screens/home/home_screen.dart';

/// Корневой экран приложения с главной лентой сборов.
class MainLayout extends StatelessWidget {
  const MainLayout({super.key});

  @override
  Widget build(BuildContext context) {
    return const HomeScreen();
  }
}
