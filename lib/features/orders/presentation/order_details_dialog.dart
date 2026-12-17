import 'package:downloadak3alaya/core/formatters/dates.dart';
import 'package:downloadak3alaya/core/widgets/app_toast.dart';
import 'package:downloadak3alaya/core/widgets/loading_icon.dart';
import 'package:downloadak3alaya/core/widgets/run_action.dart';
import 'package:downloadak3alaya/features/cart/presentation/providers/cart_provider.dart';
import 'package:downloadak3alaya/features/catalog/presentation/widgets/category_size_tags.dart';
import 'package:downloadak3alaya/features/orders/domain/order_model.dart';
import 'package:downloadak3alaya/features/orders/presentation/providers/order_items_provider.dart';
import 'package:downloadak3alaya/features/orders/presentation/widgets/order_client_info.dart';
import 'package:downloadak3alaya/features/orders/presentation/widgets/order_payment_details.dart';
import 'package:downloadak3alaya/features/orders/presentation/widgets/order_status_style.dart';
import 'package:downloadak3alaya/features/profile/presentation/providers/profile_provider.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

/// One order. Clients can order it again, admins can change its status.
class OrderDetailsDialog extends ConsumerStatefulWidget {
  const OrderDetailsDialog({
    super.key,
    required this.order,
    this.onStatusChange,
  });

  final OrderModel order;

  /// Saves the new status and returns whether that worked. Only given to
  /// admins, who also see the client.
  final Future<bool> Function(OrderStatus from, OrderStatus to)? onStatusChange;

  @override
  ConsumerState<OrderDetailsDialog> createState() => _OrderDetailsDialogState();
}

class _OrderDetailsDialogState extends ConsumerState<OrderDetailsDialog> {
  late OrderStatus _status = widget.order.status;
  bool _isBusy = false;

  bool get _isAdmin => widget.onStatusChange != null;

  Future<void> _changeStatus(OrderStatus status) async {
    setState(() => _isBusy = true);
    final saved = await widget.onStatusChange!(_status, status);
    if (!mounted) return;
    setState(() {
      if (saved) _status = status;
      _isBusy = false;
    });
  }

  Future<void> _reorder() async {
    final itemIds = widget.order.itemIds;
    final missing = widget.order.itemCount - itemIds.length;
    if (itemIds.isEmpty) {
      AppToast.error('orders.reorder_unavailable'.tr());
      return;
    }

    setState(() => _isBusy = true);
    final added = await runAction(
      () => ref.read(cartProvider.notifier).addItems(itemIds),
      errorTitle: 'orders.reorder_failed'.tr(),
    );
    if (added) {
      AppToast.success(
        missing == 0
            ? 'orders.reorder_success'.tr(args: ['${itemIds.length}'])
            : 'orders.reorder_partial'.tr(
                args: ['${itemIds.length}', '$missing'],
              ),
      );
    }
    if (mounted) setState(() => _isBusy = false);
  }

  void _refresh() {
    ref.invalidate(orderCategorySummaryProvider(widget.order.id));
    ref.invalidate(profileByIdProvider(widget.order.clientId));
  }

  @override
  Widget build(BuildContext context) {
    final order = widget.order;
    final primaryColor = Theme.of(context).primaryColor;

    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 500, maxHeight: 640),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _Header(
              order: order,
              status: _status,
              onRefresh: _isAdmin ? _refresh : null,
            ),
            Flexible(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    if (_isAdmin) ...[
                      OrderClientInfo(clientId: order.clientId),
                      const SizedBox(height: 16),
                      CategorySizeTags(
                        summary:
                            ref
                                .watch(orderCategorySummaryProvider(order.id))
                                .value ??
                            const [],
                      ),
                      const SizedBox(height: 20),
                    ],
                    ElevatedButton.icon(
                      onPressed: () => context.pushNamed(
                        'order_items',
                        pathParameters: {'orderId': '${order.id}'},
                      ),
                      icon: const Icon(Icons.grid_view_rounded, size: 20),
                      label: Text('orders.view_details'.tr()),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.white.withValues(alpha: 0.6),
                        foregroundColor: primaryColor,
                        elevation: 0,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                          side: BorderSide(
                            color: primaryColor.withValues(alpha: 0.2),
                          ),
                        ),
                      ),
                    ),
                    const Divider(height: 32),
                    OrderPaymentDetails(order: order),
                  ],
                ),
              ),
            ),
            Container(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
              decoration: BoxDecoration(
                border: Border(top: BorderSide(color: Colors.grey[300]!)),
              ),
              child: _isBusy
                  ? const LoadingIcon()
                  : _isAdmin
                  ? _AdminActions(status: _status, onSelected: _changeStatus)
                  : _ClientActions(onReorder: _reorder),
            ),
          ],
        ),
      ),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({required this.order, required this.status, this.onRefresh});

  final OrderModel order;
  final OrderStatus status;
  final VoidCallback? onRefresh;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Theme.of(context).primaryColor.withValues(alpha: 0.1),
        borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'orders.order_number'.tr(args: ['${order.id}']),
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 20,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  context.formatDateTime(order.createdAt),
                  style: TextStyle(color: Colors.grey[600], fontSize: 13),
                ),
              ],
            ),
          ),
          if (onRefresh != null) ...[
            IconButton(
              icon: const Icon(Icons.refresh_rounded, size: 20),
              tooltip: 'admin.refresh'.tr(),
              onPressed: onRefresh,
              padding: EdgeInsets.zero,
              constraints: const BoxConstraints(),
            ),
            const SizedBox(width: 8),
          ],
          OrderStatusBadge(status: status),
        ],
      ),
    );
  }
}

class _ClientActions extends StatelessWidget {
  const _ClientActions({required this.onReorder});

  final VoidCallback onReorder;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: ElevatedButton.icon(
            onPressed: onReorder,
            icon: const Icon(Icons.shopping_cart_outlined),
            label: Text('orders.reorder'.tr()),
            style: ElevatedButton.styleFrom(
              backgroundColor: Theme.of(context).primaryColor,
              foregroundColor: Colors.white,
              elevation: 0,
              padding: const EdgeInsets.symmetric(vertical: 12),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
          ),
        ),
        const SizedBox(width: 12),
        TextButton(
          onPressed: () => context.pop(),
          child: Text('orders.close'.tr()),
        ),
      ],
    );
  }
}

class _AdminActions extends StatelessWidget {
  const _AdminActions({required this.status, required this.onSelected});

  final OrderStatus status;
  final ValueChanged<OrderStatus> onSelected;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          'orders.change_status'.tr(),
          style: const TextStyle(
            fontSize: 10,
            fontWeight: FontWeight.bold,
            color: Colors.grey,
            letterSpacing: 1.2,
          ),
        ),
        const SizedBox(height: 8),
        Row(
          spacing: 8,
          children: [
            for (final option in status.next)
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () => onSelected(option),
                  icon: Icon(option.icon, size: 16),
                  label: Text(
                    switch (option) {
                      OrderStatus.pending => 'orders.mark_pending',
                      OrderStatus.completed => 'orders.complete',
                      OrderStatus.cancelled => 'orders.cancel',
                    }.tr(),
                    style: const TextStyle(fontSize: 12),
                  ),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: option.color,
                    side: BorderSide(
                      color: option.color.withValues(alpha: 0.6),
                    ),
                    padding: const EdgeInsets.symmetric(
                      vertical: 10,
                      horizontal: 8,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                ),
              ),
          ],
        ),
        const SizedBox(height: 8),
        TextButton(
          onPressed: () => context.pop(),
          child: Text('orders.close'.tr()),
        ),
      ],
    );
  }
}
