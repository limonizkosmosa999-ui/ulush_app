import 'package:flutter/material.dart';
import '../../core/constants/app_images.dart';

class AppLogo extends StatelessWidget {
  final double size;

  const AppLogo({super.key, required this.size});

  @override
  Widget build(BuildContext context) {
    return Image.asset(
      AppImages.splashLogo,
      width: size,
      height: size,
      fit: BoxFit.contain,
    );
  }
}
