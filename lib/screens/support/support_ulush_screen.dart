import 'package:flutter/material.dart';
import 'package:qr_flutter/qr_flutter.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_sizes.dart';
import '../../core/constants/app_text_styles.dart';
import '../../shared/widgets/adaptive_container.dart';
import '../../shared/widgets/app_back_button.dart';
import '../../shared/widgets/primary_button.dart';

// shortcut: тексты и QR — заглушки, заменить на реальные данные/реквизиты банка.
const _supportGoals = [
  (Icons.dns_outlined, 'Серверы и хранение видеоотчётов'),
  (Icons.verified_user_outlined, 'Проверка фондов и сборов'),
  (Icons.code_rounded, 'Развитие приложения'),
  (Icons.campaign_outlined, 'Рассказ о фондах и сборах людям'),
];

const _supportQrData = 'ulush://pay?campaign=ulush&currency=KGS';

/// Шаг 1: на что пойдут деньги.
class SupportUlushScreen extends StatelessWidget {
  const SupportUlushScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return _SupportScaffold(
      title: 'Поддержать Ulush',
      bottom: PrimaryButton(
        text: 'Поддержать',
        icon: Icons.qr_code_rounded,
        isFullWidth: true,
        onPressed: () => Navigator.of(context).push(
          MaterialPageRoute<void>(builder: (_) => const SupportQrScreen()),
        ),
      ),
      children: [
        Text(
          'Ulush не берёт комиссию с ваших пожертвований фондам. '
          'Чтобы платформа работала, мы принимаем добровольную поддержку.',
          style: AppTextStyles.body.copyWith(color: AppColors.inkSoft),
        ),
        const SizedBox(height: AppSizes.p20),
        Text('На что пойдут деньги', style: AppTextStyles.h2),
        const SizedBox(height: AppSizes.p12),
        for (final (icon, label) in _supportGoals)
          Padding(
            padding: const EdgeInsets.only(bottom: AppSizes.p12),
            child: Row(
              children: [
                Icon(icon, color: AppColors.green),
                const SizedBox(width: AppSizes.p12),
                Expanded(child: Text(label, style: AppTextStyles.body)),
              ],
            ),
          ),
      ],
    );
  }
}

/// Шаг 2: QR-код для перевода.
class SupportQrScreen extends StatelessWidget {
  const SupportQrScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return _SupportScaffold(
      title: 'QR-код',
      children: [
        Container(
          padding: const EdgeInsets.all(AppSizes.p20),
          decoration: BoxDecoration(
            color: AppColors.white,
            borderRadius: BorderRadius.circular(AppSizes.cardRadius),
            border: Border.all(color: AppColors.line),
          ),
          child: Column(
            children: [
              Text('Отсканируйте QR-код', style: AppTextStyles.h2),
              const SizedBox(height: AppSizes.p8),
              Text(
                'Отсканируйте в приложении своего банка и введите любую сумму.',
                textAlign: TextAlign.center,
                style: AppTextStyles.bodySmallSoft,
              ),
              const SizedBox(height: AppSizes.p16),
              Semantics(
                label: 'QR-код для поддержки Ulush',
                child: QrImageView(
                  data: _supportQrData,
                  size: 220,
                  padding: const EdgeInsets.all(AppSizes.p8),
                  backgroundColor: AppColors.white,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: AppSizes.p16),
        Text(
          'Спасибо, что помогаете Ulush развиваться!',
          textAlign: TextAlign.center,
          style: AppTextStyles.body.copyWith(color: AppColors.inkSoft),
        ),
      ],
    );
  }
}

class _SupportScaffold extends StatelessWidget {
  final String title;
  final List<Widget> children;
  final Widget? bottom;

  const _SupportScaffold({
    required this.title,
    required this.children,
    this.bottom,
  });

  @override
  Widget build(BuildContext context) {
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
                        Expanded(
                          child: Text(
                            title,
                            style: AppTextStyles.h1.copyWith(
                              fontSize: 26,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSizes.p16),
                    ...children,
                  ],
                ),
              ),
              if (bottom != null)
                Padding(
                  padding: const EdgeInsets.all(AppSizes.p20),
                  child: bottom,
                ),
            ],
          ),
        ),
      ),
    );
  }
}
