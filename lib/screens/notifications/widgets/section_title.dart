import 'package:flutter/material.dart';
import '../../../core/constants/app_sizes.dart';
import '../../../core/constants/app_text_styles.dart';

/// Заголовок секции списка уведомлений (например, "NEW", "EARLIER").
///
/// Отображается аккуратным полужирным шрифтом с увеличенным межбуквенным
/// интервалом в верхнем регистре.
class SectionTitle extends StatelessWidget {
  /// Текст заголовка секции.
  final String title;

  const SectionTitle({
    super.key,
    required this.title,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSizes.p16,
        vertical: AppSizes.p8,
      ),
      child: Text(
        title.toUpperCase(),
        style: AppTextStyles.caption,
      ),
    );
  }
}
