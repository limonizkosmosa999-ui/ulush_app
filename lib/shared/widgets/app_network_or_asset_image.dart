import 'package:flutter/material.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_sizes.dart';

/// Безопасный виджет отображения картинок из ассетов.
///
/// Если файл еще не добавлен на диск, виджет перехватывает ошибку через
/// [Image.asset.errorBuilder] и рисует аккуратную фирменную заглушку цвета
/// [AppColors.card] с иконкой, предотвращая сбой приложения.
class AppNetworkOrAssetImage extends StatelessWidget {
  /// Путь к файлу изображения в папке assets.
  final String imagePath;

  /// Ширина изображения.
  final double? width;

  /// Высота изображения.
  final double? height;

  /// Режим масштабирования изображения.
  final BoxFit fit;

  /// Радиус скругления углов.
  final BorderRadius? borderRadius;

  /// Иконка для отображения в случае отсутствия файла на диске.
  final IconData fallbackIcon;

  const AppNetworkOrAssetImage({
    super.key,
    required this.imagePath,
    this.width,
    this.height,
    this.fit = BoxFit.cover,
    this.borderRadius,
    this.fallbackIcon = Icons.image_outlined,
  });

  @override
  Widget build(BuildContext context) {
    Widget placeholder() => Container(
          width: width,
          height: height,
          decoration: BoxDecoration(
            color: AppColors.card,
            borderRadius: borderRadius,
          ),
          child: Center(
            child: Icon(
              fallbackIcon,
              color: AppColors.inkSoft.withValues(alpha: 0.6),
              size: (height != null && height! < 60)
                  ? AppSizes.iconMedium
                  : AppSizes.iconXLarge,
            ),
          ),
        );
    if (imagePath.isEmpty) return placeholder();
    final isNetwork = Uri.tryParse(imagePath)?.scheme == 'https' ||
        Uri.tryParse(imagePath)?.scheme == 'http';
    final imageWidget = isNetwork
        ? Image.network(imagePath,
            width: width,
            height: height,
            fit: fit,
            errorBuilder: (context, error, stackTrace) => placeholder())
        : Image.asset(imagePath,
            width: width,
            height: height,
            fit: fit,
            errorBuilder: (context, error, stackTrace) => placeholder());

    if (borderRadius != null) {
      return ClipRRect(
        borderRadius: borderRadius!,
        child: imageWidget,
      );
    }

    return imageWidget;
  }
}
