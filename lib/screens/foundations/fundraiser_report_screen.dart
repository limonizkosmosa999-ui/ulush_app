import 'package:flutter/material.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_sizes.dart';
import '../../core/constants/app_text_styles.dart';
import '../../shared/widgets/app_back_button.dart';

class FundraiserReportScreen extends StatefulWidget {
  final String campaignTitle;

  const FundraiserReportScreen({
    super.key,
    required this.campaignTitle,
  });

  @override
  State<FundraiserReportScreen> createState() =>
      _FundraiserReportScreenState();
}

class _FundraiserReportScreenState extends State<FundraiserReportScreen> {
  final _videoController = TextEditingController();
  final _spentController = TextEditingController(text: '14 780');
  final _commentController = TextEditingController(
    text: 'Остаток 220 сом пошёл на тетради. Дети поблагодарили всех!',
  );
  int _receiptCount = 0;

  @override
  void dispose() {
    _videoController.dispose();
    _spentController.dispose();
    _commentController.dispose();
    super.dispose();
  }

  void _publishReport() {
    final videoUri = Uri.tryParse(_videoController.text.trim());
    final isVideoUrl = videoUri != null &&
        (videoUri.host == 'youtube.com' ||
            videoUri.host == 'www.youtube.com' ||
            videoUri.host == 'youtu.be');
    final amount = _spentController.text.replaceAll(RegExp(r'\D'), '');
    if (!isVideoUrl || amount.isEmpty || _receiptCount == 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Добавьте ссылку на YouTube, сумму и фото чеков'),
        ),
      );
      return;
    }
    Navigator.of(context).pop(true);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      bottomNavigationBar: SafeArea(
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
                height: 56,
                width: double.infinity,
                child: FilledButton(
                  onPressed: _publishReport,
                  style: FilledButton.styleFrom(
                    backgroundColor: AppColors.green,
                    foregroundColor: AppColors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius:
                          BorderRadius.circular(AppSizes.cardRadius),
                    ),
                  ),
                  child: Text(
                    'Опубликовать и отправить пуш',
                    style: AppTextStyles.button.copyWith(fontSize: 16),
                  ),
                ),
              ),
              const SizedBox(height: AppSizes.p6),
              Text(
                'Выплата уйдёт после проверки отчёта командой Ulush',
                textAlign: TextAlign.center,
                style: AppTextStyles.bodySmallSoft,
              ),
            ],
          ),
        ),
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(
            AppSizes.p20,
            AppSizes.p12,
            AppSizes.p20,
            AppSizes.p24,
          ),
          children: [
            Row(
              children: [
                const AppBackButton(),
                const SizedBox(width: AppSizes.p12),
                Text(
                  'Отчёт по сбору',
                  style: AppTextStyles.h1.copyWith(fontSize: 23),
                ),
              ],
            ),
            const SizedBox(height: AppSizes.p16),
            Container(
              padding: const EdgeInsets.all(AppSizes.p14),
              decoration: BoxDecoration(
                color: AppColors.kit,
                borderRadius: BorderRadius.circular(AppSizes.cardRadius),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(widget.campaignTitle, style: AppTextStyles.h3),
                  const SizedBox(height: AppSizes.p2),
                  Text(
                    'Собрано 15 000 сом · 41 донор получит пуш',
                    style: AppTextStyles.bodySmallSoft,
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSizes.p16),
            _ReportField(
              label: 'ССЫЛКА НА ВИДЕО (YOUTUBE)',
              child: TextField(
                controller: _videoController,
                keyboardType: TextInputType.url,
                decoration: const InputDecoration(
                  hintText: 'youtube.com/watch?v=...',
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.only(
                top: AppSizes.p2,
                bottom: AppSizes.p14,
              ),
              child: Text(
                'Видео загрузится на канал Ulush — вставьте ссылку',
                style: AppTextStyles.bodySmallSoft,
              ),
            ),
            _ReportField(
              label: 'ПОТРАЧЕНО',
              child: TextField(
                controller: _spentController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  suffixText: 'сом',
                ),
              ),
            ),
            _ReportField(
              label: 'ЧЕКИ И НАКЛАДНЫЕ',
              child: OutlinedButton.icon(
                onPressed: () => setState(() => _receiptCount += 2),
                style: OutlinedButton.styleFrom(
                  foregroundColor: AppColors.ink,
                  backgroundColor: AppColors.card,
                  minimumSize: const Size.fromHeight(82),
                  side: const BorderSide(color: Color(0xFFD6C5AA)),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(AppSizes.cardRadius),
                  ),
                ),
                icon: const Icon(Icons.add_photo_alternate_outlined),
                label: Text(
                  _receiptCount == 0
                      ? 'Добавить фото чеков'
                      : 'Фото чеков ($_receiptCount)',
                  style: AppTextStyles.h3,
                ),
              ),
            ),
            _ReportField(
              label: 'КОММЕНТАРИЙ',
              child: TextField(
                controller: _commentController,
                minLines: 2,
                maxLines: 4,
                decoration: const InputDecoration(
                  hintText: 'Расскажите, как прошла закупка и кому помогли',
                ),
              ),
            ),
            Container(
              padding: const EdgeInsets.all(AppSizes.p14),
              decoration: BoxDecoration(
                color: AppColors.card,
                borderRadius: BorderRadius.circular(AppSizes.cardRadius),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Выплата на счёт', style: AppTextStyles.h3),
                        Text(
                          'Фонд «Умут» ····4821',
                          style: AppTextStyles.bodySmallSoft,
                        ),
                      ],
                    ),
                  ),
                  Text('15 000 сом', style: AppTextStyles.price),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ReportField extends StatelessWidget {
  final String label;
  final Widget child;

  const _ReportField({required this.label, required this.child});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSizes.p14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: AppTextStyles.caption),
          const SizedBox(height: AppSizes.p6),
          DecoratedBox(
            decoration: BoxDecoration(
              color: AppColors.card,
              borderRadius: BorderRadius.circular(AppSizes.cardRadius),
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppSizes.p14),
              child: child,
            ),
          ),
        ],
      ),
    );
  }
}
