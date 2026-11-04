/// Модель категории-фильтра для готовых наборов.
class CategoryItem {
  /// Идентификатор категории.
  final String id;

  /// Название категории (например, "Food", "Stationery" или "Toys").
  final String title;

  const CategoryItem({
    required this.id,
    required this.title,
  });
}
