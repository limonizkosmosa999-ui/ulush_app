import 'package:flutter/material.dart';
import 'package:qr_flutter/qr_flutter.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_sizes.dart';
import '../../core/constants/app_text_styles.dart';
import '../../models/fundraiser.dart';
import '../../shared/widgets/adaptive_container.dart';
import '../../shared/widgets/app_back_button.dart';
import 'payment_failure_screen.dart';
import 'payment_success_screen.dart';

class PaymentScreen extends StatelessWidget {
  final Fundraiser fundraiser;
  final int amount;

  const PaymentScreen({
    super.key,
    required this.fundraiser,
    required this.amount,
  });

  @override
  Widget build(BuildContext context) {
    final paymentUri = Uri(
      scheme: 'ulush',
      host: 'pay',
      queryParameters: {
        'campaign': fundraiser.id,
        'amount': '$amount',
        'currency': 'KGS',
      },
    );

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: AdaptiveContainer(
          maxWidth: 580.0,
          child: Column(
            children: [
              Expanded(
                child: ListView(
                padding: const EdgeInsets.fromLTRB(
                  AppSizes.p20,
                  AppSizes.p8,
                  AppSizes.p20,
                  AppSizes.p16,
                ),
                children: [
                  Row(
                    children: [
                      const AppBackButton(),
                      const SizedBox(width: AppSizes.p16),
                      Text(
                        'Оплата',
                        style: AppTextStyles.h1.copyWith(
                          fontSize: 26,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSizes.p16),
                  Text(
                    fundraiser.title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: AppTextStyles.body.copyWith(color: AppColors.inkSoft),
                  ),
                  const SizedBox(height: AppSizes.p4),
                  Text(
                    '${_formatAmount(amount)} сом',
                    style: AppTextStyles.h1.copyWith(
                      fontSize: 42,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: AppSizes.p20),
                  Container(
                    padding: const EdgeInsets.all(AppSizes.p20),
                    decoration: BoxDecoration(
                      color: AppColors.white,
                      borderRadius: BorderRadius.circular(AppSizes.cardRadius),
                      border: Border.all(color: AppColors.line),
                    ),
                    child: Column(
                      children: [
                        Text(
                          'Отсканируйте QR-код',
                          style: AppTextStyles.h2,
                        ),
                        const SizedBox(height: AppSizes.p8),
                        Text(
                          'Демо QR-код для проверки сценария оплаты. '
                          'Подключение банка добавит рабочий платёжный QR.',
                          textAlign: TextAlign.center,
                          style: AppTextStyles.bodySmallSoft,
                        ),
                        const SizedBox(height: AppSizes.p16),
                        Semantics(
                          key: const ValueKey('payment-qr-code'),
                          label: 'QR-код оплаты',
                          child: QrImageView(
                            data: paymentUri.toString(),
                            version: QrVersions.auto,
                            size: 220,
                            padding: const EdgeInsets.all(AppSizes.p8),
                            backgroundColor: AppColors.white,
                            eyeStyle: const QrEyeStyle(
                              eyeShape: QrEyeShape.square,
                              color: AppColors.ink,
                            ),
                            dataModuleStyle: const QrDataModuleStyle(
                              dataModuleShape: QrDataModuleShape.square,
                              color: AppColors.ink,
                            ),
                          ),
                        ),
                        const SizedBox(height: AppSizes.p12),
                        Text(
                          'Сбор: ${fundraiser.title}',
                          textAlign: TextAlign.center,
                          style: AppTextStyles.bodySmall,
                        ),
                        Text(
                          'Фонд «${fundraiser.foundationName}»',
                          textAlign: TextAlign.center,
                          style: AppTextStyles.bodySmallSoft,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: AppSizes.p16),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(AppSizes.p16),
                    decoration: BoxDecoration(
                      color: AppColors.greenTint,
                      borderRadius: BorderRadius.circular(AppSizes.cardRadius),
                    ),
                    child: Text(
                      'Это демонстрация: настоящий платёж не выполняется, '
                      'деньги фонду не переводятся.',
                      style: AppTextStyles.body.copyWith(fontSize: 13),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    ),
    bottomNavigationBar: AdaptiveContainer.bottomBar(
      maxWidth: 580.0,
      child: SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(
          AppSizes.p20,
          AppSizes.p8,
          AppSizes.p20,
          AppSizes.p12,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox(
              height: 54,
              width: double.infinity,
              child: FilledButton(
                onPressed: () => Navigator.of(context).pushReplacement(
                  MaterialPageRoute<void>(
                    builder: (_) => PaymentSuccessScreen(
                      fundraiser: fundraiser,
                      amount: amount,
                    ),
                  ),
                ),
                style: FilledButton.styleFrom(
                  backgroundColor: AppColors.green,
                  foregroundColor: AppColors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius:
                        BorderRadius.circular(AppSizes.cardRadius),
                  ),
                ),
                child: Text(
                  'Посмотреть демо подтверждения',
                  style: AppTextStyles.button.copyWith(fontSize: 16),
                ),
              ),
            ),
            const SizedBox(height: AppSizes.p4),
            TextButton(
              onPressed: () => Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => PaymentFailureScreen(
                    fundraiser: fundraiser,
                    amount: amount,
                  ),
                ),
              ),
              child: Text(
                'Оплата не прошла?',
                style: AppTextStyles.body.copyWith(color: AppColors.inkSoft),
              ),
            ),
          ],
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
