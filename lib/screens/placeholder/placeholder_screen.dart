import 'package:flutter/material.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_sizes.dart';
import '../../core/constants/app_text_styles.dart';
import '../../shared/widgets/app_back_button.dart';

/// Простой экран-заглушка для разделов, которые появятся позже.
///
/// Отображает центрированное название раздела и информационную иконку.
class PlaceholderScreen extends StatelessWidget {
  /// Название раздела.
  final String title;

  /// Иконка для отображения в центре.
  final IconData icon;

  const PlaceholderScreen({
    super.key,
    required this.title,
    this.icon = Icons.hourglass_empty_rounded,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          children: [
            const Align(
              alignment: Alignment.centerLeft,
              child: AppBackButton(),
            ),
            Expanded(
              child: Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Container(
                      width: 72.0,
                      height: 72.0,
                      decoration: const BoxDecoration(
                        color: AppColors.card,
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        icon,
                        size: AppSizes.iconXLarge,
                        color: AppColors.inkSoft,
                      ),
                    ),
                    const SizedBox(height: AppSizes.p16),
                    Text(
                      title,
                      style: AppTextStyles.h1,
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: AppSizes.p8),
                    Text(
                      'Этот раздел появится позже',
                      style: AppTextStyles.bodySoft,
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
