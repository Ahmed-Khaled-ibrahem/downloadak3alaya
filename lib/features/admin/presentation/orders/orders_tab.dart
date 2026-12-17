import 'package:downloadak3alaya/core/formatters/dates.dart';
import 'package:downloadak3alaya/core/formatters/formatters.dart';
import 'package:downloadak3alaya/core/theme/app_colors.dart';
import 'package:downloadak3alaya/core/widgets/app_toast.dart';
import 'package:downloadak3alaya/core/widgets/loading_icon.dart';
import 'package:downloadak3alaya/core/widgets/pagination_bar.dart';
import 'package:downloadak3alaya/core/widgets/run_action.dart';
import 'package:downloadak3alaya/features/admin/domain/order_number.dart';
import 'package:downloadak3alaya/features/admin/presentation/orders/status_change_dialog.dart';
import 'package:downloadak3alaya/features/admin/presentation/providers/admin_orders_provider.dart';
import 'package:downloadak3alaya/features/admin/presentation/providers/earnings_provider.dart';
import 'package:downloadak3alaya/features/catalog/presentation/providers/category_page_notifier.dart';
import 'package:downloadak3alaya/features/orders/data/orders_repository.dart';
import 'package:downloadak3alaya/features/orders/domain/order_model.dart';
import 'package:downloadak3alaya/features/orders/presentation/order_details_dialog.dart';
import 'package:downloadak3alaya/features/orders/presentation/widgets/order_status_style.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

class OrdersTab extends ConsumerStatefulWidget {
  const OrdersTab({super.key});

  @override
  ConsumerState<OrdersTab> createState() => _OrdersTabState();
}

class _OrdersTabState extends ConsumerState<OrdersTab> {
  late final _searchCtrl = TextEditingController(
    text: ref.read(adminOrderFilterProvider).orderId?.toString(),
  );

  /// Shown below the search field.
  String? _searchError;

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final filter = ref.watch(adminOrderFilterProvider);
    final ordersAsync = ref.watch(adminOrdersProvider);

