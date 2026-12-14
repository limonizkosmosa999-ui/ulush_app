import 'package:flutter/material.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_sizes.dart';
import '../../core/constants/app_text_styles.dart';
import '../../models/impact_history_item.dart';
import '../../shared/widgets/adaptive_container.dart';
import '../../shared/widgets/app_back_button.dart';

class HistoryDetailScreen extends StatelessWidget {
  final ImpactHistoryItem item;

  const HistoryDetailScreen({super.key, required this.item});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: AdaptiveContainer(
          maxWidth: 720.0,
          child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(
            AppSizes.p20,
            AppSizes.p12,
            AppSizes.p20,
            AppSizes.p24,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const AppBackButton(),
              const SizedBox(height: AppSizes.p16),
              ClipRRect(
                borderRadius: BorderRadius.circular(AppSizes.cardRadius),
                child: Image.asset(
                  item.imagePath,
                  width: double.infinity,
                  height: 240.0,
                  fit: BoxFit.cover,
                ),
              ),
              const SizedBox(height: AppSizes.p20),
              Text(item.title, style: AppTextStyles.h1.copyWith(fontSize: 25.0)),
              const SizedBox(height: AppSizes.p8),
              Text(item.dateAndStatus, style: AppTextStyles.bodySoft),
              const SizedBox(height: AppSizes.p16),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(AppSizes.p16),
                decoration: BoxDecoration(
                  color: AppColors.card,
                  borderRadius: BorderRadius.circular(AppSizes.cardRadius),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _DetailLine(label: 'Кому доставлено', value: item.recipient),
                    const Divider(height: AppSizes.p24),
                    _DetailLine(label: 'Стоимость набора', value: item.priceText),
                  ],
                ),
              ),
              const SizedBox(height: AppSizes.p20),
              Text('О событии', style: AppTextStyles.h2.copyWith(fontSize: 19.0)),
              const SizedBox(height: AppSizes.p8),
              Text(item.description, style: AppTextStyles.bodySoft),
              const SizedBox(height: AppSizes.p20),
              Text('Статус', style: AppTextStyles.h2.copyWith(fontSize: 19.0)),
              const SizedBox(height: AppSizes.p8),
              Row(
                children: [
                  const Icon(Icons.check_circle, color: AppColors.green),
                  const SizedBox(width: AppSizes.p8),
                  Text('Доставлено', style: AppTextStyles.body),
                ],
              ),
            ],
          ),
        ),
      ),
    ),
  );
}
}

class _DetailLine extends StatelessWidget {
  final String label;
  final String value;

  const _DetailLine({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(child: Text(label, style: AppTextStyles.bodySoft)),
        const SizedBox(width: AppSizes.p8),
        Flexible(
          child: Text(
            value,
            textAlign: TextAlign.end,
            style: AppTextStyles.body.copyWith(fontWeight: FontWeight.w600),
          ),
        ),
      ],
    );
  }
}
