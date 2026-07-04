import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../app/helpers/error_widget.dart';
import '../../app/helpers/loading_widget.dart';
import '../../app/helpers/app_toast.dart';
import '../../model/order_model.dart';
import '../../model/profile_model.dart';
import '../../providers/global/global_provider.dart';
import '../../providers/items/stream_items_provider.dart';
import '../../providers/cart/cart_provider.dart';
import '../../repo/profiles_repo.dart';
import 'order_items_screen.dart';

class OrderDetailsDialog extends ConsumerStatefulWidget {
  final OrderModel order;
  final Future<void> Function(OrderStatus)? onStatusChange;

  const OrderDetailsDialog({
    super.key,
    required this.order,
    this.onStatusChange,
  });

  @override
  ConsumerState<OrderDetailsDialog> createState() => _OrderDetailsDialogState();
}

class _OrderDetailsDialogState extends ConsumerState<OrderDetailsDialog> {
  final _dateFormat = DateFormat('MMM dd, yyyy HH:mm');
  late OrderStatus _currentStatus;
  bool _updating = false;
  ProfileModel? _clientProfile;
  bool _loadingProfile = false;
  double _totalItemsSize = 0.0;
  bool _loadingItems = false;

  @override
  void initState() {
    super.initState();
    _currentStatus = widget.order.status;
    _loadClientProfile();
    _loadItemsSize();
  }

  Future<void> _loadClientProfile() async {
    setState(() => _loadingProfile = true);
    try {
      final profile = await ProfilesRepository.fetchProfileById(
        widget.order.clientId,
      );
      if (mounted) setState(() => _clientProfile = profile);
    } finally {
      if (mounted) setState(() => _loadingProfile = false);
    }
  }

  Future<void> _loadItemsSize() async {
    setState(() => _loadingItems = true);
    try {
      final itemsAsync = ref.read(itemsByIdsProvider(widget.order.itemsIds));
      final items = itemsAsync.value ?? [];
      final totalSize = items.fold<double>(0.0, (sum, item) => sum + item.size);
      if (mounted) setState(() => _totalItemsSize = totalSize);
    } finally {
      if (mounted) setState(() => _loadingItems = false);
    }
  }

  Future<void> _reorder() async {
    setState(() => _loadingItems = true);
    try {
      final itemsAsync = ref.read(itemsByIdsProvider(widget.order.itemsIds));
      final items = itemsAsync.value ?? [];
      
      final cartNotifier = ref.read(cartProvider.notifier);
      int addedCount = 0;
      
      for (final item in items) {
        if (!cartNotifier.isInCart(item.id)) {
          cartNotifier.addItem(item);
          addedCount++;
        }
      }
      
      if (mounted) {
        if (addedCount > 0) {
          AppToast.success('orders.reorder_success'.tr(args: [addedCount.toString()]));
        } else {
          AppToast.info('orders.reorder_all_in_cart'.tr());
        }
      }
    } catch (e) {
      if (mounted) {
        AppToast.error('orders.reorder_failed'.tr());
      }
    } finally {
      if (mounted) setState(() => _loadingItems = false);
    }
  }

