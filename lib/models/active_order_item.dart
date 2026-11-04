/// Тип действия для активного заказа.
enum OrderActionType {
  /// Переход в WhatsApp-чат с координатором.
  inWhatsApp,

  /// Просмотр готового видео-отчета доставки.
  watchVideo,
}

/// Модель активного заказа в секции «Active orders».
class ActiveOrderItem {
  final String id;
  final String title;
  final String subtitle;
  final String imagePath;
  final int completedSteps;
  final int totalSteps;
  final bool isDelivered;
  final String statusText;
  final OrderActionType actionType;
  final String? linkedVideoId;

  const ActiveOrderItem({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.imagePath,
    required this.completedSteps,
    this.totalSteps = 4,
    required this.isDelivered,
    required this.statusText,
    required this.actionType,
    this.linkedVideoId,
  });

  ActiveOrderItem copyWith({
    String? id,
    String? title,
    String? subtitle,
    String? imagePath,
    int? completedSteps,
    int? totalSteps,
    bool? isDelivered,
    String? statusText,
    OrderActionType? actionType,
    String? linkedVideoId,
  }) {
    return ActiveOrderItem(
      id: id ?? this.id,
      title: title ?? this.title,
      subtitle: subtitle ?? this.subtitle,
      imagePath: imagePath ?? this.imagePath,
      completedSteps: completedSteps ?? this.completedSteps,
      totalSteps: totalSteps ?? this.totalSteps,
      isDelivered: isDelivered ?? this.isDelivered,
      statusText: statusText ?? this.statusText,
      actionType: actionType ?? this.actionType,
      linkedVideoId: linkedVideoId ?? this.linkedVideoId,
    );
  }
}
