import 'package:flutter/material.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_sizes.dart';
import '../../core/constants/app_text_styles.dart';
import '../../models/fundraiser.dart';

class PaymentFailureScreen extends StatelessWidget {
  final Fundraiser fundraiser;
  final int amount;

  const PaymentFailureScreen({
    super.key,
    required this.fundraiser,
    required this.amount,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(AppSizes.p24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 540),
              child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const CircleAvatar(
                  radius: 48,
                  backgroundColor: Color(0xFFFFE7E5),
                  child: Icon(
                    Icons.close_rounded,
                    size: 48,
                    color: Color(0xFFB42318),
                  ),
                ),
                const SizedBox(height: AppSizes.p20),
                Text(
                  'Оплата не прошла',
                  textAlign: TextAlign.center,
                  style: AppTextStyles.h1.copyWith(
                    fontSize: 27,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: AppSizes.p8),
                Text(
                  'Пожертвование на ${_formatAmount(amount)} сом для сбора '
                  '«${fundraiser.title}» не подтверждено. Деньги не списаны.',
                  textAlign: TextAlign.center,
                  style: AppTextStyles.bodySoft,
                ),
                const SizedBox(height: AppSizes.p24),
                SizedBox(
                  width: double.infinity,
                  height: 54,
                  child: FilledButton(
                    onPressed: () => Navigator.of(context).pop(),
                    style: FilledButton.styleFrom(
                      backgroundColor: AppColors.green,
                      foregroundColor: AppColors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius:
                            BorderRadius.circular(AppSizes.cardRadius),
                      ),
                    ),
                    child: Text(
                      'Попробовать снова',
                      style: AppTextStyles.button.copyWith(fontSize: 16),
                    ),
                  ),
                ),
                const SizedBox(height: AppSizes.p8),
                SizedBox(
                  width: double.infinity,
                  height: 48,
                  child: TextButton(
                    onPressed: () =>
                        Navigator.of(context).popUntil((route) => route.isFirst),
                    style: TextButton.styleFrom(
                      backgroundColor: AppColors.card,
                      foregroundColor: AppColors.ink,
                    ),
                    child: const Text('Вернуться к сборам'),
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
