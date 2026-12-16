import 'package:downloadak3alaya/core/formatters/formatters.dart';
import 'package:downloadak3alaya/features/catalog/domain/category_summary.dart';
import 'package:downloadak3alaya/features/orders/domain/order_model.dart';
import 'package:downloadak3alaya/features/orders/presentation/providers/order_items_provider.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

/// The size of the order and what it cost when it was placed.
class OrderPaymentDetails extends ConsumerWidget {
  const OrderPaymentDetails({super.key, required this.order});

  final OrderModel order;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final summary = ref.watch(orderCategorySummaryProvider(order.id)).value;

    return Column(
      children: [
        _Row(
          'orders.total_size'.tr(),
          summary == null ? '...' : formatSize(summary.totalSize),
        ),
        _Row(
          'admin.total_items'.tr(),
          summary == null ? '...' : '${summary.itemCount}',
        ),
        const Divider(height: 16),
        _Row('cart.subtotal'.tr(), formatEgp(order.subtotal, decimals: 2)),
        if (order.discount > 0)
          _Row(
            'cart.discount'.tr(
              args: [order.discountPercent.toStringAsFixed(0)],
            ),
            '-${formatEgp(order.discount, decimals: 2)}',
            valueColor: Colors.orange,
          ),
        const Divider(height: 16),
        _Row(
          'order.total'.tr(),
          formatEgp(order.total, decimals: 2),
          valueColor: Colors.green,
          isTotal: true,
        ),
      ],
    );
  }
}

class _Row extends StatelessWidget {
  const _Row(this.label, this.value, {this.valueColor, this.isTotal = false});

  final String label;
  final String value;
  final Color? valueColor;
  final bool isTotal;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: TextStyle(
              color: Colors.grey[700],
              fontWeight: isTotal ? FontWeight.w600 : FontWeight.normal,
            ),
          ),
          Text(
            value,
            style: TextStyle(
              fontWeight: isTotal ? FontWeight.bold : FontWeight.w600,
              color: valueColor,
            ),
          ),
        ],
      ),
    );
  }
}
