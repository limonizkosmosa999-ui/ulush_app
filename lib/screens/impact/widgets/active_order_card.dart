import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_sizes.dart';
import '../../../core/constants/app_text_styles.dart';
import '../../../data/mock_data.dart';
import '../../../logic/impact/impact_cubit.dart';
import '../../../models/active_order_item.dart';
import '../../profile/video_report_detail_screen.dart';

/// Карточка активного заказа со скриншота My Impact.
///
/// Включает:
/// 1. Фото набора, название и получателя со стоимостью.
/// 2. 4-сегментную полосу прогресса выполнения заказа (синяя или зеленая).
/// 3. Нижнюю панель действий (WhatsApp чат или кнопка "Watch Video").
class ActiveOrderCard extends StatelessWidget {
  final ActiveOrderItem order;

  const ActiveOrderCard({
    super.key,
    required this.order,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: AppSizes.p12),
      padding: const EdgeInsets.all(AppSizes.p16),
      decoration: BoxDecoration(
        color: AppColors.kit,
        borderRadius: BorderRadius.circular(AppSizes.cardRadius),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Верхний ряд: Миниатюра набора + Название + Стоимость
          Row(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(AppSizes.smallRadius + 2.0),
                child: SizedBox(
                  width: 52.0,
                  height: 52.0,
                  child: Image.asset(
                    order.imagePath,
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stackTrace) => Container(
                      color: AppColors.card,
                      child: const Icon(
                        Icons.card_giftcard_rounded,
                        color: AppColors.inkSoft,
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: AppSizes.p12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      order.title,
                      style: AppTextStyles.h3.copyWith(
                        fontSize: 16.0,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: AppSizes.p2),
                    Text(
                      order.subtitle,
                      style: AppTextStyles.bodySoft.copyWith(
                        fontSize: 13.0,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),

          const SizedBox(height: AppSizes.p14),

          // 4-сегментная полоса прогресса (Segmented Progress Bar)
          _SegmentedProgressBar(
            totalSteps: order.totalSteps,
            completedSteps: order.completedSteps,
            isDelivered: order.isDelivered,
          ),

          const SizedBox(height: AppSizes.p14),

          // Нижняя панель действий со скриншота
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              // Левый статус-бейдж
              order.isDelivered
                  ? Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSizes.p10,
                        vertical: AppSizes.p6,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.white,
                        borderRadius:
                            BorderRadius.circular(AppSizes.pillRadius),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Container(
                            width: 7.0,
                            height: 7.0,
                            decoration: const BoxDecoration(
                              color: AppColors.greenBright,
                              shape: BoxShape.circle,
                            ),
                          ),
                          const SizedBox(width: AppSizes.p6),
                          Text(
                            'Delivered',
                            style: AppTextStyles.bodySmall.copyWith(
                              fontSize: 12.0,
                              fontWeight: FontWeight.w700,
                              color: AppColors.ink,
                            ),
                          ),
                        ],
                      ),
                    )
                  : Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSizes.p10,
                        vertical: AppSizes.p6,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.white,
                        borderRadius:
                            BorderRadius.circular(AppSizes.pillRadius),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(
                            Icons.chat_bubble_outline_rounded,
                            size: 14.0,
                            color: AppColors.blue,
                          ),
                          const SizedBox(width: AppSizes.p6),
                          Text(
                            'In WhatsApp',
                            style: AppTextStyles.bodySmall.copyWith(
                              fontSize: 12.0,
                              fontWeight: FontWeight.w600,
                              color: AppColors.ink,
                            ),
                          ),
                        ],
                      ),
                    ),

              // Правое действие
              order.isDelivered
                  ? GestureDetector(
                      onTap: () {
                        // Реактивно увеличиваем счетчик просмотренных видео
                        context
                            .read<ImpactCubit>()
                            .recordVideoWatched(order.id);

                        final video = MockData.feedVideos.firstWhere(
                          (item) => item.id == order.linkedVideoId,
                        );
                        Navigator.of(context).push(
                          MaterialPageRoute<void>(
                            builder: (_) =>
                                VideoReportDetailScreen(video: video),
                          ),
                        );
                      },
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppSizes.p12,
                          vertical: AppSizes.p6,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.greenBright,
                          borderRadius:
                              BorderRadius.circular(AppSizes.pillRadius),
                          boxShadow: [
                            BoxShadow(
                              color: AppColors.greenBright.withValues(alpha: 0.3),
                              blurRadius: 6.0,
                              offset: const Offset(0, 2),
                            ),
                          ],
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(
                              Icons.play_arrow_rounded,
                              size: 16.0,
                              color: AppColors.white,
                            ),
                            const SizedBox(width: AppSizes.p4),
                            Text(
                              'Watch Video',
                              style: AppTextStyles.button.copyWith(
                                fontSize: 12.0,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ],
                        ),
                      ),
                    )
                  : GestureDetector(
                      onTap: () => _openCoordinatorChat(context),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppSizes.p4,
                          vertical: AppSizes.p4,
                        ),
                        child: Text(
                          'Open chat',
                          style: AppTextStyles.bodySmall.copyWith(
                            color: AppColors.blue,
                            fontWeight: FontWeight.w700,
                            fontSize: 13.0,
                          ),
                        ),
                      ),
                    ),
            ],
          ),
        ],
      ),
    );
  }

  static Future<void> _openCoordinatorChat(BuildContext context) async {
    final uri = Uri.parse('https://wa.me/996706406011');
    final launched = await launchUrl(
      uri,
      mode: LaunchMode.externalApplication,
    );
    if (!launched && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Не удалось открыть WhatsApp')),
      );
    }
  }
}

/// 4-сегментная полоска прогресса выполнения заказа.
class _SegmentedProgressBar extends StatelessWidget {
  final int totalSteps;
  final int completedSteps;
  final bool isDelivered;

  const _SegmentedProgressBar({
    required this.totalSteps,
    required this.completedSteps,
    required this.isDelivered,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: List.generate(totalSteps, (index) {
        final isFilled = isDelivered || index < completedSteps;

        // Если заказ доставлен — все сегменты сочного зеленого цвета
        // Если заказ еще активен — заполненные сегменты синие, остальные светло-голубые
        final segmentColor = isDelivered
            ? AppColors.greenBright
            : (isFilled ? AppColors.blue : AppColors.blueProgressTrack);

        return Expanded(
          child: Container(
            height: 5.0,
            margin: EdgeInsets.only(
              right: index < totalSteps - 1 ? AppSizes.p6 : 0,
            ),
            decoration: BoxDecoration(
              color: segmentColor,
              borderRadius: BorderRadius.circular(AppSizes.pillRadius),
            ),
          ),
        );
      }),
    );
  }
}
