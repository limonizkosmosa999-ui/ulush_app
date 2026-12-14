import 'package:flutter/material.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_sizes.dart';
import '../../core/constants/app_text_styles.dart';

/// Переиспользуемый виджет пилюли (чипа) со скруглением 999.
///
/// Используется для выбора города, бейджей статусов и тегов категорий.
class PillChip extends StatelessWidget {
  /// Текст внутри чипа.
  final String label;

  /// Опциональная иконка слева от текста.
  final IconData? icon;

  /// Цвет фона пилюли.
  final Color backgroundColor;

  /// Цвет текста и иконки.
  final Color textColor;

  /// Цвет обводки (если null, то без обводки).
  final Color? borderColor;

  /// Внутренние отступы.
  final EdgeInsetsGeometry padding;

  /// Действие при нажатии.
  final VoidCallback? onTap;

  const PillChip({
    super.key,
    required this.label,
    this.icon,
    this.backgroundColor = AppColors.card,
    this.textColor = AppColors.ink,
    this.borderColor,
    this.padding = const EdgeInsets.symmetric(
      horizontal: AppSizes.p12,
      vertical: AppSizes.p8,
    ),
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final chipContent = Container(
      padding: padding,
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(AppSizes.pillRadius),
        border: borderColor != null
            ? Border.all(color: borderColor!, width: 1.0)
            : null,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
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
            label,
            style: AppTextStyles.chip.copyWith(color: textColor),
          ),
        ],
      ),
    );

    if (onTap == null) {
      return chipContent;
    }

    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: chipContent,
    );
  }
}
