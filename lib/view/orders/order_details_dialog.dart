import 'package:easy_localization/easy_localization.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:flutter_svg/flutter_svg.dart';
import '../../app/helpers/error_widget.dart';
import '../../app/helpers/loading_widget.dart';
import '../../app/helpers/app_toast.dart';
import '../../model/order_model.dart';
import '../../model/profile_model.dart';
import '../../providers/global/global_provider.dart';
import '../../providers/items/stream_items_provider.dart';
import '../../providers/cart/cart_provider.dart';
import '../../repo/profiles_repo.dart';
import '../../const/items_categories.dart';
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
  int _cartItemsLength = 0;
  List<CartCategorySummary> _categorySummary = [];
  bool _loadingCategorySummary = false;

  @override
  void initState() {
    super.initState();
    _currentStatus = widget.order.status;
    _loadClientProfile();
    _loadItemsSize();
    _loadCategorySummary();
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
      final itemsAsync = await ref.read(
        itemsByIdsProvider(widget.order.itemsIds).future,
      );
      final items = itemsAsync;
      _cartItemsLength = items.length;
      final totalSize = items.fold<double>(0.0, (sum, item) => sum + item.size);
      if (mounted) setState(() => _totalItemsSize = totalSize);
    } finally {
      if (mounted) setState(() => _loadingItems = false);
    }
  }

  Future<void> _loadCategorySummary() async {
    setState(() => _loadingCategorySummary = true);
    try {
      final itemsAsync = await ref.read(
        itemsByIdsProvider(widget.order.itemsIds).future,
      );
      final items = itemsAsync;
      
      // Group items by category and calculate totals
      final Map<String, CartCategorySummary> categoryMap = {};
      for (final item in items) {
        final category = item.category;
        if (categoryMap.containsKey(category)) {
          final existing = categoryMap[category]!;
          categoryMap[category] = CartCategorySummary(
            category: category,
            itemCount: existing.itemCount + 1,
            totalSize: existing.totalSize + item.size,
          );
        } else {
          categoryMap[category] = CartCategorySummary(
            category: category,
            itemCount: 1,
            totalSize: item.size,
          );
        }
      }
      
      if (mounted) setState(() => _categorySummary = categoryMap.values.toList());
    } finally {
      if (mounted) setState(() => _loadingCategorySummary = false);
    }
  }

  Future<void> _reorder() async {
    setState(() => _loadingItems = true);
    try {
      final cartNotifier = ref.read(cartControllerProvider);
      cartNotifier.addItems(widget.order.itemsIds);

      if (mounted) {
        if (widget.order.itemsIds.isNotEmpty) {
          AppToast.success(
            'orders.reorder_success'.tr(
              args: [widget.order.itemsIds.length.toString()],
            ),
          );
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
                color: Theme.of(context).primaryColor.withValues(alpha: 0.1),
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
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (widget.onStatusChange != null)
                        IconButton(
                          icon: const Icon(Icons.refresh_rounded, size: 20),
                          tooltip: 'admin.refresh'.tr(),
                          onPressed: () {
                            _loadItemsSize();
                            _loadClientProfile();
                            _loadCategorySummary();
                          },
                          padding: EdgeInsets.zero,
                          constraints: const BoxConstraints(),
                        ),
                      _buildStatusBadge(_currentStatus),
                    ],
                  ),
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
                            backgroundColor: Colors.white.withValues(alpha: 0.6),
                            foregroundColor: Theme.of(context).primaryColor,
                            elevation: 0,
                            padding: const EdgeInsets.symmetric(vertical: 14),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                              side: BorderSide(
                                color: Theme.of(
                                  context,
                                ).primaryColor.withValues(alpha: 0.2),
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
        side: BorderSide(color: color.withValues(alpha: 0.6)),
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
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: color.withValues(alpha: 0.3)),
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
                    icon: SvgPicture.asset(
                      'assets/svg/whatsapp.svg',
                      width: 28,
                      height: 28,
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
        const SizedBox(height: 16),
        if (_loadingCategorySummary)
          const SizedBox(height: 40, child: Center(child: LoadingIcon()))
        else if (_categorySummary.isNotEmpty)
          _buildCategorySizes(context, _categorySummary),
      ],
    );
  }

  Widget _buildCategorySizes(
    BuildContext context,
    List<CartCategorySummary> categorySizes,
  ) {
    return Wrap(
      spacing: 6,
      runSpacing: 6,
      children: categorySizes.map((entry) {
        final translatedCategory = _translateCategory(context, entry.category);
        return Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
          decoration: BoxDecoration(
            color: Colors.blue.withValues(alpha: 0.08),
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: Colors.blue.withValues(alpha: 0.2)),
          ),
          child: Text(
            '$translatedCategory  ${_formatSize(entry.totalSize)}',
            style: const TextStyle(
              color: Colors.blue,
              fontSize: 12,
              fontWeight: FontWeight.w600,
            ),
          ),
        );
      }).toList(),
    );
  }

  String _translateCategory(BuildContext context, String categoryName) {
    final isArabic = context.locale.languageCode == 'ar';
    final category = ItemsCategories.values.firstWhere(
      (c) => c.name == categoryName,
      orElse: () => ItemsCategories.arabicMovies,
    );
    return isArabic ? category.nameAr : category.nameEn;
  }

  String _formatSize(double gb) => '${gb.toStringAsFixed(1)} GB';

  Widget _buildPaymentDetails() {
    final globalAsync = ref.watch(globalVariablesProvider);
    return globalAsync.when(
      data: (globals) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (_loadingItems)
              _buildSummaryRow('orders.total_size'.tr(), '...')
            else
              _buildSummaryRow(
                'orders.total_size'.tr(),
                '${_totalItemsSize.toStringAsFixed(1)} GB',
              ),
            // count
            if (_loadingItems)
              _buildSummaryRow('admin.total_items'.tr(), '...')
            else
              _buildSummaryRow(
                'admin.total_items'.tr(),
                '$_cartItemsLength',
              ),
            const Divider(height: 16),
            _buildSummaryRow(
              'cart.subtotal'.tr(),
              'EGP ${(widget.order.total + widget.order.discount).toStringAsFixed(2)}',
            ),
            if (widget.order.discount > 0) ...[
              Builder(
                builder: (context) {
                  final double itemsBeforeDiscount =
                      widget.order.total + widget.order.discount;
                  final double discountPct = itemsBeforeDiscount > 0
                      ? (widget.order.discount / itemsBeforeDiscount * 100)
                      : 0.0;

                  return _buildSummaryRow(
                    'cart.discount'.tr(args: [discountPct.toStringAsFixed(0)]),
                    '- EGP ${widget.order.discount.toStringAsFixed(2)}',
                    valueColor: Colors.orange,
                  );
                },
              ),
            ],
            const Divider(height: 16),
            _buildSummaryRow(
              'order.total'.tr(),
              'EGP ${widget.order.total.toStringAsFixed(2)}',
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
