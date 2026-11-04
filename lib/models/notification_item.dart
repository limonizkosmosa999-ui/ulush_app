/// Секция списка уведомлений.
enum NotificationSection {
  /// Новые уведомления за сегодня (NEW).
  newSection,

  /// Более ранние уведомления (EARLIER).
  earlierSection,
}

/// Модель элемента списка уведомлений.
class NotificationItem {
  /// Идентификатор уведомления.
  final String id;

  /// Заголовок события.
  final String title;

  /// Подпись с автором/проектом и временем.
  final String subtitle;

  /// Путь к изображению события.
  final String imagePath;

  /// Статус непрочитанности (отображает синюю точку).
  final bool isUnread;

  /// Выделенное состояние на подложке baby-blue (#E0F2FE).
  final bool isHighlighted;

  /// Стиль карточки секции EARLIER (белый фон с тонкой обводкой).
  final bool isEarlierStyle;

  /// Наличие кнопки просмотра видеоотчета.
  final bool hasVideoAction;

  /// Текст кнопки действия (по умолчанию "Watch video").
  final String videoActionText;

  /// Принадлежность к секции (NEW или EARLIER).
  final NotificationSection section;

  const NotificationItem({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.imagePath,
    this.isUnread = false,
    this.isHighlighted = false,
    this.isEarlierStyle = false,
    this.hasVideoAction = false,
    this.videoActionText = 'Watch video',
    required this.section,
  });
}
