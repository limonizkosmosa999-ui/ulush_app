/// Модель элемента истории завершенных доставок.
class ImpactHistoryItem {
  final String id;
  final String title;
  final String dateAndStatus;
  final String priceText;
  final String imagePath;
  final String description;
  final String recipient;

  const ImpactHistoryItem({
    required this.id,
    required this.title,
    required this.dateAndStatus,
    required this.priceText,
    required this.imagePath,
    required this.description,
    required this.recipient,
  });
}
