import 'package:downloadak3alaya/core/formatters/formatters.dart';
import 'package:downloadak3alaya/core/theme/app_colors.dart';
import 'package:downloadak3alaya/core/theme/app_palette.dart';
import 'package:downloadak3alaya/core/theme/app_text_styles.dart';
import 'package:downloadak3alaya/core/widgets/empty_state.dart';
import 'package:downloadak3alaya/core/widgets/error_icon.dart';
import 'package:downloadak3alaya/core/widgets/loading_icon.dart';
import 'package:downloadak3alaya/core/widgets/page_header.dart';
import 'package:downloadak3alaya/features/cart/presentation/floating_cart_button.dart';
import 'package:downloadak3alaya/features/orders/domain/order_model.dart';
import 'package:downloadak3alaya/features/orders/presentation/order_details_dialog.dart';
import 'package:downloadak3alaya/features/orders/presentation/providers/orders_provider.dart';
import 'package:downloadak3alaya/features/orders/presentation/widgets/order_status_style.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

class OrdersHistoryScreen extends ConsumerWidget {
  const OrdersHistoryScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final ordersAsync = ref.watch(ordersProvider);
    final palette = context.palette;

    return Scaffold(
      backgroundColor: palette.background,
      floatingActionButton: const FloatingCartButton(),
      body: CustomScrollView(
        slivers: [
          SliverPadding(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
            sliver: SliverToBoxAdapter(
              child: PageHeader(
                title: 'orders.history_title'.tr(),
                onBack: () => context.go('/home'),
              ),
            ),
          ),
          ordersAsync.when(
            data: (orders) {
              if (orders.isEmpty) {
                return SliverFillRemaining(
                  hasScrollBody: false,
                  child: EmptyState(
                    icon: Icons.history_rounded,
                    title: 'orders.no_history'.tr(),
                  ),
                );
              }
              return SliverPadding(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                sliver: SliverList(
                  delegate: SliverChildBuilderDelegate((context, index) {
                    return _OrderCompactTile(
                      order: orders[index],
                      onTap: () => _showOrderDetails(context, orders[index]),
                    );
                  }, childCount: orders.length),
                ),
              );
            },
            loading: () => const SliverToBoxAdapter(child: LoadingIcon()),
            error: (error, _) => const SliverToBoxAdapter(child: ErrorIcon()),
          ),
          const SliverToBoxAdapter(child: SizedBox(height: 32)),
        ],
      ),
    );
  }

  void _showOrderDetails(BuildContext context, OrderModel order) {
    showDialog(
      context: context,
      builder: (_) => OrderDetailsDialog(order: order),
    );
  }
}

class _OrderCompactTile extends StatelessWidget {
  final OrderModel order;
  final VoidCallback onTap;

  const _OrderCompactTile({required this.order, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final dateFormat = DateFormat('MMM dd, yyyy');
    final timeFormat = DateFormat('HH:mm');

    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      decoration: BoxDecoration(
        color: palette.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: palette.border),
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(12),
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Row(
              children: [
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: order.status.color.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(
                    order.status.icon,
                    color: order.status.color,
                    size: 20,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Text(
                            'orders.order_number'.tr(
                              args: [order.id.toString()],
                            ),
                            style: AppTextStyles.bodyLarge.copyWith(
                              color: palette.textPrimary,
                              fontWeight: FontWeight.w600,
                              fontSize: 15,
                            ),
                          ),
                          const Spacer(),
                          Text(
                            formatEgp(order.total),
                            style: AppTextStyles.bodyLarge.copyWith(
                              color: AppColors.primary,
                              fontWeight: FontWeight.bold,
                              fontSize: 15,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          Text(
                            '${dateFormat.format(order.createdAt)}  ·  ${timeFormat.format(order.createdAt)}',
                            style: AppTextStyles.bodySmall.copyWith(
                              color: palette.textSecondary,
                            ),
                          ),
                          const Spacer(),
                          Text(
                            'orders.items_count'.tr(
                              args: [order.itemIds.length.toString()],
                            ),
                            style: AppTextStyles.bodySmall.copyWith(
                              color: palette.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                Icon(
                  Icons.chevron_right_rounded,
                  color: palette.textSecondary.withValues(alpha: 0.5),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
