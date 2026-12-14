import 'package:flutter/material.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_sizes.dart';
import '../../../core/constants/app_text_styles.dart';
import '../../../models/notification_item.dart';
import '../../../shared/widgets/app_network_or_asset_image.dart';

/// Карточка уведомления из второго макета (Notifications).
///
/// Поддерживает 3 стиля:
/// 1. Baby-blue ([AppColors.greenTint]) с кнопкой «Watch video» для главного отчета.
/// 2. Бежевый контейнер ([AppColors.card]) для остальных свежих уведомлений.
/// 3. Белый контейнер с тонкой рамкой ([AppColors.line]) для секции EARLIER.
class NotificationCard extends StatelessWidget {
  /// Модель уведомления.
  final NotificationItem item;

  /// Колбэк для кнопки просмотра видео.
  final VoidCallback? onWatchVideo;

  /// Колбэк для отметки этого уведомления как прочитанного.
  final VoidCallback? onMarkAsRead;

  const NotificationCard({
    super.key,
    required this.item,
    this.onWatchVideo,
    this.onMarkAsRead,
  });

  @override
  Widget build(BuildContext context) {
    // Определение фона и границы в зависимости от секции и статуса
    final Color backgroundColor;
    final Border? border;

    if (item.isHighlighted) {
      backgroundColor = AppColors.greenTint;
      border = null;
    } else if (item.isEarlierStyle) {
      backgroundColor = AppColors.white;
      border = Border.all(color: AppColors.line, width: 1.0);
    } else {
      backgroundColor = AppColors.card;
      border = null;
    }

    return Container(
      margin: const EdgeInsets.symmetric(
        horizontal: AppSizes.p16,
        vertical: AppSizes.p8,
      ),
      padding: const EdgeInsets.all(AppSizes.p16),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(AppSizes.cardRadius),
        border: border,
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Квадратное превью-фото с мягким скруглением
          AppNetworkOrAssetImage(
            imagePath: item.imagePath,
            width: 58.0,
            height: 58.0,
            fit: BoxFit.cover,
            borderRadius: BorderRadius.circular(AppSizes.smallRadius + 2),
            fallbackIcon: Icons.photo_outlined,
          ),
          const SizedBox(width: AppSizes.p12),

          // Текстовая колонка
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Заголовок уведомления
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Text(
                        item.title,
                        style: AppTextStyles.h3.copyWith(
                          fontSize: 14.5,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppSizes.p4),

                // Подпись: проект/автор и время
                Text(
                  item.subtitle,
                  style: AppTextStyles.bodySoft.copyWith(
                    fontSize: 12.5,
                    color: AppColors.inkSoft,
                  ),
                ),

                // Зеленая кнопка «Watch video» для карточки видеоотчета
                if (item.hasVideoAction) ...[
                  const SizedBox(height: AppSizes.p12),
                  GestureDetector(
                    onTap: onWatchVideo,
                    behavior: HitTestBehavior.opaque,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSizes.p16,
                        vertical: AppSizes.p8,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.green,
                        borderRadius:
                            BorderRadius.circular(AppSizes.pillRadius),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(
                            Icons.play_arrow_rounded,
                            color: AppColors.white,
                            size: AppSizes.iconMedium,
                          ),
                          const SizedBox(width: AppSizes.p4),
                          Text(
                            item.videoActionText,
                            style: AppTextStyles.button.copyWith(
                              fontSize: 12.5,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
          if (item.isUnread && onMarkAsRead != null) ...[
            const SizedBox(width: AppSizes.p4),
            IconButton(
              key: ValueKey('mark-read-${item.id}'),
              tooltip: 'Отметить прочитанным: ${item.title}',
              onPressed: onMarkAsRead,
              visualDensity: VisualDensity.compact,
              constraints: const BoxConstraints.tightFor(
                width: 40.0,
                height: 40.0,
              ),
              padding: EdgeInsets.zero,
              icon: const Icon(
                Icons.check_circle_outline_rounded,
                color: AppColors.green,
                size: AppSizes.iconLarge,
              ),
            ),
          ],
        ],
      ),
    );
  }
}
