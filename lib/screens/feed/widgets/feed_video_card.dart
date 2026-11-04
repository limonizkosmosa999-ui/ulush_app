import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_sizes.dart';
import '../../../core/constants/app_text_styles.dart';
import '../../../logic/feed/feed_cubit.dart';
import '../../../logic/feed/feed_state.dart';
import '../../../models/feed_video_item.dart';
import 'receipt_bottom_sheet.dart';

/// Карточка видео-отчета со скриншота Global Feed.
///
/// Включает:
/// 1. Фото-обложку видео с градиентным затемнением.
/// 2. Верхние бейджи (статус "Delivered · Family Food Kit" и тайминг "0:42").
/// 3. Круглую белую кнопку воспроизведения по центру.
/// 4. Автора и описание внизу.
/// 5. Интерактивный мини-виджет квитанции «RECEIPT 1,800» с вызовом сметы.
class FeedVideoCard extends StatelessWidget {
  final FeedVideoItem video;

  const FeedVideoCard({
    super.key,
    required this.video,
  });

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<GlobalFeedCubit, FeedState>(
      builder: (context, state) {
        final isPlaying = state.playingVideoId == video.id;

        return Container(
          height: 380.0,
          margin: const EdgeInsets.only(bottom: AppSizes.p16),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(AppSizes.cardRadius + 4.0),
            color: AppColors.card,
            boxShadow: [
              BoxShadow(
                color: AppColors.ink.withValues(alpha: 0.06),
                blurRadius: 16.0,
                offset: const Offset(0, 6),
              ),
            ],
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(AppSizes.cardRadius + 4.0),
            child: Stack(
              fit: StackFit.expand,
              children: [
                // 1. Фоновое изображение видео
                Image.asset(
                  video.videoThumbnail,
                  fit: BoxFit.cover,
                  errorBuilder: (context, error, stackTrace) => Container(
                    color: AppColors.card,
                    child: const Icon(
                      Icons.ondemand_video_rounded,
                      size: 64.0,
                      color: AppColors.inkSoft,
                    ),
                  ),
                ),

                // 2. Верхний и нижний градиентный оверлей для идеальной читаемости текста
                DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      stops: const [0.0, 0.25, 0.55, 1.0],
                      colors: [
                        Colors.black.withValues(alpha: 0.45),
                        Colors.transparent,
                        Colors.black.withValues(alpha: 0.2),
                        Colors.black.withValues(alpha: 0.85),
                      ],
                    ),
                  ),
                ),

                // 3. Верхние бейджи (статус и хронометраж)
                Positioned(
                  top: AppSizes.p14,
                  left: AppSizes.p14,
                  right: AppSizes.p14,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      // Белый бейдж статуса доставки
                      Flexible(
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: AppSizes.p12,
                            vertical: AppSizes.p6,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.white,
                            borderRadius:
                                BorderRadius.circular(AppSizes.pillRadius),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withValues(alpha: 0.08),
                                blurRadius: 4.0,
                                offset: const Offset(0, 2),
                              ),
                            ],
                          ),
                          child: Text(
                            video.tag,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AppTextStyles.bodySmall.copyWith(
                              fontSize: 12.0,
                              fontWeight: FontWeight.w700,
                              color: AppColors.ink,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: AppSizes.p8),

                      // Темная плашка длительности видео
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppSizes.p10,
                          vertical: AppSizes.p6,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.black.withValues(alpha: 0.55),
                          borderRadius:
                              BorderRadius.circular(AppSizes.pillRadius),
                        ),
                        child: Text(
                          video.duration,
                          style: AppTextStyles.bodySmall.copyWith(
                            fontSize: 12.0,
                            fontWeight: FontWeight.w600,
                            color: AppColors.white,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                // 4. Центральная кнопка воспроизведения (Play/Pause)
                Center(
                  child: GestureDetector(
                    onTap: () {
                      context.read<GlobalFeedCubit>().togglePlayVideo(video.id);
                      ScaffoldMessenger.of(context).hideCurrentSnackBar();
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(
                            isPlaying
                                ? 'Video paused'
                                : 'Playing video report: ${video.tag}',
                            style: AppTextStyles.bodySmall.copyWith(
                              color: AppColors.white,
                            ),
                          ),
                          backgroundColor: AppColors.ink,
                          behavior: SnackBarBehavior.floating,
                          duration: const Duration(seconds: 1),
                        ),
                      );
                    },
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      width: 58.0,
                      height: 58.0,
                      decoration: BoxDecoration(
                        color: AppColors.white,
                        shape: BoxShape.circle,
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.25),
                            blurRadius: 16.0,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      child: Icon(
                        isPlaying
                            ? Icons.pause_rounded
                            : Icons.play_arrow_rounded,
                        size: 34.0,
                        color: AppColors.ink,
                      ),
                    ),
                  ),
                ),

