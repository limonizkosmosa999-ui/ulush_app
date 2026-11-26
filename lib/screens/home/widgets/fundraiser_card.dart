import 'package:flutter/material.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_sizes.dart';
import '../../../core/constants/app_text_styles.dart';
import '../../../models/fundraiser.dart';
import '../../../shared/widgets/app_network_or_asset_image.dart';
import '../../fundraisers/fundraiser_detail_screen.dart';

class FundraiserCard extends StatelessWidget {
  final Fundraiser fundraiser;
  final bool showHomeActions;
  final bool isFavorite;
  final VoidCallback? onToggleFavorite;
  final EdgeInsetsGeometry? margin;

  const FundraiserCard({
    super.key,
    required this.fundraiser,
    this.showHomeActions = false,
    this.isFavorite = false,
    this.onToggleFavorite,
    this.margin,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: margin ??
          const EdgeInsets.symmetric(horizontal: AppSizes.p20)
              .copyWith(bottom: AppSizes.p10),
      child: Material(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(AppSizes.cardRadius),
        child: InkWell(
          borderRadius: BorderRadius.circular(AppSizes.cardRadius),
          onTap: () => Navigator.of(context).push(
            MaterialPageRoute<void>(
              builder: (_) => FundraiserDetailScreen(fundraiser: fundraiser),
            ),
          ),
          child: SizedBox(
            height: showHomeActions ? 155.0 : 116.0,
            child: Padding(
              padding: const EdgeInsets.all(AppSizes.p10),
              child: Row(
                children: [
                  SizedBox(
                    width: 86,
                    height: double.infinity,
                    child: Stack(
                      fit: StackFit.expand,
                      children: [
                        ClipRRect(
                          borderRadius: BorderRadius.circular(AppSizes.smallRadius),
                          child: AppNetworkOrAssetImage(
                            imagePath: fundraiser.imagePath,
                            fit: BoxFit.cover,
                            fallbackIcon: Icons.volunteer_activism_outlined,
                          ),
                        ),
                        if (fundraiser.isDemo)
                          const Positioned(
                            left: 4,
                            bottom: 4,
                            child: ColoredBox(
                              color: AppColors.ink,
                              child: Padding(
                                padding: EdgeInsets.symmetric(horizontal: 4, vertical: 2),
                                child: Text('ДЕМО', style: TextStyle(color: AppColors.white, fontSize: 10)),
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                  const SizedBox(width: AppSizes.p12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        if (showHomeActions)
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Expanded(
                                child: Text(
                                  fundraiser.title,
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                  style: AppTextStyles.h3.copyWith(
                                    fontSize: 14.0,
                                    height: 1.15,
                                  ),
                                ),
                              ),
                              SizedBox(
                                width: 32,
                                height: 30,
                                child: IconButton(
                                  tooltip: isFavorite
                                      ? 'Убрать из избранного'
                                      : 'В избранное',
                                  onPressed: onToggleFavorite,
                                  padding: EdgeInsets.zero,
                                  visualDensity: VisualDensity.compact,
                                  icon: Icon(
                                    isFavorite
                                        ? Icons.favorite_rounded
                                        : Icons.favorite_border_rounded,
                                    size: 20,
                                    color: isFavorite
                                        ? const Color(0xFFE45757)
                                        : AppColors.inkSoft,
                                  ),
                                ),
                              ),
                            ],
                          )
                        else
                          Text(
                            fundraiser.title,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: AppTextStyles.h3.copyWith(
                              fontSize: 14.0,
                              height: 1.15,
                            ),
                          ),
                        const SizedBox(height: AppSizes.p4),
                        _FoundationLine(fundraiser: fundraiser),
                        const Spacer(),
                        if (showHomeActions) ...[
                          Row(
                            children: [
                              const Icon(
                                Icons.people_alt_outlined,
                                size: 15,
                                color: AppColors.inkSoft,
                              ),
                              const SizedBox(width: AppSizes.p4),
                              Text(
                                '${fundraiser.donorCount}',
                                style: AppTextStyles.bodySmallSoft.copyWith(
                                  fontSize: 11,
                                ),
                              ),
                              const Spacer(),
                              SizedBox(
                                height: 28,
                                child: FilledButton(
                                  onPressed: () => Navigator.of(context).push(
                                    MaterialPageRoute<void>(
                                      builder: (_) => FundraiserDetailScreen(
                                        fundraiser: fundraiser,
                                      ),
                                    ),
                                  ),
                                  style: FilledButton.styleFrom(
                                    backgroundColor: AppColors.green,
                                    foregroundColor: AppColors.white,
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: AppSizes.p10,
                                    ),
                                    minimumSize: Size.zero,
                                    tapTargetSize:
                                        MaterialTapTargetSize.shrinkWrap,
                                  ),
                                  child: Text(
                                    'Помочь',
                                    style: AppTextStyles.bodySmall.copyWith(
                                      color: AppColors.white,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: AppSizes.p6),
                        ],
                        ClipRRect(
                          borderRadius:
                              BorderRadius.circular(AppSizes.pillRadius),
                          child: SizedBox(
                            height: 7.0,
                            child: LinearProgressIndicator(
                              value: fundraiser.progressRatio,
                              backgroundColor: AppColors.line,
                              color: AppColors.green,
                            ),
                          ),
                        ),
                        const SizedBox(height: AppSizes.p6),
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                '${_formatAmount(fundraiser.collectedAmount)} '
                                'из ${_formatAmount(fundraiser.targetAmount)} сом',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: AppTextStyles.bodySmall.copyWith(
                                  fontSize: 11.0,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                            const SizedBox(width: AppSizes.p4),
                            Text(
                              fundraiser.deadline,
                              style: AppTextStyles.bodySmallSoft.copyWith(
                                fontSize: 11.0,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _FoundationLine extends StatelessWidget {
  final Fundraiser fundraiser;

  const _FoundationLine({required this.fundraiser});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        const Icon(
          Icons.check_rounded,
          color: AppColors.green,
          size: 14.0,
        ),
        const SizedBox(width: 2.0),
        Expanded(
          child: Text(
            'Фонд «${fundraiser.foundationName}»',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppTextStyles.bodySmall.copyWith(
              color: AppColors.green,
              fontSize: 11.0,
            ),
          ),
        ),
      ],
    );
  }
}

String _formatAmount(int amount) {
  final digits = amount.toString();
  final formatted = StringBuffer();
  for (var index = 0; index < digits.length; index++) {
    if (index > 0 && (digits.length - index) % 3 == 0) {
      formatted.write(' ');
    }
    formatted.write(digits[index]);
  }
  return formatted.toString();
}
