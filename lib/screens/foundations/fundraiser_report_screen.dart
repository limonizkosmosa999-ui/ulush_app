import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../core/services/auth_service.dart';
import '../../core/services/fundraiser_service.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_sizes.dart';
import '../../core/constants/app_text_styles.dart';
import '../../shared/widgets/app_back_button.dart';

class FundraiserReportScreen extends StatefulWidget {
  final String campaignTitle;
  final String? campaignId;

  const FundraiserReportScreen({
    super.key,
    required this.campaignTitle,
    this.campaignId,
  });

  @override
  State<FundraiserReportScreen> createState() =>
      _FundraiserReportScreenState();
}

class _FundraiserReportScreenState extends State<FundraiserReportScreen> {
  final _videoController = TextEditingController();
  final _spentController = TextEditingController();
  final _commentController = TextEditingController();
  bool _sending = false;

  @override
  void dispose() {
    _videoController.dispose();
    _spentController.dispose();
    _commentController.dispose();
    super.dispose();
  }

  Future<void> _publishReport() async {
    if (_sending) return;
    if (widget.campaignId == null) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
        content: Text('Это демо-сбор: отчёт не отправляется.'),
      ));
      return;
    }
    final videoUrl = _videoController.text.trim();
    final videoUri = Uri.tryParse(videoUrl);
    final isVideoUrl = videoUri != null &&
        RegExp(r'^https://(www\.youtube\.com|youtube\.com|youtu\.be)/[^\s]+$')
            .hasMatch(videoUrl) &&
        videoUri.scheme == 'https' &&
        videoUri.userInfo.isEmpty &&
        !videoUri.hasPort &&
        videoUri.path.isNotEmpty &&
        (videoUri.host == 'youtube.com' ||
            videoUri.host == 'www.youtube.com' ||
            videoUri.host == 'youtu.be');
    final amountText = _spentController.text.trim();
    final amount = int.tryParse(amountText.replaceAll(' ', ''));
    final comment = _commentController.text.trim();
    if (!isVideoUrl ||
        videoUrl.length > 500 ||
        !RegExp(r'^[0-9 ]+$').hasMatch(amountText) ||
        amount == null || amount < 0 || amount > 1000000000 ||
        comment.length > 2000) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Проверьте ссылку HTTPS на YouTube, сумму и длину комментария (до 2000 символов).'),
        ),
      );
      return;
    }
    setState(() => _sending = true);
    try {
      final auth = context.read<AuthService>();
      final service = context.read<FundraiserService>();
      final session = await auth.watchSession().first;
      if (session?.foundationId == null) {
        throw const AuthException('Foundation access required', code: 'permission_denied');
      }
      await service.submitReport(session!, FundReport(
        campaignId: widget.campaignId!,
        videoUrl: videoUrl,
        spentAmount: amount,
        comment: comment,
        status: 'pending',
      ));
      if (mounted) Navigator.of(context).pop(true);
    } on PostgrestException catch (error) {
      debugPrint('Report submission failed: ${error.code}');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
          content: Text('Не удалось отправить отчёт. Проверьте доступ и соединение.'),
        ));
      }
    } on AuthException catch (error) {
      debugPrint('Report submission failed: ${error.code}');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
          content: Text('Не удалось отправить отчёт. Проверьте доступ и соединение.'),
        ));
      }
    } finally {
      if (mounted) setState(() => _sending = false);
    }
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
                  onPressed: _sending ? null : _publishReport,
                  style: FilledButton.styleFrom(
                    backgroundColor: AppColors.green,
                    foregroundColor: AppColors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius:
                          BorderRadius.circular(AppSizes.cardRadius),
                    ),
                  ),
                  child: Text(
                    _sending ? 'Отправляем…' : 'Отправить на проверку',
                    style: AppTextStyles.button.copyWith(fontSize: 16),
                  ),
                ),
              ),
              const SizedBox(height: AppSizes.p6),
              Text(
                'После проверки отчёт можно будет опубликовать.',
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
                    widget.campaignId == null
                        ? 'Демонстрационный сбор'
                        : 'Отчёт будет проверен командой Ulush',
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
                'Загрузите видео самостоятельно и вставьте ссылку.',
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
            const _ReportField(
              label: 'ЧЕКИ И НАКЛАДНЫЕ',
              child: Padding(
                padding: EdgeInsets.symmetric(vertical: AppSizes.p14),
                child: Text('Загрузка чеков пока недоступна. Передайте их команде Ulush отдельно.'),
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
