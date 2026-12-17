import 'package:downloadak3alaya/core/formatters/formatters.dart';
import 'package:downloadak3alaya/core/theme/app_colors.dart';
import 'package:downloadak3alaya/core/theme/app_palette.dart';
import 'package:downloadak3alaya/core/theme/app_text_styles.dart';
import 'package:downloadak3alaya/core/widgets/app_toast.dart';
import 'package:downloadak3alaya/core/widgets/error_icon.dart';
import 'package:downloadak3alaya/core/widgets/loading_icon.dart';
import 'package:downloadak3alaya/core/widgets/run_action.dart';
import 'package:downloadak3alaya/features/cart/domain/price_quote.dart';
import 'package:downloadak3alaya/features/cart/presentation/providers/cart_provider.dart';
import 'package:downloadak3alaya/features/cart/presentation/widgets/pending_order_notice.dart';
import 'package:downloadak3alaya/features/cart/presentation/widgets/phone_form.dart';
import 'package:downloadak3alaya/features/orders/domain/order_model.dart';
import 'package:downloadak3alaya/features/orders/presentation/providers/orders_provider.dart';
import 'package:downloadak3alaya/features/profile/presentation/providers/profile_provider.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

void showConfirmOrderDialog(BuildContext context) {
  showGeneralDialog<void>(
    context: context,
    barrierDismissible: true,
    barrierLabel: '',
    barrierColor: Colors.black.withValues(alpha: 0.55),
    transitionDuration: const Duration(milliseconds: 280),
    pageBuilder: (_, _, _) => const ConfirmOrderDialog(),
    transitionBuilder: (_, animation, _, child) => FadeTransition(
      opacity: animation,
      child: ScaleTransition(
        scale: Tween<double>(begin: 0.88, end: 1).animate(
          CurvedAnimation(parent: animation, curve: Curves.easeOutBack),
        ),
        child: child,
      ),
    ),
  );
}

/// Asks for a phone number if there is none, then places the order. Refuses if
/// the customer already has a pending order.
class ConfirmOrderDialog extends ConsumerStatefulWidget {
  const ConfirmOrderDialog({super.key});

  @override
  ConsumerState<ConfirmOrderDialog> createState() => _ConfirmOrderDialogState();
}

class _ConfirmOrderDialogState extends ConsumerState<ConfirmOrderDialog> {
  bool _isOrdering = false;

