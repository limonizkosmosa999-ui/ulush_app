import 'package:flutter_bloc/flutter_bloc.dart';
import '../../data/mock_data.dart';
import '../../models/notification_item.dart';
import 'notifications_state.dart';

/// Управление состоянием уведомлений через Cubit (State Management: BLoC / Cubit).
///
/// В отличие от ChangeNotifier, Cubit работает с неизменяемыми состояниями
/// и оповещает UI через метод [emit], передавая новый объект [NotificationsState].
class NotificationsCubit extends Cubit<NotificationsState> {
  NotificationsCubit()
      : super(const NotificationsState(items: MockData.notifications));

  /// Отметить все уведомления как прочитанные.
  void markAllAsRead() {
    final updatedList = state.items.map((item) {
      if (!item.isUnread) return item;

      return NotificationItem(
        id: item.id,
        title: item.title,
        subtitle: item.subtitle,
        imagePath: item.imagePath,
        isUnread: false,
        isHighlighted: item.isHighlighted,
        isEarlierStyle: item.isEarlierStyle,
        hasVideoAction: item.hasVideoAction,
        videoActionText: item.videoActionText,
        section: item.section,
      );
    }).toList();

    emit(state.copyWith(items: updatedList));
  }

  /// Отметить конкретное уведомление как прочитанное по его ID.
  void markAsRead(String id) {
    final updatedList = state.items.map((item) {
      if (item.id != id) return item;

      return NotificationItem(
        id: item.id,
        title: item.title,
        subtitle: item.subtitle,
        imagePath: item.imagePath,
        isUnread: false,
        isHighlighted: item.isHighlighted,
        isEarlierStyle: item.isEarlierStyle,
        hasVideoAction: item.hasVideoAction,
        videoActionText: item.videoActionText,
        section: item.section,
      );
    }).toList();

    emit(state.copyWith(items: updatedList));
  }

  /// Сбросить все уведомления к исходному состоянию (вернуть непрочитанные).
  void resetNotifications() {
    emit(const NotificationsState(items: MockData.notifications));
  }
}
