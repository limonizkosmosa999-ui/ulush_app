import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_sizes.dart';
import '../../core/constants/app_text_styles.dart';
import '../../data/mock_data.dart';
import '../../logic/notifications/notifications_cubit.dart';
import '../../logic/notifications/notifications_state.dart';
import '../../models/notification_item.dart';
import '../profile/video_report_detail_screen.dart';

class NotificationsScreen extends StatelessWidget {
  const NotificationsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final screenHeight = MediaQuery.sizeOf(context).height;

    return SafeArea(
      top: false,
      child: Align(
        alignment: Alignment.bottomCenter,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 580),
          child: Container(
            key: const ValueKey('notifications-sheet'),
            height: screenHeight * 0.73,
            decoration: const BoxDecoration(
          color: AppColors.background,
          borderRadius: BorderRadius.vertical(
            top: Radius.circular(AppSizes.cardRadius + 12),
          ),
        ),
        child: Column(
          children: [
            const SizedBox(height: AppSizes.p10),
            Container(
              width: 42.0,
              height: 5.0,
              decoration: BoxDecoration(
                color: const Color(0xFFD8CCB9),
                borderRadius: BorderRadius.circular(AppSizes.pillRadius),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSizes.p20,
                AppSizes.p16,
                AppSizes.p20,
                AppSizes.p8,
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      'Уведомления',
                      style: AppTextStyles.h1.copyWith(
                        fontSize: 22.0,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                  TextButton(
                    onPressed: () =>
                        context.read<NotificationsCubit>().markAllAsRead(),
                    style: TextButton.styleFrom(
                      foregroundColor: AppColors.blue,
                      padding: EdgeInsets.zero,
                      minimumSize: Size.zero,
                      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    ),
                    child: Text(
                      'Прочитать все',
                      style: AppTextStyles.body.copyWith(
                        color: AppColors.blue,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: BlocBuilder<NotificationsCubit, NotificationsState>(
                builder: (context, state) {
                  return ListView.builder(
                    padding: const EdgeInsets.fromLTRB(
                      AppSizes.p16,
                      AppSizes.p4,
                      AppSizes.p16,
                      AppSizes.p20,
                    ),
                    itemCount: state.items.length,
                    itemBuilder: (context, index) {
                      final item = state.items[index];
                      return _NotificationEntry(
                        item: item,
                        onMarkRead: item.isUnread
                            ? () => context
                                .read<NotificationsCubit>()
                                .markAsRead(item.id)
                            : null,
                        onWatchVideo: item.hasVideoAction
                            ? () => _openVideoReport(context, item.id)
                            : null,
                      );
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    ),
  ),
);
  }

  void _openVideoReport(BuildContext context, String notificationId) {
    final videoId = notificationId == 'notif_1' ? 'feed_kids' : 'feed_aisha';
    final video = MockData.feedVideos.firstWhere(
      (item) => item.id == videoId,
    );
    final navigator = Navigator.of(context, rootNavigator: true);
    Navigator.of(context).pop();
    navigator.push(
      MaterialPageRoute<void>(
        builder: (_) => VideoReportDetailScreen(video: video),
      ),
    );
  }
}

class _NotificationEntry extends StatelessWidget {
  final NotificationItem item;
  final VoidCallback? onMarkRead;
  final VoidCallback? onWatchVideo;

  const _NotificationEntry({
    required this.item,
    required this.onMarkRead,
    required this.onWatchVideo,
  });

  @override
  Widget build(BuildContext context) {
    final background = item.isEarlierStyle
        ? AppColors.background
        : item.isHighlighted
            ? AppColors.kit
            : AppColors.card;

    return Container(
      margin: const EdgeInsets.only(bottom: AppSizes.p10),
      padding: const EdgeInsets.fromLTRB(
        AppSizes.p14,
        AppSizes.p12,
        AppSizes.p12,
        AppSizes.p12,
      ),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(AppSizes.cardRadius),
        border: item.isEarlierStyle
            ? Border.all(color: AppColors.line, width: 1.5)
            : null,
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.title,
                  style: AppTextStyles.h3.copyWith(
                    fontSize: 14.5,
                    fontWeight: FontWeight.w700,
                    height: 1.3,
                  ),
                ),
                const SizedBox(height: AppSizes.p4),
                Text(
                  item.subtitle,
                  style: AppTextStyles.bodySmallSoft.copyWith(
                    fontSize: 12.5,
                    height: 1.3,
                  ),
                ),
                if (item.hasVideoAction) ...[
                  const SizedBox(height: AppSizes.p10),
                  FilledButton.icon(
                    onPressed: onWatchVideo,
                    icon: const Icon(Icons.play_arrow_rounded, size: 18.0),
                    label: Text(item.videoActionText),
                    style: FilledButton.styleFrom(
                      backgroundColor: AppColors.green,
                      foregroundColor: AppColors.white,
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSizes.p14,
                        vertical: AppSizes.p8,
                      ),
                      minimumSize: const Size(0, 40),
                      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    ),
                  ),
                ],
              ],
            ),
          ),
          if (item.isUnread && onMarkRead != null) ...[
            const SizedBox(width: AppSizes.p10),
            GestureDetector(
              key: ValueKey('mark-read-${item.id}'),
              onTap: onMarkRead,
              behavior: HitTestBehavior.opaque,
              child: const Padding(
                padding: EdgeInsets.only(top: AppSizes.p6),
                child: Icon(
                  Icons.circle,
                  key: ValueKey('notification-unread-dot'),
                  size: 11.0,
                  color: AppColors.blue,
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