    return Column(
      children: [
        _buildFilters(filter),
        Expanded(
          child: ordersAsync.when(
            data: _buildOrders,
            loading: () => const LoadingIcon(),
            error: (_, _) => Center(
              child: Text(
                'common.error'.tr(args: ['']),
                style: const TextStyle(color: AppColors.error),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildOrders(OrderPage result) {
    final orders = result.orders;
    if (orders.isEmpty) return _buildEmptyState();

    return ListView.builder(
      // Another page starts at the top.
      key: ValueKey(result.page),
      padding: const EdgeInsets.all(16),
      itemCount: orders.length + 1,
      itemBuilder: (context, index) {
        if (index == orders.length) return _buildPages(result);
        final order = orders[index];
        return _OrderCard(
          order: order,
          onTap: () => _showOrderDetails(order),
          onStatusChange: (status) =>
              _updateStatus(order, order.status, status),
        );
      },
    );
  }

  Widget _buildPages(OrderPage result) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Column(
        children: [
          Text(
            'admin.orders_total'.tr(args: ['${result.totalCount}']),
            style: const TextStyle(
              color: AppColors.darkTextSecondary,
              fontSize: 12,
            ),
          ),
          const SizedBox(height: 8),
          PaginationBar(
            currentPage: result.page,
            totalPages: pageCount(result.totalCount, adminOrdersPageSize),
            showPageNumbers: true,
            onPageSelected: ref.read(adminOrderFilterProvider.notifier).setPage,
          ),
        ],
      ),
    );
  }

  void _search(String text) {
    final orderId = parseOrderNumber(text);
    final isInvalid = orderId == null && text.trim().isNotEmpty;
    setState(
      () => _searchError = isInvalid ? 'admin.order_number_only'.tr() : null,
    );
    if (isInvalid) return;
    ref.read(adminOrderFilterProvider.notifier).setOrderId(orderId);
  }

  Widget _buildFilters(AdminOrderFilter filter) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: const BoxDecoration(
        color: AppColors.darkSurface,
        border: Border(
          bottom: BorderSide(color: AppColors.darkBorder, width: 0.5),
        ),
      ),
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _searchCtrl,
                  style: const TextStyle(color: AppColors.darkTextPrimary),
                  decoration: InputDecoration(
                    hintText: 'admin.search_order'.tr(),
                    errorText: _searchError,
                    hintStyle: const TextStyle(
                      color: AppColors.darkTextDisabled,
                    ),
                    prefixIcon: const Icon(
                      Icons.search,
                      color: AppColors.darkTextSecondary,
                    ),
                    filled: true,
                    fillColor: AppColors.darkSurfaceRaised,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                      borderSide: BorderSide.none,
                    ),
                    contentPadding: const EdgeInsets.symmetric(horizontal: 16),
                  ),
                  onSubmitted: _search,
                ),
              ),
              const SizedBox(width: 12),
              _buildDatePicker(),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              _buildTabButton(
                label: 'admin.pending'.tr(),
                isSelected: !filter.showArchived,
                onTap: () => ref
                    .read(adminOrderFilterProvider.notifier)
                    .toggleArchived(false),
              ),
              const SizedBox(width: 8),
              _buildTabButton(
                label: 'admin.archived'.tr(),
                isSelected: filter.showArchived,
                onTap: () => ref
                    .read(adminOrderFilterProvider.notifier)
                    .toggleArchived(true),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildDatePicker() {
    final filter = ref.watch(adminOrderFilterProvider);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: AppColors.darkSurfaceRaised,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          IconButton(
            icon: const Icon(
              Icons.calendar_today,
              size: 16,
              color: AppColors.darkTextSecondary,
            ),
            tooltip: 'admin.pick_date'.tr(),
            onPressed: () async {
              final date = await showDatePicker(
                context: context,
                initialDate: filter.date ?? DateTime.now(),
                firstDate: DateTime(2020),
                lastDate: DateTime.now(),
                builder: (context, child) {
                  return Theme(
                    data: Theme.of(context).copyWith(
                      colorScheme: const ColorScheme.dark(
                        primary: AppColors.primary,
                        onPrimary: Colors.white,
                        surface: AppColors.darkSurface,
                        onSurface: AppColors.darkTextPrimary,
                      ),
                    ),
                    child: child!,
                  );
                },
              );
              if (date != null) {
                ref.read(adminOrderFilterProvider.notifier).setDate(date);
              }
            },
            constraints: const BoxConstraints(),
            padding: const EdgeInsets.all(8),
          ),
          if (filter.date != null) ...[
            Text(
              context.formatDay(filter.date!),
              style: const TextStyle(
                color: AppColors.darkTextPrimary,
                fontSize: 13,
              ),
            ),
            IconButton(
              icon: const Icon(
                Icons.close,
                size: 14,
                color: AppColors.darkTextDisabled,
              ),
              tooltip: 'admin.clear_date'.tr(),
              onPressed: () {
                ref.read(adminOrderFilterProvider.notifier).setDate(null);
              },
              constraints: const BoxConstraints(),
              padding: const EdgeInsets.all(8),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildTabButton({
    required String label,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    return Expanded(
      child: InkWell(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 10),
          decoration: BoxDecoration(
            color: isSelected
                ? AppColors.primary.withValues(alpha: 0.1)
                : Colors.transparent,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(
              color: isSelected ? AppColors.primary : AppColors.darkBorder,
            ),
          ),
          alignment: Alignment.center,
          child: Text(
            label,
            style: TextStyle(
              color: isSelected
                  ? AppColors.primary
                  : AppColors.darkTextSecondary,
              fontWeight: FontWeight.bold,
              fontSize: 12,
              letterSpacing: 1,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.shopping_bag_outlined,
            size: 64,
            color: AppColors.darkTextDisabled.withValues(alpha: 0.5),
          ),
          const SizedBox(height: 16),
          Text(
            'admin.no_orders'.tr(),
            style: const TextStyle(
              color: AppColors.darkTextSecondary,
              fontSize: 16,
            ),
          ),
        ],
      ),
    );
  }

  void _showOrderDetails(OrderModel order) {
    showDialog(
      context: context,
      builder: (context) => OrderDetailsDialog(
        order: order,
        onStatusChange: (from, to) => _updateStatus(order, from, to),
      ),
    );
  }

  /// Asks first. Returns whether the status was changed.
  Future<bool> _updateStatus(
    OrderModel order,
    OrderStatus from,
    OrderStatus to,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (_) => StatusChangeDialog(order: order, from: from, to: to),
    );
    if (confirmed != true || !mounted) return false;

    final saved = await runAction(
      () => ref
          .read(ordersRepositoryProvider)
          .updateStatus(order.id, from: from, to: to),
      errorTitle: 'admin.failed_update_status'.tr(),
    );
    if (!mounted) return saved;
    // After a failure too: the list may be out of date.
    ref.invalidate(adminOrdersProvider);
    if (saved) {
      ref.invalidate(earningsProvider);
      AppToast.info(
        'admin.order_status_updated'.tr(args: ['${order.id}', to.label]),
      );
    }
    return saved;
  }
}

class _OrderCard extends StatelessWidget {
  final OrderModel order;
  final VoidCallback onTap;
  final ValueChanged<OrderStatus> onStatusChange;

  const _OrderCard({
    required this.order,
    required this.onTap,
    required this.onStatusChange,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      color: AppColors.darkSurface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: const BorderSide(color: AppColors.darkBorder, width: 0.5),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'orders.order_number'.tr(args: [order.id.toString()]),
                    style: const TextStyle(
                      color: AppColors.darkTextPrimary,
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),
                  OrderStatusBadge(status: order.status),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                'admin.client'.tr(
                  args: ['${order.clientId.substring(0, 8)}...'],
                ),
                style: const TextStyle(
                  color: AppColors.darkTextSecondary,
                  fontSize: 13,
                ),
              ),
              const SizedBox(height: 4),
              Row(
                children: [
                  const Icon(
                    Icons.access_time,
                    size: 14,
                    color: AppColors.darkTextDisabled,
                  ),
                  const SizedBox(width: 4),
                  Text(
                    context.formatDateTime(order.createdAt),
                    style: const TextStyle(
                      color: AppColors.darkTextDisabled,
                      fontSize: 12,
                    ),
                  ),
                  const Spacer(),
                  Text(
                    formatEgp(order.total, decimals: 2),
                    style: const TextStyle(
                      color: AppColors.accent,
                      fontWeight: FontWeight.bold,
                      fontSize: 15,
                    ),
                  ),
                ],
              ),
              const Divider(height: 24, color: AppColors.darkBorder),
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  if (order.status == OrderStatus.pending) ...[
                    _buildActionButton(
                      label: 'orders.cancel'.tr(),
                      color: AppColors.error,
                      onPressed: () => onStatusChange(OrderStatus.cancelled),
                    ),
                    const SizedBox(width: 8),
                    _buildActionButton(
                      label: 'orders.complete'.tr(),
                      color: AppColors.success,
                      onPressed: () => onStatusChange(OrderStatus.completed),
                    ),
                  ] else ...[
                    Text(
                      'admin.last_updated'.tr(
                        args: [
                          order.updatedAt != null
                              ? context.formatDateTime(order.updatedAt!)
                              : 'admin.na'.tr(),
                        ],
                      ),
                      style: const TextStyle(
                        color: AppColors.darkTextDisabled,
                        fontSize: 11,
                      ),
                    ),
                  ],
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildActionButton({
    required String label,
    required Color color,
    required VoidCallback onPressed,
  }) {
    return TextButton(
      onPressed: onPressed,
      style: TextButton.styleFrom(
        foregroundColor: color,
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(6),
          side: BorderSide(color: color.withValues(alpha: 0.5)),
        ),
      ),
      child: Text(
        label,
        style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold),
      ),
    );
  }
}
