import '../../models/notification_item.dart';

/// Неизменяемое состояние экрана уведомлений (State Management: Cubit State).
class NotificationsState {
  /// Список всех уведомлений.
  final List<NotificationItem> items;

  /// Флаг загрузки (на будущее для API).
  final bool isLoading;

  const NotificationsState({
    required this.items,
    this.isLoading = false,
  });

  /// Количество непрочитанных уведомлений.
  int get unreadCount => items.where((item) => item.isUnread).length;

  /// Есть ли хотя бы одно непрочитанное уведомление (для красной/синей точки в шапке).
  bool get hasUnread => unreadCount > 0;

  /// Уведомления секции «NEW».
  List<NotificationItem> get newItems => items
      .where((item) => item.section == NotificationSection.newSection)
      .toList();

  /// Уведомления секции «EARLIER».
  List<NotificationItem> get earlierItems => items
      .where((item) => item.section == NotificationSection.earlierSection)
      .toList();

  /// Создание копии состояния с измененными полями (паттерн Immutable State).
  NotificationsState copyWith({
    List<NotificationItem>? items,
    bool? isLoading,
  }) {
    return NotificationsState(
      items: items ?? this.items,
      isLoading: isLoading ?? this.isLoading,
    );
  }
}