  Future<void> _placeOrder() async {
    setState(() => _isOrdering = true);
    final placed = await runAction(
      ref.read(ordersProvider.notifier).placeOrder,
      errorTitle: 'order.failed'.tr(),
    );
    if (placed) AppToast.success('order.order_placed'.tr());
    if (!mounted) return;
    if (placed) {
      context.pop();
    } else {
      setState(() => _isOrdering = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final profile = ref.watch(myProfileProvider);
    final quote = ref.watch(cartQuoteProvider);
    final orders = ref.watch(ordersProvider);
    // Not while ordering, or the new order would show up here as pending.
    final pendingOrder = _isOrdering
        ? null
        : orders.value
              ?.where((order) => order.status == OrderStatus.pending)
              .firstOrNull;
    final isLoadingOrders = orders.isLoading && !orders.hasValue;
    final canOrder =
        !_isOrdering &&
        !isLoadingOrders &&
        (profile.value?.hasPhone ?? false) &&
        !quote.isLoading &&
        !quote.hasError &&
        (quote.value?.canBeOrdered ?? false);

    return Dialog(
      backgroundColor: Colors.transparent,
      elevation: 0,
      child: Container(
        width: 400,
        constraints: const BoxConstraints(maxHeight: 650),
        decoration: BoxDecoration(
          color: palette.surface,
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: palette.border),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: palette.isDark ? 0.5 : 0.1),
              blurRadius: 30,
              offset: const Offset(0, 10),
            ),
          ],
        ),
        clipBehavior: Clip.antiAlias,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _Header(isRefused: pendingOrder != null),
            Flexible(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: pendingOrder != null
                    ? PendingOrderNotice(orderId: pendingOrder.id)
                    : isLoadingOrders
                    ? const LoadingIcon()
                    : profile.when(
                        data: (profile) => profile == null || !profile.hasPhone
                            ? const PhoneForm()
                            : quote.when(
                                data: (quote) => _OrderSummary(
                                  quote: quote,
                                  phone: profile.phone!,
                                ),
                                loading: () => const LoadingIcon(),
                                error: (_, _) => const ErrorIcon(),
                              ),
                        loading: () => const LoadingIcon(),
                        error: (_, _) => const ErrorIcon(),
                      ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(20),
              child: Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => context.pop(),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: palette.textPrimary,
                        side: BorderSide(color: palette.border),
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      // "Cancel" could be read as cancelling that order.
                      child: Text(
                        (pendingOrder == null ? 'order.cancel' : 'orders.close')
                            .tr(),
                      ),
                    ),
                  ),
                  if (pendingOrder == null) ...[
                    const SizedBox(width: 12),
                    Expanded(
                      child: ElevatedButton(
                        onPressed: canOrder ? _placeOrder : null,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.green,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          elevation: 0,
                        ),
                        child: _isOrdering
                            ? const LoadingIcon()
                            : Text('order.place_order'.tr()),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({required this.isRefused});

  /// True when another order is still pending.
  final bool isRefused;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final color = isRefused ? AppColors.warning : Colors.green;
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            color.withValues(alpha: palette.isDark ? 0.3 : 0.1),
            Colors.transparent,
          ],
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
        ),
      ),
      child: Row(
        children: [
          Icon(
            isRefused ? Icons.pending_actions_rounded : Icons.check_circle,
            color: color,
            size: 28,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              (isRefused ? 'order.pending_title' : 'order.confirm_title').tr(),
              style: AppTextStyles.headlineMedium.copyWith(
                color: palette.textPrimary,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          IconButton(
            onPressed: () => context.pop(),
            tooltip: 'item.close'.tr(),
            icon: Icon(Icons.close, color: palette.textSecondary),
          ),
        ],
      ),
    );
  }
}

class _OrderSummary extends ConsumerWidget {
  const _OrderSummary({required this.quote, required this.phone});

  final PriceQuote quote;
  final String phone;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final palette = context.palette;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.green.withValues(alpha: palette.isDark ? 0.1 : 0.05),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: Colors.green.withValues(alpha: 0.3)),
          ),
          child: Row(
            children: [
              const Icon(Icons.info, color: Colors.green, size: 24),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'order.contact_info'.tr(),
                      style: TextStyle(
                        color: palette.isDark
                            ? Colors.green
                            : Colors.green[800],
                        fontSize: 13,
                      ),
                    ),
                    Text(
                      phone,
                      style: TextStyle(
                        color: palette.textPrimary,
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 24),
        Text(
          'order.order_summary'.tr(),
          style: AppTextStyles.labelLarge.copyWith(
            color: palette.textSecondary,
          ),
        ),
        const SizedBox(height: 12),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: palette.isDark
                ? Colors.white.withValues(alpha: 0.05)
                : AppColors.lightSurfaceRaised,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Column(
            children: [
              _SummaryRow(
                'order.items'.tr(),
                '${ref.watch(cartCountProvider)}',
              ),
              _SummaryRow('order.total_size'.tr(), formatSize(quote.sizeGb)),
              _SummaryRow('order.items_price'.tr(), formatEgp(quote.total)),
              const Divider(height: 16),
              _SummaryRow(
                'order.total'.tr(),
                formatEgp(quote.total),
                isTotal: true,
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _SummaryRow extends StatelessWidget {
  const _SummaryRow(this.label, this.value, {this.isTotal = false});

  final String label;
  final String value;
  final bool isTotal;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: TextStyle(color: palette.textSecondary, fontSize: 14),
          ),
          Text(
            value,
            style: TextStyle(
              color: isTotal ? Colors.green : palette.textPrimary,
              fontSize: 14,
              fontWeight: isTotal ? FontWeight.bold : FontWeight.normal,
            ),
          ),
        ],
      ),
    );
  }
}
