import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_sizes.dart';
import '../../core/constants/app_text_styles.dart';
import '../../logic/impact/impact_cubit.dart';
import '../../logic/impact/impact_state.dart';
import 'widgets/active_order_card.dart';
import 'widgets/history_card.dart';
import 'widgets/impact_header.dart';
import 'widgets/impact_summary_card.dart';
import '../profile/history_detail_screen.dart';

/// Экран «My Impact» со скриншота 2.
///
/// Содержит:
/// - Шапку "My Impact" и подзаголовок "Every kit you sent, in one place".
/// - Крупную сводную карточку личного влияния (23 человека, 12,450 сом, 6 наборов, 5 видео).
/// - Секцию «Active orders» с 4-сегментными трекерами статуса и переходом к WhatsApp/видео.
/// - Секцию «History» со списком доставленных ранее наборов.
///
/// Управляется через [ImpactCubit], поддерживая реактивное обновление счетчиков,
/// подтверждение заказов и связь с вкладкой Global Feed.
class MyImpactScreen extends StatelessWidget {
  const MyImpactScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // 1. Шапка
              const ImpactHeader(),

              // 2. Сводная карточка личного вклада со статистикой
              const ImpactSummaryCard(),

              const SizedBox(height: AppSizes.p12),

              // 3. Секция «Active orders»
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: AppSizes.p16),
                child: Text(
                  'Active orders',
                  style: AppTextStyles.h2.copyWith(
                    fontSize: 18.0,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              const SizedBox(height: AppSizes.p12),

              // Список активных заказов
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: AppSizes.p16),
                child: BlocBuilder<ImpactCubit, ImpactState>(
                  builder: (context, state) {
                    final orders = state.activeOrders;

                    if (orders.isEmpty) {
                      return Padding(
                        padding: const EdgeInsets.symmetric(vertical: 20.0),
                        child: Text(
                          'No active orders right now',
                          style: AppTextStyles.bodySoft,
                        ),
                      );
                    }

                    return ListView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: orders.length,
                      itemBuilder: (context, index) {
                        return ActiveOrderCard(order: orders[index]);
                      },
                    );
                  },
                ),
              ),

              const SizedBox(height: AppSizes.p16),

              // 4. Секция «History»
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: AppSizes.p16),
                child: Text(
                  'History',
                  style: AppTextStyles.h2.copyWith(
                    fontSize: 18.0,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              const SizedBox(height: AppSizes.p12),

              // Список выполненных заказов
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: AppSizes.p16),
                child: BlocBuilder<ImpactCubit, ImpactState>(
                  builder: (context, state) {
                    final history = state.history;

                    return ListView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: history.length,
                      itemBuilder: (context, index) {
                        final item = history[index];
                        return HistoryCard(
                          item: item,
                          onTap: () => Navigator.of(context).push(
                            MaterialPageRoute<void>(
                              builder: (_) => HistoryDetailScreen(item: item),
                            ),
                          ),
                        );
                      },
                    );
                  },
                ),
              ),

              // Отступ снизу для комфортного скролла
              const SizedBox(height: 80.0),
            ],
          ),
        ),
      ),
    );
  }
}
