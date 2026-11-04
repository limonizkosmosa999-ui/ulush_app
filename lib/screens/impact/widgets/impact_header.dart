import 'package:flutter/material.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_sizes.dart';
import '../../../core/constants/app_text_styles.dart';
import '../../../shared/widgets/app_back_button.dart';

/// Шапка экрана My Impact: заголовок и мотивирующий слоган.
class ImpactHeader extends StatelessWidget {
  const ImpactHeader({super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSizes.p16,
        AppSizes.p12,
        AppSizes.p16,
        AppSizes.p4,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Align(
            alignment: Alignment.centerLeft,
            child: AppBackButton(),
          ),
          Text(
            'My Impact',
            style: AppTextStyles.h1.copyWith(
              fontSize: 28.0,
              fontWeight: FontWeight.w800,
              letterSpacing: -0.5,
            ),
          ),
          const SizedBox(height: AppSizes.p2),
          Text(
            'Every kit you sent, in one place',
            style: AppTextStyles.bodySoft.copyWith(
              fontSize: 14.5,
              color: AppColors.inkSoft,
            ),
          ),
        ],
      ),
    );
  }
}