  Future<void> _openWhatsApp() async {
    final phone = _clientProfile?.phone;
    if (phone == null || phone.isEmpty) return;

    // Remove any non-digit characters and ensure it starts with country code
    var cleanPhone = phone.replaceAll(RegExp(r'[^\d+]'), '');
    if (!cleanPhone.startsWith('+')) {
      // Assume Egyptian number if no country code
      cleanPhone = '+20$cleanPhone';
    }

    final uri = Uri.parse('https://wa.me/$cleanPhone');
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    }
  }

  Future<void> _changeStatus(OrderStatus newStatus) async {
    if (widget.onStatusChange == null) return;
    setState(() => _updating = true);
    try {
      await widget.onStatusChange!(newStatus);
      if (mounted) setState(() => _currentStatus = newStatus);
    } finally {
      if (mounted) setState(() => _updating = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Container(
        width: double.infinity,
        constraints: const BoxConstraints(maxWidth: 500, maxHeight: 640),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ── Header ──────────────────────────────────────────────────
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Theme.of(context).primaryColor.withOpacity(0.1),
                borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(16),
                ),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'orders.order_number'.tr(
                          args: [widget.order.id.toString()],
                        ),
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 20,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        _dateFormat.format(widget.order.createdAt),
                        style: TextStyle(color: Colors.grey[600], fontSize: 13),
                      ),
                    ],
                  ),
                  _buildStatusBadge(_currentStatus),
                ],
              ),
            ),

            // ── Body ─────────────────────────────────────────────────────
            Flexible(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (widget.order.diskOrdered ||
                        widget.order.deliveryOrdered)
                      _buildServicesSection(),

                    if (widget.onStatusChange != null) ...[
                      _buildClientInfoSection(),
                      const SizedBox(height: 20),
                    ],

                    const SizedBox(height: 20),
                    Center(
                      child: SizedBox(
                        width: double.infinity,
                        child: ElevatedButton.icon(
                          onPressed: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) =>
                                    OrderItemsScreen(order: widget.order),
                              ),
                            );
                          },
                          icon: const Icon(Icons.grid_view_rounded, size: 20),
                          label: Text('orders.view_details'.tr()),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Theme.of(
                              context,
                            ).primaryColor.withOpacity(0.1),
                            foregroundColor: Theme.of(context).primaryColor,
                            elevation: 0,
                            padding: const EdgeInsets.symmetric(vertical: 14),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                              side: BorderSide(
                                color: Theme.of(
                                  context,
                                ).primaryColor.withOpacity(0.2),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),

                    const Divider(height: 32),
                    _buildPaymentDetails(),
                  ],
                ),
              ),
            ),

            // ── Footer ───────────────────────────────────────────────────
            Container(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
              decoration: BoxDecoration(
                border: Border(top: BorderSide(color: Colors.grey[300]!)),
              ),
              child: _updating
                  ? const Center(
                      child: Padding(
                        padding: EdgeInsets.symmetric(vertical: 8),
                        child: LoadingIcon(),
                      ),
                    )
                  : _buildFooterActions(),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFooterActions() {
    // No callback → just close button (user-facing dialog)
    if (widget.onStatusChange == null) {
      return Row(
        children: [
          Expanded(
            child: ElevatedButton.icon(
              onPressed: _loadingItems ? null : _reorder,
              icon: _loadingItems
                  ? const SizedBox(
                      width: 16,
                      height: 16,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.shopping_cart_outlined),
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

    // Admin dialog — show status change buttons based on current status
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          'orders.change_status'.tr(),
          style: TextStyle(
            fontSize: 10,
            fontWeight: FontWeight.bold,
            color: Colors.grey,
            letterSpacing: 1.2,
          ),
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            if (_currentStatus != OrderStatus.pending)
              Expanded(
                child: _statusButton(
                  label: 'orders.mark_pending'.tr(),
                  icon: Icons.hourglass_top_rounded,
                  color: Colors.orange,
                  onTap: () => _changeStatus(OrderStatus.pending),
                ),
              ),
            if (_currentStatus != OrderStatus.pending &&
                _currentStatus != OrderStatus.completed)
              const SizedBox(width: 8),
            if (_currentStatus != OrderStatus.completed)
              Expanded(
                child: _statusButton(
                  label: 'orders.complete'.tr(),
                  icon: Icons.check_circle_outline_rounded,
                  color: Colors.green,
                  onTap: () => _changeStatus(OrderStatus.completed),
                ),
              ),
            if (_currentStatus != OrderStatus.completed)
              const SizedBox(width: 8),
            if (_currentStatus != OrderStatus.cancelled)
              Expanded(
                child: _statusButton(
                  label: 'orders.cancel'.tr(),
                  icon: Icons.cancel_outlined,
                  color: Colors.red,
                  onTap: () => _changeStatus(OrderStatus.cancelled),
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

  Widget _statusButton({
    required String label,
    required IconData icon,
    required Color color,
    required VoidCallback onTap,
  }) {
    return OutlinedButton.icon(
      onPressed: onTap,
      icon: Icon(icon, size: 16),
      label: Text(label, style: const TextStyle(fontSize: 12)),
      style: OutlinedButton.styleFrom(
        foregroundColor: color,
        side: BorderSide(color: color.withOpacity(0.6)),
        padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 8),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      ),
    );
  }

  Widget _buildStatusBadge(OrderStatus status) {
    Color color;
    String label;
    IconData icon;

    switch (status) {
      case OrderStatus.pending:
        color = Colors.orange;
        label = 'orders.status_pending'.tr();
        icon = Icons.pending;
        break;
      case OrderStatus.completed:
        color = Colors.green;
        label = 'orders.status_completed'.tr();
        icon = Icons.check_circle;
        break;
      case OrderStatus.cancelled:
        color = Colors.red;
        label = 'orders.status_cancelled'.tr();
        icon = Icons.cancel;
        break;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 16, color: color),
          const SizedBox(width: 6),
          Text(
            label,
            style: TextStyle(
              color: color,
              fontWeight: FontWeight.w600,
              fontSize: 14,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildServicesSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'orders.services'.tr(),
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
        ),
        const SizedBox(height: 12),
        Wrap(
          spacing: 8,
          children: [
            if (widget.order.diskOrdered)
              _buildServiceChip(
                Icons.disc_full,
                'orders.disk_included'.tr(),
                Colors.purple,
              ),
            if (widget.order.deliveryOrdered)
              _buildServiceChip(
                Icons.delivery_dining,
                'orders.delivery_included'.tr(),
                Colors.blue,
              ),
          ],
        ),
        const SizedBox(height: 20),
      ],
    );
  }

  Widget _buildClientInfoSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'orders.client_info'.tr(),
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
        ),
        const SizedBox(height: 12),
        if (_loadingProfile)
          const SizedBox(height: 40, child: Center(child: LoadingIcon()))
        else if (_clientProfile?.phone != null)
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            decoration: BoxDecoration(
              color: Colors.grey[100],
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: Colors.grey[300]!),
            ),
            child: Row(
              children: [
                const Icon(Icons.phone, size: 18, color: Colors.grey),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    _clientProfile!.phone!,
                    style: const TextStyle(
                      fontWeight: FontWeight.w600,
                      fontSize: 15,
                    ),
                  ),
                ),
                if (widget.onStatusChange != null)
                  IconButton(
                    onPressed: _openWhatsApp,
                    icon: Image.asset(
                      'assets/svg/whatsapp.svg',
                      width: 28,
                      height: 28,
                      errorBuilder: (_, __, ___) =>
                          const Icon(Icons.chat, color: Color(0xFF25D366)),
                    ),
                    tooltip: 'orders.open_whatsapp'.tr(),
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(),
                  ),
              ],
            ),
          )
        else
          Text(
            'orders.no_phone'.tr(),
            style: TextStyle(color: Colors.grey[600], fontSize: 14),
          ),
      ],
    );
  }

  Widget _buildServiceChip(IconData icon, String label, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 18, color: color),
          const SizedBox(width: 8),
          Text(
            label,
            style: TextStyle(
              color: color,
              fontWeight: FontWeight.w600,
              fontSize: 13,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPaymentDetails() {
    final globalAsync = ref.watch(globalVariablesProvider);
    return globalAsync.when(
      data: (globals) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'orders.payment_summary'.tr(),
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
            ),
            const SizedBox(height: 12),
            _buildSummaryRow(
              'orders.payment_method'.tr(),
              widget.order.paymentMethodLabel,
            ),
            if (_loadingItems)
              _buildSummaryRow('order.total_size'.tr(), '...')
            else
              _buildSummaryRow(
                'order.total_size'.tr(),
                '${_totalItemsSize.toStringAsFixed(1)} GB',
              ),
            if (widget.order.diskOrdered && widget.order.selectedDisk != null)
              _buildSummaryRow(
                'order.disk'.tr(),
                widget.order.selectedDisk!.englishName,
              ),
            const Divider(height: 16),
            _buildSummaryRow(
              'cart.subtotal'.tr(),
              '\$${(widget.order.total + widget.order.discount).toStringAsFixed(2)}',
            ),
            if (widget.order.discount > 0) ...[
              Builder(
                builder: (context) {
                  final double diskP =
                      (widget.order.diskOrdered &&
                          widget.order.selectedDisk != null)
                      ? widget.order.selectedDisk!.price
                      : 0.0;
                  final double delP = widget.order.deliveryOrdered
                      ? globals.priceForDelivery.toDouble()
                      : 0.0;
                  final double itemsBeforeDiscount =
                      widget.order.total + widget.order.discount - diskP - delP;
                  final double discountPct = itemsBeforeDiscount > 0
                      ? (widget.order.discount / itemsBeforeDiscount * 100)
                      : 0.0;

                  return _buildSummaryRow(
                    'cart.discount'.tr(args: [discountPct.toStringAsFixed(0)]),
                    '-\$${widget.order.discount.toStringAsFixed(2)}',
                    valueColor: Colors.orange,
                  );
                },
              ),
            ],
            const Divider(height: 16),
            _buildSummaryRow(
              'order.total'.tr(),
              '\$${widget.order.total.toStringAsFixed(2)}',
              isBold: true,
              valueColor: Colors.green,
            ),
          ],
        );
      },
      loading: () => const Center(
        child: Padding(padding: EdgeInsets.all(40), child: LoadingIcon()),
      ),
      error: (e, s) => ErrorIcon(),
    );
  }

  Widget _buildSummaryRow(
    String label,
    String value, {
    bool isBold = false,
    Color? valueColor,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: TextStyle(
              color: Colors.grey[700],
              fontWeight: isBold ? FontWeight.w600 : FontWeight.normal,
            ),
          ),
          Text(
            value,
            style: TextStyle(
              fontWeight: isBold ? FontWeight.bold : FontWeight.w600,
              color: valueColor,
            ),
          ),
        ],
      ),
    );
  }
}
