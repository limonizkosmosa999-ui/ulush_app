import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_sizes.dart';
import '../../core/constants/app_text_styles.dart';
import '../../core/services/auth_service.dart';
import '../../core/services/fundraiser_service.dart';
import '../../data/mock_data.dart';
import '../../logic/notifications/notifications_cubit.dart';
import '../../logic/notifications/notifications_state.dart';
import '../../models/notification_item.dart';
import '../profile/video_report_detail_screen.dart';

class NotificationsScreen extends StatefulWidget {
  const NotificationsScreen({super.key, this.session});
  final AppSession? session;

  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen> {
  Stream<List<FundAnnouncement>>? _announcements;
  List<FundAnnouncement> _latest = [];
  bool _saving = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (widget.session != null) {
      _announcements ??= context
          .read<FundraiserService>()
          .watchAnnouncements(widget.session!.uid);
    }
  }

  Future<void> _markRead(List<String> ids) async {
    if (_saving || ids.isEmpty || widget.session == null) return;
    setState(() => _saving = true);
    try {
      await context
          .read<FundraiserService>()
          .markAnnouncementsRead(widget.session!.uid, ids);
    } on Exception catch (error) {
      debugPrint('Marking announcements read failed: $error');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
          content: Text('Не удалось отметить уведомления прочитанными.'),
        ));
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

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
                const SizedBox(height: AppSizes.p12),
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
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                      TextButton(
                        onPressed: _saving
                            ? null
                            : () {
                                context
                                    .read<NotificationsCubit>()
                                    .markAllAsRead();
                                _markRead(_latest
                                    .where((a) => !a.isRead)
                                    .map((a) => a.id)
                                    .toList());
                              },
                        style: TextButton.styleFrom(
                          foregroundColor: AppColors.green,
                          padding: EdgeInsets.zero,
                          minimumSize: Size.zero,
                          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                        ),
                        child: Text(
                          'Прочитать все',
                          style: AppTextStyles.body.copyWith(
                            color: AppColors.green,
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
                      return StreamBuilder<List<FundAnnouncement>>(
                        stream: _announcements,
                        builder: (context, snapshot) {
                          _latest = snapshot.data ?? [];
                          return ListView(
                            padding: const EdgeInsets.fromLTRB(
                              AppSizes.p16,
                              AppSizes.p4,
                              AppSizes.p16,
                              AppSizes.p20,
                            ),
                            children: [
                              if (widget.session != null && snapshot.hasError)
                                const Text('Не удалось загрузить объявления.')
                              else if (widget.session != null &&
                                  !snapshot.hasData)
                                const Center(
                                    child: CircularProgressIndicator()),
                              for (final item in _latest)
                                Card(
                                  child: ListTile(
                                    title:
                                        Text('Фонд «${item.foundationName}»'),
                                    subtitle: Text(item.message),
                                    trailing: item.isRead
                                        ? null
                                        : const Icon(Icons.circle,
                                            size: 10, color: AppColors.green),
                                    onTap: item.isRead || _saving
                                        ? null
                                        : () => _markRead([item.id]),
                                  ),
                                ),
                              const Padding(
                                padding:
                                    EdgeInsets.symmetric(vertical: AppSizes.p8),
                                child: Text('ДЕМО: уведомления для примера'),
                              ),
                              for (final item in state.items)
                                _NotificationEntry(
                                  item: item,
                                  onMarkRead: item.isUnread
                                      ? () => context
                                          .read<NotificationsCubit>()
                                          .markAsRead(item.id)
                                      : null,
                                  onWatchVideo: item.hasVideoAction
                                      ? () => _openVideoReport(context, item.id)
                                      : null,
                                ),
                            ],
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
            ? AppColors.greenTint
            : AppColors.card;

    return Container(
      margin: const EdgeInsets.only(bottom: AppSizes.p12),
      padding: const EdgeInsets.fromLTRB(
        AppSizes.p16,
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
                    fontWeight: FontWeight.w600,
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
                  const SizedBox(height: AppSizes.p12),
                  FilledButton.icon(
                    onPressed: onWatchVideo,
                    icon: const Icon(Icons.play_arrow_rounded, size: 18.0),
                    label: Text(item.videoActionText),
                    style: FilledButton.styleFrom(
                      backgroundColor: AppColors.green,
                      foregroundColor: AppColors.white,
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSizes.p16,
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
            const SizedBox(width: AppSizes.p12),
            GestureDetector(
              key: ValueKey('mark-read-${item.id}'),
              onTap: onMarkRead,
              behavior: HitTestBehavior.opaque,
              child: const Padding(
                padding: EdgeInsets.only(top: AppSizes.p8),
                child: Icon(
                  Icons.circle,
                  key: ValueKey('notification-unread-dot'),
                  size: 11.0,
                  color: AppColors.green,
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