                // 5. Нижняя панель: автор, описание и квитанция чека
                Positioned(
                  bottom: AppSizes.p14,
                  left: AppSizes.p14,
                  right: AppSizes.p14,
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      // Автор и текстовое описание
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            // Автор видео
                            Row(
                              children: [
                                Container(
                                  width: 22.0,
                                  height: 22.0,
                                  decoration: const BoxDecoration(
                                    color: AppColors.white,
                                    shape: BoxShape.circle,
                                  ),
                                  child: const Icon(
                                    Icons.person_rounded,
                                    size: 14.0,
                                    color: AppColors.ink,
                                  ),
                                ),
                                const SizedBox(width: AppSizes.p6),
                                Text(
                                  video.authorName,
                                  style: AppTextStyles.bodySmall.copyWith(
                                    color: AppColors.white,
                                    fontWeight: FontWeight.w600,
                                    fontSize: 12.5,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: AppSizes.p6),

                            // Описание видео-отчета
                            Text(
                              video.description,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: AppTextStyles.h3.copyWith(
                                color: AppColors.white,
                                fontSize: 15.0,
                                fontWeight: FontWeight.w700,
                                height: 1.25,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: AppSizes.p12),

                      // Виджет чека (RECEIPT)
                      _ReceiptBadge(
                        amount: video.receiptAmount,
                        onTap: () => ReceiptBottomSheet.show(context, video),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

/// Виджет бейджа квитанции в правом нижнем углу видеокарточки.
class _ReceiptBadge extends StatelessWidget {
  final String amount;
  final VoidCallback onTap;

  const _ReceiptBadge({
    required this.amount,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Container(
        width: 68.0,
        padding: const EdgeInsets.symmetric(
          horizontal: AppSizes.p6,
          vertical: AppSizes.p8,
        ),
        decoration: BoxDecoration(
          color: AppColors.white,
          borderRadius: BorderRadius.circular(AppSizes.smallRadius + 2.0),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.12),
              blurRadius: 8.0,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'RECEIPT',
              style: AppTextStyles.caption.copyWith(
                fontSize: 9.0,
                fontWeight: FontWeight.w800,
                color: AppColors.inkSoft.withValues(alpha: 0.8),
                letterSpacing: 0.6,
              ),
            ),
            const SizedBox(height: AppSizes.p4),

            // 3 декоративные полоски чека
            Container(
              height: 2.0,
              width: 44.0,
              decoration: BoxDecoration(
                color: AppColors.receiptLine,
                borderRadius: BorderRadius.circular(1.0),
              ),
            ),
            const SizedBox(height: AppSizes.p2),
            Container(
              height: 2.0,
              width: 30.0,
              decoration: BoxDecoration(
                color: AppColors.receiptLine,
                borderRadius: BorderRadius.circular(1.0),
              ),
            ),
            const SizedBox(height: AppSizes.p2),
            Container(
              height: 2.0,
              width: 38.0,
              decoration: BoxDecoration(
                color: AppColors.receiptLine,
                borderRadius: BorderRadius.circular(1.0),
              ),
            ),
            const SizedBox(height: AppSizes.p6),

            // Стоимость
            Text(
              amount,
              style: AppTextStyles.price.copyWith(
                fontSize: 13.0,
                fontWeight: FontWeight.w800,
                color: AppColors.ink,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
