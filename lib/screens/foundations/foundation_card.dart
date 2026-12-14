import 'package:flutter/material.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_sizes.dart';
import '../../core/constants/app_text_styles.dart';
import '../../models/foundation_item.dart';
import '../../shared/widgets/verified_label.dart';

class FoundationCard extends StatelessWidget {
  final FoundationItem foundation;
  final VoidCallback onTap;

  const FoundationCard({
    super.key,
    required this.foundation,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final activeCount = foundation.activeCampaignCount;

    return Padding(
      padding: const EdgeInsets.only(bottom: AppSizes.p12),
      child: Material(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(AppSizes.cardRadius),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(AppSizes.cardRadius),
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSizes.p12,
              vertical: AppSizes.p12,
            ),
            child: Row(
              children: [
                CircleAvatar(
                  radius: 27,
                  backgroundColor: Color(foundation.colorValue),
                  child: Text(
                    foundation.initial,
                    style: AppTextStyles.h2.copyWith(
                      color: AppColors.white,
                      fontSize: 22,
                    ),
                  ),
                ),
                const SizedBox(width: AppSizes.p12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Фонд «${foundation.name}»',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTextStyles.h3.copyWith(
                          fontSize: 15,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: AppSizes.p2),
                      VerifiedLabel(
                        'Проверенный · ${foundation.reportCount} '
                        '${_reportWord(foundation.reportCount)}',
                        style: AppTextStyles.bodySmall.copyWith(
                          color: AppColors.green,
                          fontSize: 12,
                        ),
                      ),
                      const SizedBox(height: AppSizes.p2),
                      Text(
                        activeCount == 0
                            ? 'Нет активных сборов'
                            : '$activeCount активн${activeCount == 1 ? 'ый сбор' : 'ых сбора'}',
                        style: AppTextStyles.bodySmallSoft.copyWith(
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: AppSizes.p8),
                const Icon(
                  Icons.chevron_right_rounded,
                  color: AppColors.inkSoft,
                  size: 28,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  String _reportWord(int count) {
    if (count % 10 == 1 && count % 100 != 11) return 'отчёт';
    if (count % 10 >= 2 &&
        count % 10 <= 4 &&
        (count % 100 < 12 || count % 100 > 14)) {
      return 'отчёта';
    }
    return 'отчётов';
  }
}
