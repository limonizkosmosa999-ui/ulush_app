import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_sizes.dart';
import '../../core/constants/app_text_styles.dart';
import '../../models/feed_video_item.dart';
import '../../screens/feed/widgets/receipt_bottom_sheet.dart';
import '../../shared/widgets/adaptive_container.dart';
import '../../shared/widgets/app_back_button.dart';
import '../../shared/widgets/verified_label.dart';

class VideoReportDetailScreen extends StatefulWidget {
  final FeedVideoItem video;

  const VideoReportDetailScreen({super.key, required this.video});

  @override
  State<VideoReportDetailScreen> createState() =>
      _VideoReportDetailScreenState();
}

class _VideoReportDetailScreenState extends State<VideoReportDetailScreen> {
  bool _isPlaying = false;

  @override
  Widget build(BuildContext context) {
    final video = widget.video;
    final title = video.reportTitle ?? video.tag;
    final foundationName = video.foundationName ?? video.authorName;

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
            AppSizes.p16,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const AppBackButton(),
                  const SizedBox(width: AppSizes.p12),
                  Expanded(
                    child: Text(
                      'Видеоотчёт',
                      style: AppTextStyles.h1.copyWith(fontSize: 25),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSizes.p12),
              _ReportNotice(description: video.description),
              const SizedBox(height: AppSizes.p16),
              ClipRRect(
                borderRadius: BorderRadius.circular(AppSizes.cardRadius),
                child: AspectRatio(
                  aspectRatio: 1.78,
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      Image.asset(video.videoThumbnail, fit: BoxFit.cover),
                      ColoredBox(color: Colors.black.withValues(alpha: 0.22)),
                      Center(
                        child: IconButton(
                          tooltip: _isPlaying ? 'Пауза' : 'Воспроизвести',
                          onPressed: _togglePlayback,
                          style: IconButton.styleFrom(
                            backgroundColor: AppColors.white,
                            foregroundColor: AppColors.ink,
                            fixedSize: const Size(68, 68),
                          ),
                          icon: Icon(
                            _isPlaying
                                ? Icons.pause_rounded
                                : Icons.play_arrow_rounded,
                            size: 38,
                          ),
                        ),
                      ),
                      Positioned(
                        right: AppSizes.p12,
                        bottom: AppSizes.p12,
                        child: _DurationBadge(duration: video.duration),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: AppSizes.p20),
              Text(
                title,
                style: AppTextStyles.h1.copyWith(fontSize: 23),
              ),
              const SizedBox(height: AppSizes.p4),
              Text(
                'Сбор завершён · '
                '${video.campaignTotalText ?? '${video.receiptAmount} сом'}'
                '${video.participantCount == null ? '' : ' · ${video.participantCount} участника'}',
                style: AppTextStyles.body.copyWith(
                  color: AppColors.green,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: AppSizes.p16),
              _ReceiptSummary(
                amount: '${video.receiptAmount} сом',
                onTap: () => ReceiptBottomSheet.show(context, video),
              ),
              const SizedBox(height: AppSizes.p16),
              _FoundationCard(foundationName: foundationName),
            ],
          ),
        ),
      ),
    ),
    bottomNavigationBar: AdaptiveContainer.bottomBar(
      maxWidth: 720.0,
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(
            AppSizes.p20,
            AppSizes.p8,
            AppSizes.p20,
            AppSizes.p20,
          ),
          child: Row(
            children: [
              Expanded(
                child: SizedBox(
                  height: 62,
                  child: FilledButton(
                    onPressed: _showYoutubeNotice,
                    style: FilledButton.styleFrom(
                      backgroundColor: AppColors.green,
                      foregroundColor: AppColors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius:
                            BorderRadius.circular(AppSizes.cardRadius + 2),
                      ),
                    ),
                    child: Text(
                      'Смотреть на YouTube',
                      style: AppTextStyles.button.copyWith(fontSize: 16),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: AppSizes.p12),
              SizedBox(
                height: 62,
                child: FilledButton(
                  onPressed: _shareReport,
                  style: FilledButton.styleFrom(
                    backgroundColor: AppColors.card,
                    foregroundColor: AppColors.ink,
                    shape: RoundedRectangleBorder(
                      borderRadius:
                          BorderRadius.circular(AppSizes.cardRadius + 2),
                    ),
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSizes.p16,
                    ),
                  ),
                  child: Text(
                    'Поделиться',
                    style: AppTextStyles.button.copyWith(
                      color: AppColors.ink,
                      fontSize: 15,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    ),
  );
}

  void _togglePlayback() {
    setState(() => _isPlaying = !_isPlaying);
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        const SnackBar(
          content: Text(
            'Это демонстрационный видеоотчёт: воспроизведение пока не подключено.',
          ),
        ),
      );
  }

  void _showYoutubeNotice() {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        const SnackBar(
          content: Text('Видео появится на YouTube после публикации фондом.'),
        ),
      );
  }

  Future<void> _shareReport() async {
    final title = widget.video.reportTitle ?? widget.video.tag;
    await Clipboard.setData(
      ClipboardData(text: '$title\n${widget.video.description}'),
    );
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        const SnackBar(content: Text('Информация о видео скопирована')),
      );
  }
}

class _ReportNotice extends StatelessWidget {
  final String description;

  const _ReportNotice({required this.description});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppSizes.p16),
      decoration: BoxDecoration(
        color: AppColors.greenTint,
        borderRadius: BorderRadius.circular(AppSizes.cardRadius),
      ),
      child: Row(
        children: [
          const CircleAvatar(
            radius: 20,
            backgroundColor: AppColors.ink,
            child: Icon(Icons.play_arrow_rounded, color: AppColors.white),
          ),
          const SizedBox(width: AppSizes.p12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Ulush · Видеоотчёт готов',
                  style: AppTextStyles.h3.copyWith(fontSize: 15),
                ),
                const SizedBox(height: AppSizes.p2),
                Text(
                  description,
                  style: AppTextStyles.bodySoft.copyWith(
                    fontSize: 13,
                    height: 1.35,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _DurationBadge extends StatelessWidget {
  final String duration;

  const _DurationBadge({required this.duration});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSizes.p12,
        vertical: AppSizes.p8,
      ),
      decoration: BoxDecoration(
        color: AppColors.background,
        borderRadius: BorderRadius.circular(AppSizes.pillRadius),
      ),
      child: Text(
        'YouTube · $duration',
        style: AppTextStyles.bodySmall.copyWith(fontWeight: FontWeight.w600),
      ),
    );
  }
}

class _ReceiptSummary extends StatelessWidget {
  final String amount;
  final VoidCallback onTap;

  const _ReceiptSummary({required this.amount, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(
        horizontal: AppSizes.p16,
        vertical: AppSizes.p12,
      ),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(AppSizes.cardRadius),
      ),
      child: Column(
        children: [
          Row(
            children: [
              const Icon(Icons.check_rounded, size: 20),
              const SizedBox(width: AppSizes.p8),
              Expanded(child: Text('Закуплено на', style: AppTextStyles.body)),
              Text(
                amount,
                style: AppTextStyles.h3.copyWith(fontWeight: FontWeight.w600),
              ),
            ],
          ),
          const Divider(height: AppSizes.p20, color: AppColors.line),
          Row(
            children: [
              Expanded(
                child: Text('Чек и накладная', style: AppTextStyles.body),
              ),
              TextButton(
                onPressed: onTap,
                style: TextButton.styleFrom(
                  foregroundColor: AppColors.green,
                  padding: EdgeInsets.zero,
                  minimumSize: Size.zero,
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                ),
                child: Text(
                  'Открыть',
                  style: AppTextStyles.body.copyWith(
                    color: AppColors.green,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _FoundationCard extends StatelessWidget {
  final String foundationName;

  const _FoundationCard({required this.foundationName});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppSizes.p12),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(AppSizes.cardRadius),
      ),
      child: Row(
        children: [
          const CircleAvatar(
            radius: 22,
            backgroundColor: AppColors.green,
            child: Text(
              'У',
              style: TextStyle(
                color: AppColors.white,
                fontSize: 20,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          const SizedBox(width: AppSizes.p12),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Фонд «$foundationName»', style: AppTextStyles.h3),
              VerifiedLabel(
                'Проверенный фонд',
                style: AppTextStyles.body.copyWith(
                  color: AppColors.green,
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
