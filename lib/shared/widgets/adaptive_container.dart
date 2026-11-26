import 'package:flutter/material.dart';

/// Виджет для адаптивного центрирования и ограничения максимальной ширины контента.
///
/// На мобильных экранах (ширина < [maxWidth]) контент естественно занимает доступную ширину.
/// На экранах ноутбуков, планшетов и десктоп-браузеров контент аккуратно центрируется
/// и не растягивается сверх меры, сохраняя выверенные пропорции карточек, шрифтов и кнопок.
class AdaptiveContainer extends StatelessWidget {
  /// Дочерний контент экрана.
  final Widget child;

  /// Максимальная допустимая ширина контента (по умолчанию 1040.0 для списков и дашбордов).
  final double maxWidth;

  /// Внутренние отступы контейнера.
  final EdgeInsetsGeometry padding;

  /// Выравнивание внутри родительского пространства (по умолчанию сверху по центру).
  final AlignmentGeometry alignment;

  /// Фактор высоты для [Align].
  ///
  /// По умолчанию `null` (занимает доступную высоту, например в [Scaffold.body]).
  /// Для [Scaffold.bottomNavigationBar] используется `1.0` (через [AdaptiveContainer.bottomBar]),
  /// чтобы панель не растягивалась на весь экран по высоте.
  final double? heightFactor;

  const AdaptiveContainer({
    super.key,
    required this.child,
    this.maxWidth = 1040.0,
    this.padding = EdgeInsets.zero,
    this.alignment = Alignment.topCenter,
    this.heightFactor,
  });

  /// Специальный конструктор для нижних панелей (bottomNavigationBar),
  /// предотвращающий растягивание панели по вертикали на весь экран.
  const AdaptiveContainer.bottomBar({
    super.key,
    required this.child,
    this.maxWidth = 1040.0,
    this.padding = EdgeInsets.zero,
    this.alignment = Alignment.bottomCenter,
  }) : heightFactor = 1.0;

  /// Флаг широкого экрана (планшеты, ноутбуки, десктоп).
  static bool isWide(BuildContext context) =>
      MediaQuery.sizeOf(context).width >= 768.0;

  /// Флаг десктопного экрана (ноутбуки и мониторы от 1024px).
  static bool isDesktop(BuildContext context) =>
      MediaQuery.sizeOf(context).width >= 1024.0;

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: alignment,
      heightFactor: heightFactor,
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: maxWidth),
        child: Padding(
          padding: padding,
          child: child,
        ),
      ),
    );
  }
}
