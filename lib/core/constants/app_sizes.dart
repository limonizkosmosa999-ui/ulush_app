/// Константы отступов, радиусов скруглений и размеров элементов.
///
/// Использование этих констант гарантирует визуальную согласованность
/// и исключает «магические числа» из UI-кода.
abstract final class AppSizes {
  // --- Радиусы скруглений (BorderRadius) ---
  /// Радиус скругления стандартных карточек и модальных окон (18.0).
  static const double cardRadius = 18.0;

  /// Радиус скругления интерактивных чипов, кнопок-пилюль и бейджей (999.0).
  static const double pillRadius = 999.0;

  /// Радиус для небольших внутренних элементов (10.0).
  static const double smallRadius = 10.0;

  // --- Отступы (Padding & Margin) ---
  /// Микро-отступ (2.0 px).
  static const double p2 = 2.0;

  /// Очень маленький отступ (4.0 px).
  static const double p4 = 4.0;

  /// Тонкий отступ (6.0 px).
  static const double p6 = 6.0;

  /// Маленький отступ (8.0 px).
  static const double p8 = 8.0;

  /// Компактный отступ (10.0 px).
  static const double p10 = 10.0;

  /// Промежуточный отступ (12.0 px).
  static const double p12 = 12.0;

  /// Средний отступ (14.0 px).
  static const double p14 = 14.0;

  /// Стандартный отступ контента (16.0 px).
  static const double p16 = 16.0;

  /// Увеличенный отступ блоков (20.0 px).
  static const double p20 = 20.0;

  /// Большой отступ между секциями (24.0 px).
  static const double p24 = 24.0;

  /// Крупный отступ (32.0 px).
  static const double p32 = 32.0;

  // --- Размеры иконок ---
  /// Маленькая иконка (14.0 px).
  static const double iconSmall = 14.0;

  /// Стандартная иконка для чипов и кнопок (18.0 px).
  static const double iconMedium = 18.0;

  /// Обычная иконка навигации и действий (24.0 px).
  static const double iconLarge = 24.0;

  /// Крупная иконка (28.0 px).
  static const double iconXLarge = 28.0;
}
