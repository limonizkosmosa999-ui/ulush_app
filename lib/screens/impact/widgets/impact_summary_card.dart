import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_sizes.dart';
import '../../../core/constants/app_text_styles.dart';
import '../../../logic/impact/impact_cubit.dart';
import '../../../logic/impact/impact_state.dart';

/// Главная сводная карточка личного вклада (Summary Card) со скриншота 2.
///
/// Отображает:
/// - Крупный счетчик «23» (помогли людям с марта).
/// - Стек перекрывающихся аватаров подопечных.
/// - 3 плашки метрик: пожертвовано в сомах, доставлено наборов, просмотрено видео.
class ImpactSummaryCard extends StatelessWidget {
  const ImpactSummaryCard({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ImpactCubit, ImpactState>(
      builder: (context, state) {
        final stats = state.stats;

        return Container(
          margin: const EdgeInsets.symmetric(
            horizontal: AppSizes.p16,
            vertical: AppSizes.p12,
          ),
          padding: const EdgeInsets.all(AppSizes.p20),
          decoration: BoxDecoration(
            color: AppColors.card,
            borderRadius: BorderRadius.circular(AppSizes.cardRadius + 4.0),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Верхний ряд: Большой счетчик + перекрывающиеся аватары
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '${stats.peopleHelped}',
                          style: AppTextStyles.h1.copyWith(
                            fontSize: 52.0,
                            fontWeight: FontWeight.w800,
                            height: 1.05,
                            letterSpacing: -1.0,
                            color: AppColors.ink,
                          ),
                        ),
                        const SizedBox(height: AppSizes.p4),
                        Text(
                          'people helped since ${stats.sinceMonth}',
                          style: AppTextStyles.bodySoft.copyWith(
                            fontSize: 13.5,
                            color: AppColors.inkSoft,
                          ),
                        ),
                      ],
                    ),
                  ),

                  // Стек пересекающихся аватаров
                  Padding(
                    padding: const EdgeInsets.only(top: AppSizes.p8),
                    child: _OverlappingAvatars(
                      avatars: stats.beneficiaryAvatars,
                    ),
                  ),
                ],
              ),

              const SizedBox(height: AppSizes.p20),

              // Нижний ряд: 3 белые плашки со статистикой
              Row(
                children: [
                  // 1. Сумма пожертвований
                  Expanded(
                    child: _MetricTile(
                      primaryText: _formatAmount(stats.donatedAmount),
                      secondaryText: 'сом',
                      captionText: 'donated',
                    ),
                  ),
                  const SizedBox(width: AppSizes.p8),

                  // 2. Доставлено наборов
                  Expanded(
                    child: _MetricTile(
                      primaryText: '${stats.kitsDelivered} kits',
                      secondaryText: '',
                      captionText: 'delivered',
                    ),
                  ),
                  const SizedBox(width: AppSizes.p8),

                  // 3. Просмотрено видео-отчетов
                  Expanded(
                    child: _MetricTile(
                      primaryText: '${stats.videosWatched} videos',
                      secondaryText: '',
                      captionText: 'watched',
                    ),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }

  /// Форматирование чисел с разделителем тысяч (12,450).
  static String _formatAmount(int amount) {
    final str = amount.toString();
    final buffer = StringBuffer();
    for (int i = 0; i < str.length; i++) {
      if (i > 0 && (str.length - i) % 3 == 0) {
        buffer.write(',');
      }
      buffer.write(str[i]);
    }
    return buffer.toString();
  }
}

/// Виджет горизонтального стека пересекающихся круглых аватаров.
class _OverlappingAvatars extends StatelessWidget {
  final List<String> avatars;

  const _OverlappingAvatars({required this.avatars});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 38.0,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: List.generate(avatars.length, (index) {
          return Align(
            widthFactor: 0.65,
            child: Container(
              width: 36.0,
              height: 36.0,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color: AppColors.card,
                  width: 2.0,
                ),
              ),
              child: ClipOval(
                child: Image.asset(
                  avatars[index],
                  fit: BoxFit.cover,
                  errorBuilder: (context, error, stackTrace) => Container(
                    color: AppColors.background,
                    child: const Icon(
                      Icons.person,
                      size: 20.0,
                      color: AppColors.inkSoft,
                    ),
                  ),
                ),
              ),
            ),
          );
        }),
      ),
    );
  }
}

/// Индивидуальная белая плашка для одной метрики.
class _MetricTile extends StatelessWidget {
  final String primaryText;
  final String secondaryText;
  final String captionText;

  const _MetricTile({
    required this.primaryText,
    required this.secondaryText,
    required this.captionText,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSizes.p10,
        vertical: AppSizes.p12,
      ),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(AppSizes.smallRadius + 4.0),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.02),
            blurRadius: 4.0,
            offset: const Offset(0, 1),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              primaryText,
              maxLines: 1,
              style: AppTextStyles.h3.copyWith(
                fontSize: 16.0,
                fontWeight: FontWeight.w800,
                color: AppColors.ink,
              ),
            ),
          ),
          const SizedBox(height: AppSizes.p2),
          if (secondaryText.isNotEmpty) ...[
            Text(
              secondaryText,
              style: AppTextStyles.bodySmallSoft.copyWith(
                fontSize: 11.0,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
          Text(
            captionText,
            style: AppTextStyles.bodySmallSoft.copyWith(
              fontSize: 11.0,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
}
