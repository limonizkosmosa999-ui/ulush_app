import 'package:flutter/material.dart';

/// Цветовая палитра дизайн-системы приложения Ulush.
///
/// Все цвета строго соответствуют утвержденной стилистике:
/// теплые оттенки, один зелёный акцент и глубокий кофейный цвет текста.
abstract final class AppColors {
  /// Теплый кремовый фон экранов (#FDFBF7).
  static const Color background = Color(0xFFFDFBF7);

  /// Цвет контейнеров и подложек карточек (#F5EFE6).
  static const Color card = Color(0xFFF5EFE6);

  /// Бледно-зелёная подложка для выделенных карточек и непрочитанного (#EAF2EC).
  static const Color greenTint = Color(0xFFEAF2EC);

  /// Глубокий кофейно-черный цвет для основного текста и главных иконок (#3D3231).
  static const Color ink = Color(0xFF3D3231);

  /// Мягкий приглушенный цвет для второстепенного текста и подсказок (#6B5B58).
  static const Color inkSoft = Color(0xFF6B5B58);

  /// Тонкие разделители, обводки и фоновый трек полосы прогресса (#E8DFD1).
  static const Color line = Color(0xFFE8DFD1);

  /// Благородный зеленый цвет для главных кнопок действия и шкалы прогресса (#1F7C54).
  static const Color green = Color(0xFF1F7C54);

  /// Чистый белый цвет для текста на зеленом фоне и плашек (#FFFFFF).
  static const Color white = Color(0xFFFFFFFF);


  /// Линии квитанции-чека (#D6CBC3).
  static const Color receiptLine = Color(0xFFD6CBC3);
}
