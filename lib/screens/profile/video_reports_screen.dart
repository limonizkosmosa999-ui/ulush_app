import 'package:flutter/material.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_sizes.dart';
import '../../core/constants/app_text_styles.dart';
import '../../data/mock_data.dart';
import '../../models/feed_video_item.dart';
import '../../shared/widgets/adaptive_container.dart';
import '../../shared/widgets/app_back_button.dart';
import 'video_report_detail_screen.dart';

class VideoReportsScreen extends StatelessWidget {
  const VideoReportsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: AdaptiveContainer(
          maxWidth: 800.0,
          child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSizes.p20,
                AppSizes.p12,
                AppSizes.p20,
                AppSizes.p16,
              ),
              child: Row(
                children: [
                  const AppBackButton(),
                  const SizedBox(width: AppSizes.p12),
                  Text(
                    'Видеоотчёты',
                    style: AppTextStyles.h1.copyWith(fontSize: 25.0),
                  ),
                ],
              ),
            ),
            Expanded(
              child: ListView.builder(
                padding: const EdgeInsets.fromLTRB(
                  AppSizes.p20,
                  0,
                  AppSizes.p20,
                  AppSizes.p20,
                ),
                itemCount: MockData.feedVideos.length,
                itemBuilder: (context, index) {
                  final video = MockData.feedVideos[index];
                  return _VideoReportCard(
                    video: video,
                    onTap: () => Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => VideoReportDetailScreen(video: video),
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    ),
  );
}
}

class _VideoReportCard extends StatelessWidget {
  final FeedVideoItem video;
  final VoidCallback onTap;

  const _VideoReportCard({required this.video, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: AppSizes.p16),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(AppSizes.cardRadius),
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(AppSizes.cardRadius),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ClipRRect(
                borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(AppSizes.cardRadius),
                ),
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    Image.asset(
                      video.videoThumbnail,
                      width: double.infinity,
                      height: 190.0,
                      fit: BoxFit.cover,
                    ),
                    const CircleAvatar(
                      radius: 27.0,
                      backgroundColor: Colors.white,
                      child: Icon(
                        Icons.play_arrow_rounded,
                        color: AppColors.ink,
                        size: 34.0,
                      ),
                    ),
                    Positioned(
                      top: AppSizes.p12,
                      right: AppSizes.p12,
                      child: _DurationBadge(duration: video.duration),
                    ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(AppSizes.p16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      video.reportTitle ?? video.tag,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTextStyles.h3.copyWith(fontSize: 15.0),
                    ),
                    const SizedBox(height: AppSizes.p4),
                    Text(video.description, style: AppTextStyles.bodySoft),
                  ],
                ),
              ),
            ],
          ),
        ),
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
        horizontal: AppSizes.p8,
        vertical: AppSizes.p4,
      ),
      decoration: BoxDecoration(
        color: Colors.black.withValues(alpha: 0.65),
        borderRadius: BorderRadius.circular(AppSizes.pillRadius),
      ),
      child: Text(
        'YouTube · $duration',
        style: AppTextStyles.bodySmall.copyWith(color: AppColors.white),
      ),
    );
  }
}
