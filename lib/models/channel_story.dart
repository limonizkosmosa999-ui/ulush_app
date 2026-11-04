/// Модель сторис-канала на экране Global Feed.
class ChannelStory {
  /// Уникальный идентификатор канала/истории.
  final String id;

  /// Отображаемое название (например, "Home №2", "Gulsara").
  final String title;

  /// Путь к ассету аватара.
  final String imagePath;

  /// Наличие новой/непросмотренной истории (зеленая обводка).
  final bool hasUnseenStory;

  const ChannelStory({
    required this.id,
    required this.title,
    required this.imagePath,
    this.hasUnseenStory = true,
  });
}
