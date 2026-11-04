import 'package:flutter/material.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_sizes.dart';
import '../../core/constants/app_text_styles.dart';

/// Основная кнопка действия (CTA) в стиле iOS minimalist.
///
/// По умолчанию окрашена в благородный зеленый цвет [AppColors.green]
/// с белым текстом и скруглением формы пилюли.
class PrimaryButton extends StatelessWidget {
  /// Текст на кнопке.
  final String text;

  /// Опциональная иконка перед текстом.
  final IconData? icon;

  /// Обработчик нажатия.
  final VoidCallback? onPressed;

  /// Фоновый цвет кнопки.
  final Color backgroundColor;

  /// Цвет текста и иконки.
  final Color textColor;

  /// Растягивать ли кнопку на всю доступную ширину.
  final bool isFullWidth;

  /// Внутренние отступы.
  final EdgeInsetsGeometry padding;

  const PrimaryButton({
    super.key,
    required this.text,
    this.icon,
    required this.onPressed,
    this.backgroundColor = AppColors.green,
    this.textColor = AppColors.white,
    this.isFullWidth = false,
    this.padding = const EdgeInsets.symmetric(
      horizontal: AppSizes.p20,
      vertical: AppSizes.p12,
    ),
  });

  @override
  Widget build(BuildContext context) {
    final buttonContent = Container(
      padding: padding,
      decoration: BoxDecoration(
        color: onPressed != null ? backgroundColor : AppColors.line,
        borderRadius: BorderRadius.circular(AppSizes.pillRadius),
      ),
      child: Row(
        mainAxisSize: isFullWidth ? MainAxisSize.max : MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          if (icon != null) ...[
            Icon(
              icon,
              size: AppSizes.iconMedium,
              color: textColor,
            ),
            const SizedBox(width: AppSizes.p8),
          ],
          Text(
            text,
            style: AppTextStyles.button.copyWith(color: textColor),
          ),
        ],
      ),
    );

    return GestureDetector(
      onTap: onPressed,
      behavior: HitTestBehavior.opaque,
      child: buttonContent,
    );
  }
}
