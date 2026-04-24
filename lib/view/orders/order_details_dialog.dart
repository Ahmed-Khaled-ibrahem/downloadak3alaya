import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../model/item_model.dart';
import '../../model/order_model.dart';
import '../../model/profile_model.dart';
import '../../providers/items/stream_items_provider.dart';
import '../../repo/profiles_repo.dart';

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

  @override
  void initState() {
    super.initState();
    _currentStatus = widget.order.status;
    _loadClientProfile();
  }

  Future<void> _loadClientProfile() async {
    setState(() => _loadingProfile = true);
    try {
      final profile = await ProfilesRepository.fetchProfileById(widget.order.clientId);
      if (mounted) setState(() => _clientProfile = profile);
    } finally {
      if (mounted) setState(() => _loadingProfile = false);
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
    final itemsAsync = ref.watch(itemsStreamProvider);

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
                borderRadius:
                    const BorderRadius.vertical(top: Radius.circular(16)),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Order #${widget.order.id}',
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

                    const Text(
                      'Items',
                      style: TextStyle(
                          fontWeight: FontWeight.bold, fontSize: 16),
                    ),
                    const SizedBox(height: 12),

                    itemsAsync.when(
                      data: (allItems) {
                        final orderItems = allItems
                            .where((item) =>
                                widget.order.cart.itemsIds.contains(item.id))
                            .toList();
                        if (orderItems.isEmpty) {
                          return const Text('Items no longer available');
                        }
                        return Column(
                          children: orderItems
                              .map((item) => _OrderItemTile(item: item))
                              .toList(),
                        );
                      },
                      loading: () =>
                          const Center(child: CircularProgressIndicator()),
                      error: (_, __) => const Text('Failed to load items'),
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
                        child: CircularProgressIndicator(),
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
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Close'),
          ),
        ],
      );
    }

    // Admin dialog — show status change buttons based on current status
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Text(
          'CHANGE STATUS',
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
                  label: 'Mark Pending',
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
                  label: 'Complete',
                  icon: Icons.check_circle_outline_rounded,
                  color: Colors.green,
                  onTap: () => _changeStatus(OrderStatus.completed),
                ),
              ),
            if (_currentStatus != OrderStatus.completed) const SizedBox(width: 8),
            if (_currentStatus != OrderStatus.cancelled)
              Expanded(
                child: _statusButton(
                  label: 'Cancel',
                  icon: Icons.cancel_outlined,
                  color: Colors.red,
                  onTap: () => _changeStatus(OrderStatus.cancelled),
                ),
              ),
          ],
        ),
        const SizedBox(height: 8),
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Close'),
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
        label = 'Pending';
        icon = Icons.pending;
        break;
      case OrderStatus.completed:
        color = Colors.green;
        label = 'Completed';
        icon = Icons.check_circle;
        break;
      case OrderStatus.cancelled:
        color = Colors.red;
        label = 'Cancelled';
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
                color: color, fontWeight: FontWeight.w600, fontSize: 14),
          ),
        ],
      ),
    );
  }

  Widget _buildServicesSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('Services',
            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
        const SizedBox(height: 12),
        Wrap(
          spacing: 8,
          children: [
            if (widget.order.diskOrdered)
              _buildServiceChip(
                  Icons.disc_full, 'Disk Included', Colors.purple),
            if (widget.order.deliveryOrdered)
              _buildServiceChip(
                  Icons.delivery_dining, 'Delivery Included', Colors.blue),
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
        const Text('Client Information',
            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
        const SizedBox(height: 12),
        if (_loadingProfile)
          const SizedBox(
            height: 40,
            child: Center(
              child: SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(strokeWidth: 2),
              ),
            ),
          )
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
                IconButton(
                  onPressed: _openWhatsApp,
                  icon: Image.asset(
                    'assets/images/whatsapp.png',
                    width: 28,
                    height: 28,
                    errorBuilder: (_, __, ___) => const Icon(
                      Icons.chat,
                      color: Color(0xFF25D366),
                    ),
                  ),
                  tooltip: 'Open WhatsApp',
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints(),
                ),
              ],
            ),
          )
        else
          Text(
            'No phone number available',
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
          Text(label,
              style: TextStyle(
                  color: color, fontWeight: FontWeight.w600, fontSize: 13)),
        ],
      ),
    );
  }

  Widget _buildPaymentDetails() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('Payment Summary',
            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
        const SizedBox(height: 12),
        _buildSummaryRow(
            'Payment Method', widget.order.paymentMethodLabel),
        if (widget.order.diskOrdered &&
            widget.order.cart.selectedDisk != null)
          _buildSummaryRow('Disk', widget.order.cart.selectedDisk!.englishName),
        const Divider(height: 16),
        _buildSummaryRow(
          'Subtotal',
          '\$${(widget.order.total + widget.order.discount).toStringAsFixed(2)}',
        ),
        if (widget.order.discount > 0)
          _buildSummaryRow(
            'Discount',
            '-\$${widget.order.discount.toStringAsFixed(2)}',
            valueColor: Colors.orange,
          ),
        const Divider(height: 16),
        _buildSummaryRow(
          'Total',
          '\$${widget.order.total.toStringAsFixed(2)}',
          isBold: true,
          valueColor: Colors.green,
        ),
      ],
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
          Text(label,
              style: TextStyle(
                color: Colors.grey[700],
                fontWeight:
                    isBold ? FontWeight.w600 : FontWeight.normal,
              )),
          Text(value,
              style: TextStyle(
                fontWeight:
                    isBold ? FontWeight.bold : FontWeight.w600,
                color: valueColor,
              )),
        ],
      ),
    );
  }
}

class _OrderItemTile extends StatelessWidget {
  final ItemModel item;
  const _OrderItemTile({required this.item});

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      elevation: 0,
      color: Colors.grey[100],
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Row(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(6),
              child: Image.network(
                item.image,
                width: 50,
                height: 70,
                fit: BoxFit.cover,
                errorBuilder: (_, __, ___) => Container(
                  width: 50,
                  height: 70,
                  color: Colors.grey[300],
                  child: const Icon(Icons.movie, size: 24),
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    item.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                        fontWeight: FontWeight.w600, fontSize: 14),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${item.year} • ${item.category}',
                    style: TextStyle(color: Colors.grey[600], fontSize: 12),
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      Icon(Icons.star, size: 12, color: Colors.amber[700]),
                      const SizedBox(width: 4),
                      Text(item.rate.toString(),
                          style: TextStyle(
                              color: Colors.grey[600], fontSize: 12)),
                      const SizedBox(width: 12),
                      Icon(Icons.high_quality,
                          size: 12, color: Colors.blue[700]),
                      const SizedBox(width: 4),
                      Text(item.quality,
                          style: TextStyle(
                              color: Colors.grey[600], fontSize: 12)),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
