import 'package:flutter_bloc/flutter_bloc.dart';
import '../../models/active_order_item.dart';
import 'impact_state.dart';

/// Cubit управления состоянием личного вклада (State Management: BLoC / Cubit).
///
/// Отвечает за:
/// 1. Реактивное обновление счетчиков (видео просмотрено, наборов доставлено).
/// 2. Продвижение статусов активных заказов (In WhatsApp -> Delivered).
/// 3. Отображение истории и статусов предыдущих наборов помощи.
class ImpactCubit extends Cubit<ImpactState> {
  ImpactCubit() : super(const ImpactState());

  /// Зафиксировать просмотр видео-отчета (увеличивает счетчик видео на 1).
  void recordVideoWatched(String? orderId) {
    final updatedStats = state.stats.copyWith(
      videosWatched: state.stats.videosWatched + 1,
    );
    emit(state.copyWith(stats: updatedStats));
  }

  /// Симуляция продвижения статуса заказа (например, подтверждение в WhatsApp -> доставка).
  void advanceOrderStatus(String orderId) {
    final updatedOrders = state.activeOrders.map((order) {
      if (order.id != orderId) return order;

      if (!order.isDelivered) {
        // Переводим в доставленный статус
        return order.copyWith(
          completedSteps: 4,
          isDelivered: true,
          statusText: 'Delivered',
          actionType: OrderActionType.watchVideo,
        );
      }
      return order;
    }).toList();

    // Если заказ перешел в Delivered, увеличиваем счетчик доставленных наборов
    final updatedStats = state.stats.copyWith(
      kitsDelivered: state.stats.kitsDelivered + 1,
      peopleHelped: state.stats.peopleHelped + 4,
    );

    emit(state.copyWith(
      activeOrders: updatedOrders,
      stats: updatedStats,
    ));
  }
}
