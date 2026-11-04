import '../../data/mock_data.dart';
import '../../models/active_order_item.dart';
import '../../models/impact_history_item.dart';
import '../../models/impact_stats.dart';

/// Состояние раздела My Impact (State Management: BLoC / Cubit).
///
/// Управляет сводными показателями благотворительности, активными заказами
/// и архивом доставленных наборов помощи.
class ImpactState {
  /// Сводные метрики пользователя (помогли людям, сумма, наборы, видео).
  final ImpactStats stats;

  /// Список активных заказов со статусами доставки.
  final List<ActiveOrderItem> activeOrders;

  /// Архив выполненных заказов.
  final List<ImpactHistoryItem> history;

  const ImpactState({
    this.stats = MockData.impactStats,
    this.activeOrders = MockData.activeOrders,
    this.history = MockData.impactHistory,
  });

  ImpactState copyWith({
    ImpactStats? stats,
    List<ActiveOrderItem>? activeOrders,
    List<ImpactHistoryItem>? history,
  }) {
    return ImpactState(
      stats: stats ?? this.stats,
      activeOrders: activeOrders ?? this.activeOrders,
      history: history ?? this.history,
    );
  }
}
