import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../core/services/auth_service.dart';
import '../../core/services/fundraiser_service.dart';
import '../../core/services/upload_picker.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_sizes.dart';
import '../../core/constants/app_text_styles.dart';
import '../../shared/widgets/app_back_button.dart';
import '../../shared/widgets/adaptive_container.dart';
import '../../shared/widgets/app_network_or_asset_image.dart';
import '../../models/fundraiser.dart';

class FundraiserReportScreen extends StatefulWidget {
  final String campaignTitle;
  final String? campaignId;
  final Fundraiser? fundraiser;

  const FundraiserReportScreen({
    super.key,
    required this.campaignTitle,
    this.campaignId,
    this.fundraiser,
  });

  @override
  State<FundraiserReportScreen> createState() => _FundraiserReportScreenState();
}

class _FundraiserReportScreenState extends State<FundraiserReportScreen> {
  final _videoController = TextEditingController();
  final _spentController = TextEditingController();
  final _commentController = TextEditingController();
  bool _sending = false;
  List<UploadFile> _documents = [];

  @override
  void dispose() {
    _videoController.dispose();
    _spentController.dispose();
    _commentController.dispose();
    super.dispose();
  }

  Future<void> _selectDocuments() async {
    try {
      final files = await pickUploads(documents: true);
      if (files != null && mounted) setState(() => _documents = files);
    } on FormatException catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(error.message)));
      }
    } on PlatformException catch (error) {
      debugPrint('Document selection failed: ${error.code}');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Не удалось выбрать документы.')));
      }
    }
  }

  Future<void> _publishReport() async {
    if (_sending) return;
    if (widget.campaignId == null) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
        content: Text(
            'Это пример. Создайте реальный сбор в кабинете фонда и отправьте отчёт по нему.'),
      ));
      return;
    }
    final enteredUrl = _videoController.text.trim();
    final videoUrl = enteredUrl.startsWith('youtube.com/') ||
            enteredUrl.startsWith('www.youtube.com/') ||
            enteredUrl.startsWith('youtu.be/')
        ? 'https://$enteredUrl'
        : enteredUrl;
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
        amount == null ||
        amount < 0 ||
        amount > 1000000000 ||
        comment.length > 2000) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
              'Проверьте ссылку HTTPS на YouTube, сумму и длину комментария (до 2000 символов).'),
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
        throw const AuthException('Foundation access required',
            code: 'permission_denied');
      }
      await service.submitReport(
          session!,
          FundReport(
            campaignId: widget.campaignId!,
            videoUrl: videoUrl,
            spentAmount: amount,
            comment: comment,
            status: 'pending',
            documents: _documents,
          ));
      if (mounted) Navigator.of(context).pop(true);
    } on PostgrestException catch (error) {
      debugPrint('Report submission failed: ${error.code}');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
          content: Text(
              'Не удалось отправить отчёт. Проверьте доступ и соединение.'),
        ));
      }
    } on StorageException catch (error) {
      debugPrint('Report document upload failed: ${error.statusCode}');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
          content: Text(
              'Не удалось загрузить документы. Проверьте настройки хранилища и соединение.'),
        ));
      }
    } on AuthException catch (error) {
      debugPrint('Report submission failed: ${error.code}');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
          content: Text(
              'Не удалось отправить отчёт. Проверьте доступ и соединение.'),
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
        child: AdaptiveContainer.bottomBar(
          maxWidth: 720,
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
                const SizedBox(height: AppSizes.p8),
                Text(
                  'После проверки отчёт можно будет опубликовать.',
                  textAlign: TextAlign.center,
                  style: AppTextStyles.bodySmallSoft,
                ),
              ],
            ),
          ),
        ),
      ),
      body: SafeArea(
        child: AdaptiveContainer(
          maxWidth: 720,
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
                  Expanded(
                    child: Text(
                      'Отчёт по сбору',
                      style: AppTextStyles.h1.copyWith(fontSize: 23),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSizes.p16),
              Container(
                padding: const EdgeInsets.all(AppSizes.p16),
                decoration: BoxDecoration(
                  color: AppColors.greenTint,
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
                    if (widget.fundraiser case final fundraiser?)
                      FundraiserReportSummary(fundraiser: fundraiser),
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
                  bottom: AppSizes.p16,
                ),
                child: Text(
                  'Загрузите видео самостоятельно и вставьте ссылку.',
                  style: AppTextStyles.bodySmallSoft,
                ),
              ),
              _ReportField(
                label: 'Потрачено',
                child: TextField(
                  controller: _spentController,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(
                    suffixText: 'сом',
                  ),
                ),
              ),
              _ReportField(
                label: 'Чеки и накладные',
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    TextButton.icon(
                      onPressed: _sending ? null : _selectDocuments,
                      icon: const Icon(Icons.attach_file),
                      label: const Text('Выбрать файлы'),
                    ),
                    const Text(
                        'До 5 файлов JPG, PNG, WEBP или PDF, каждый до 5 МБ. Только для фонда и проверки.'),
                    for (final file in _documents) Text(file.name),
                    if (_documents.isNotEmpty)
                      TextButton(
                          onPressed: _sending
                              ? null
                              : () => setState(() => _documents = []),
                          child: const Text('Убрать файлы')),
                  ],
                ),
              ),
              _ReportField(
                label: 'Комментарий',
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
      ),
    );
  }
}

class FundraiserReportSummary extends StatelessWidget {
  const FundraiserReportSummary({super.key, required this.fundraiser});
  final Fundraiser fundraiser;

  @override
  Widget build(BuildContext context) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: AppSizes.p12),
          ClipRRect(
            borderRadius: BorderRadius.circular(AppSizes.cardRadius),
            child: SizedBox(
              height: 160,
              width: double.infinity,
              child: AppNetworkOrAssetImage(imagePath: fundraiser.imagePath),
            ),
          ),
          const SizedBox(height: AppSizes.p12),
          Text('Фонд: ${fundraiser.foundationName}'),
          Text('Кому помогаем: ${fundraiser.subtitle}'),
          Text('Цель: ${fundraiser.targetAmount} сом'),
          Text('Собрано: ${fundraiser.collectedAmount} сом'),
          Text('Срок: ${fundraiser.deadline}'),
          Text('Категория: ${fundraiser.categoryId}'),
          Text('Доноров: ${fundraiser.donorCount}'),
          const SizedBox(height: AppSizes.p8),
          const Text('Смета:'),
          for (final item in fundraiser.budget)
            Text('${item.title} — ${item.amount} сом'),
          Text(
              'Итого по товарам: ${fundraiser.budget.fold<int>(0, (total, item) => total + item.amount)} сом'),
        ],
      );
}

class _ReportField extends StatelessWidget {
  final String label;
  final Widget child;

  const _ReportField({required this.label, required this.child});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSizes.p16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: AppTextStyles.caption),
          const SizedBox(height: AppSizes.p8),
          DecoratedBox(
            decoration: BoxDecoration(
              color: AppColors.card,
              borderRadius: BorderRadius.circular(AppSizes.cardRadius),
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppSizes.p16),
              child: child,
            ),
          ),
        ],
      ),
    );
  }
}
