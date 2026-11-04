import 'package:flutter/material.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_sizes.dart';
import '../../../core/constants/app_text_styles.dart';
import '../../../models/feed_video_item.dart';

/// Модальное окно прозрачного чека расходов (Receipt Breakdown).
///
/// Показывает детальную смету каждого закупленного продукта в наборе,
/// подтверждая 100% прозрачность и честность платформы Ulush.
class ReceiptBottomSheet extends StatelessWidget {
  final FeedVideoItem video;

  const ReceiptBottomSheet({
    super.key,
    required this.video,
  });

  /// Статический метод для удобного вызова модального окна.
  static Future<void> show(BuildContext context, FeedVideoItem video) {
    return showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (_) => ReceiptBottomSheet(video: video),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: AppColors.background,
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(AppSizes.cardRadius * 1.5),
        ),
      ),
      padding: const EdgeInsets.fromLTRB(
        AppSizes.p20,
        AppSizes.p12,
        AppSizes.p20,
        AppSizes.p24,
      ),
      child: SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Верхняя полоска-хэндл
            Center(
              child: Container(
                width: 40.0,
                height: 4.0,
                decoration: BoxDecoration(
                  color: AppColors.line,
                  borderRadius: BorderRadius.circular(AppSizes.pillRadius),
                ),
              ),
            ),
            const SizedBox(height: AppSizes.p16),

            // Заголовок с бейджем чека
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSizes.p10,
                    vertical: AppSizes.p4,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.card,
                    borderRadius: BorderRadius.circular(AppSizes.smallRadius),
                  ),
                  child: Text(
                    'ЧЕК',
                    style: AppTextStyles.caption.copyWith(
                      letterSpacing: 1.2,
                      color: AppColors.ink,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
                const SizedBox(width: AppSizes.p10),
                Expanded(
                  child: Text(
                    video.reportTitle ?? video.tag,
                    style: AppTextStyles.h2,
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSizes.p6),
            Text(
              'Расходы проверены координатором Ulush',
              style: AppTextStyles.bodySoft.copyWith(fontSize: 13.0),
            ),
            const SizedBox(height: AppSizes.p16),

            // Декоративная карточка чека
            Container(
              padding: const EdgeInsets.all(AppSizes.p16),
              decoration: BoxDecoration(
                color: AppColors.card,
                borderRadius: BorderRadius.circular(AppSizes.cardRadius),
                border: Border.all(color: AppColors.line),
              ),
              child: Column(
                children: [
                  ...video.receiptBreakdown.map((item) {
                    return Padding(
                      padding:
                          const EdgeInsets.symmetric(vertical: AppSizes.p6),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                            child: Text(
                              item.title,
                              style: AppTextStyles.body.copyWith(
                                fontSize: 13.5,
                              ),
                            ),
                          ),
                          Text(
                            item.cost,
                            style: AppTextStyles.body.copyWith(
                              fontWeight: FontWeight.w700,
                              fontSize: 13.5,
                            ),
                          ),
                        ],
                      ),
                    );
                  }),
                  const SizedBox(height: AppSizes.p8),
                  const Divider(color: AppColors.line, height: 1.0),
                  const SizedBox(height: AppSizes.p12),

                  // Итоговая сумма
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Итого по чеку',
                        style: AppTextStyles.h3.copyWith(fontSize: 15.0),
                      ),
                      Text(
                        '${video.receiptAmount} сом',
                        style: AppTextStyles.price.copyWith(
                          fontSize: 18.0,
                          color: AppColors.green,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),

            const SizedBox(height: AppSizes.p20),

            // Кнопка закрытия
            SizedBox(
              width: double.infinity,
              height: 48.0,
              child: ElevatedButton(
                onPressed: () => Navigator.pop(context),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.green,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(AppSizes.pillRadius),
                  ),
                  elevation: 0,
                ),
                child: Text(
                  'Закрыть',
                  style: AppTextStyles.button,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
