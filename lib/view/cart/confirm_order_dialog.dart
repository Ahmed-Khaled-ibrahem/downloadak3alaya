import 'dart:ui';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../app/helpers/error_widget.dart';
import '../../app/theme/app_theme.dart';
import '../../model/global_variables_model.dart';
import '../../model/order_model.dart';
import '../../providers/cart/cart_provider.dart';
import '../../providers/profile/profile_provider.dart';
import '../../providers/global/global_provider.dart';
import '../../repo/orders_repo.dart';
import '../../app/helpers/app_toast.dart';

class ConfirmOrderDialog extends ConsumerStatefulWidget {
  const ConfirmOrderDialog({super.key});

  @override
  ConsumerState<ConfirmOrderDialog> createState() => _ConfirmOrderDialogState();
}

class _ConfirmOrderDialogState extends ConsumerState<ConfirmOrderDialog> {
  bool _isLoading = false;
  final _phoneController = TextEditingController();

  @override
  void dispose() {
    _phoneController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final cart = ref.watch(cartProvider);
    final profileAsync = ref.watch(profileProvider);
    final globalAsync = ref.watch(globalVariablesProvider);

    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bgColor = isDark ? const Color(0xFF1A1A1A) : Colors.white;
    final textPrimary = isDark ? Colors.white : AppColors.lightTextPrimary;
    final textSecondary = isDark
        ? Colors.white70
        : AppColors.lightTextSecondary;
    final borderColor = isDark ? Colors.white10 : AppColors.lightBorder;
    final surfaceColor = isDark
        ? Colors.white.withOpacity(0.05)
        : AppColors.lightSurfaceRaised;

    return BackdropFilter(
      filter: ImageFilter.blur(sigmaX: 5, sigmaY: 5),
      child: Dialog(
        backgroundColor: Colors.transparent,
        elevation: 0,
        child: Container(
          width: 400,
          constraints: const BoxConstraints(maxHeight: 650),
          decoration: BoxDecoration(
            color: bgColor,
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: borderColor),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(isDark ? 0.5 : 0.1),
                blurRadius: 30,
                offset: const Offset(0, 10),
              ),
            ],
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(24),
            child: globalAsync.when(
              data: (globals) => Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Header
                  Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [
                          Colors.green.withOpacity(isDark ? 0.3 : 0.1),
                          Colors.transparent,
                        ],
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                      ),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Row(
                          children: [
                            const Icon(
                              Icons.check_circle,
                              color: Colors.green,
                              size: 28,
                            ),
                            const SizedBox(width: 12),
                            Text(
                              'order.confirm_title'.tr(),
                              style: AppTextStyles.headlineMedium.copyWith(
                                color: textPrimary,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                        IconButton(
                          onPressed: () => context.pop(),
                          icon: Icon(Icons.close, color: textSecondary),
                        ),
                      ],
                    ),
                  ),

                  // Content
                  Flexible(
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      child: profileAsync.when(
                        data: (profile) {
                          final hasPhone =
                              profile?.phone != null &&
                              profile!.phone!.isNotEmpty;

                          if (!hasPhone) {
                            return _buildPhoneInputSection(
                              isDark: isDark,
                              textPrimary: textPrimary,
                              textSecondary: textSecondary,
                            );
                          }

                          return _buildConfirmationSection(
                            context,
                            cart,
                            globals,
                            profile.phone!,
                            isDark: isDark,
                            textPrimary: textPrimary,
                            textSecondary: textSecondary,
                            surfaceColor: surfaceColor,
                          );
                        },
                        loading: () => const Center(
                          child: Padding(
                            padding: EdgeInsets.all(32),
                            child: CircularProgressIndicator(
                              color: Colors.green,
                            ),
                          ),
                        ),
                        error: (_, __) => _buildPhoneInputSection(
                          isDark: isDark,
                          textPrimary: textPrimary,
                          textSecondary: textSecondary,
                        ),
                      ),
                    ),
                  ),

                  // Bottom Actions
                  Padding(
                    padding: const EdgeInsets.all(20),
                    child: Row(
                      children: [
                        Expanded(
                          child: OutlinedButton(
                            onPressed: () => context.pop(),
                            style: OutlinedButton.styleFrom(
                              foregroundColor: textPrimary,
                              side: BorderSide(color: borderColor),
                              padding: const EdgeInsets.symmetric(vertical: 14),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                            child: Text('order.cancel'.tr()),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: ElevatedButton(
                            onPressed: _isLoading
                                ? null
                                : () => _confirmOrder(context, ref, globals),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.green,
                              foregroundColor: Colors.white,
                              padding: const EdgeInsets.symmetric(vertical: 14),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                              elevation: 0,
                            ),
                            child: _isLoading
                                ? const SizedBox(
                                    width: 20,
                                    height: 20,
                                    child: CircularProgressIndicator(
                                      color: Colors.white,
                                      strokeWidth: 2,
                                    ),
                                  )
                                : Text('order.place_order'.tr()),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              loading: () => const Center(
                child: Padding(
                  padding: EdgeInsets.all(40),
                  child: CircularProgressIndicator(),
                ),
              ),
              error: (e, s) => ErrorIcon(),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildPhoneInputSection({
    required bool isDark,
    required Color textPrimary,
    required Color textSecondary,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.orange.withOpacity(isDark ? 0.1 : 0.05),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: Colors.orange.withOpacity(0.3)),
          ),
          child: Row(
            children: [
              const Icon(Icons.warning, color: Colors.orange, size: 24),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  'order.phone_required_message'.tr(),
                  style: TextStyle(
                    color: isDark ? Colors.orange : Colors.orange[800],
                    fontSize: 14,
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 24),
        Text(
          'order.phone_number'.tr(),
          style: AppTextStyles.labelLarge.copyWith(color: textSecondary),
        ),
        const SizedBox(height: 8),
        TextField(
          controller: _phoneController,
          keyboardType: TextInputType.phone,
          style: TextStyle(color: textPrimary),
          decoration: InputDecoration(
            hintText: 'order.phone_hint'.tr(),
            hintStyle: TextStyle(color: textSecondary.withOpacity(0.5)),
            prefixIcon: Icon(Icons.phone, color: textSecondary),
            filled: true,
            fillColor: textPrimary.withOpacity(0.03),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(color: textSecondary.withOpacity(0.1)),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(color: textSecondary.withOpacity(0.1)),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: Colors.green, width: 1.5),
            ),
          ),
        ),
        const SizedBox(height: 16),
        SizedBox(
          width: double.infinity,
          child: ElevatedButton.icon(
            onPressed: _isLoading
                ? null
                : () => _savePhoneAndContinue(context, ref),
            icon: _isLoading
                ? const SizedBox(
                    width: 16,
                    height: 16,
                    child: CircularProgressIndicator(
                      color: Colors.white,
                      strokeWidth: 2,
                    ),
                  )
                : const Icon(Icons.save),
            label: Text('order.save_continue'.tr()),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.blue,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(vertical: 14),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              elevation: 0,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildConfirmationSection(
    BuildContext context,
    dynamic cart,
    GlobalVariablesModel globals,
    String phone, {
    required bool isDark,
    required Color textPrimary,
    required Color textSecondary,
    required Color surfaceColor,
  }) {
    final double diskPrice = (cart.diskOrdered && cart.selectedDisk != null)
        ? cart.selectedDisk!.price
        : 0.0;
    final double deliveryPrice = cart.deliveryNeeded
        ? globals.priceForDelivery.toDouble()
        : 0.0;

    // Calculate items price
    final double totalSizeGB = cart.totalSize;
    final double itemsPriceBeforeDiscount =
        totalSizeGB * (globals.pricePerGiGa / 100.0);
    final double discount =
        itemsPriceBeforeDiscount * globals.discountPercentage;
    final double itemsPriceAfterDiscount = itemsPriceBeforeDiscount - discount;

    final double totalPrice =
        itemsPriceAfterDiscount + diskPrice + deliveryPrice;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.green.withOpacity(isDark ? 0.1 : 0.05),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: Colors.green.withOpacity(0.3)),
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
                        color: isDark ? Colors.green : Colors.green[800],
                        fontSize: 13,
                      ),
                    ),
                    Text(
                      phone,
                      style: TextStyle(
                        color: textPrimary,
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

        // Order Summary
        Text(
          'order.order_summary'.tr(),
          style: AppTextStyles.labelLarge.copyWith(color: textSecondary),
        ),
        const SizedBox(height: 12),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: surfaceColor,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: textSecondary.withOpacity(0.05)),
          ),
          child: Column(
            children: [
              _buildSummaryRow(
                'order.items'.tr(),
                '${cart.itemCount}',
                textSecondary: textSecondary,
                textPrimary: textPrimary,
              ),
              _buildSummaryRow(
                'order.total_size'.tr(),
                _formatSize(cart.totalSize),
                textSecondary: textSecondary,
                textPrimary: textPrimary,
              ),
              _buildSummaryRow(
                'order.items_price'.tr(),
                '${itemsPriceAfterDiscount.toStringAsFixed(0)} EGP',
                textSecondary: textSecondary,
                textPrimary: textPrimary,
              ),
              if (cart.selectedDisk != null && cart.diskOrdered) ...[
                Divider(height: 16, color: textSecondary.withOpacity(0.1)),
                _buildSummaryRow(
                  'order.disk'.tr(),
                  cart.selectedDisk!.englishName,
                  textSecondary: textSecondary,
                  textPrimary: textPrimary,
                ),
                _buildSummaryRow(
                  'cart.disk_price'.tr(),
                  '${cart.selectedDisk!.price.toStringAsFixed(0)} EGP',
                  textSecondary: textSecondary,
                  textPrimary: textPrimary,
                ),
              ],
              if (cart.selectedDisk != null && !cart.diskOrdered) ...[
                Divider(height: 16, color: textSecondary.withOpacity(0.1)),
                _buildSummaryRow(
                  'order.disk_customer'.tr(),
                  cart.selectedDisk!.englishName,
                  textSecondary: textSecondary,
                  textPrimary: textPrimary,
                ),
                _buildSummaryRow(
                  'cart.disk_price'.tr(),
                  '0 EGP',
                  textSecondary: textSecondary,
                  textPrimary: textPrimary,
                ),
              ],
              if (cart.deliveryNeeded) ...[
                Divider(height: 16, color: textSecondary.withOpacity(0.1)),
                _buildSummaryRow(
                  'order.delivery'.tr(),
                  '${globals.priceForDelivery} EGP',
                  textSecondary: textSecondary,
                  textPrimary: textPrimary,
                ),
              ],
              Divider(height: 16, color: textSecondary.withOpacity(0.1)),
              _buildSummaryRow(
                'order.total'.tr(),
                '${totalPrice.toStringAsFixed(0)} EGP',
                isBold: true,
                textSecondary: textSecondary,
                textPrimary: textPrimary,
              ),
            ],
          ),
        ),
        const SizedBox(height: 24),

        // Payment Method
        _buildSummaryRow(
          'order.payment_method'.tr(),
          _getPaymentLabel(cart.paymentMethod),
          textSecondary: textSecondary,
          textPrimary: textPrimary,
        ),
      ],
    );
  }

  Widget _buildSummaryRow(
    String label,
    String value, {
    bool isBold = false,
    required Color textSecondary,
    required Color textPrimary,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: TextStyle(color: textSecondary, fontSize: 14)),
          Text(
            value,
            style: TextStyle(
              color: isBold ? Colors.green : textPrimary,
              fontSize: 14,
              fontWeight: isBold ? FontWeight.bold : FontWeight.normal,
            ),
          ),
        ],
      ),
    );
  }

  String _formatSize(double sizeInGB) {
    return '${sizeInGB.toStringAsFixed(1)} GB';
  }

  String _getPaymentLabel(String method) {
    switch (method) {
      case 'wallet':
        return 'cart.wallet'.tr();
      case 'cash':
      default:
        return 'cart.cash'.tr();
    }
  }

  Future<void> _savePhoneAndContinue(
    BuildContext context,
    WidgetRef ref,
  ) async {
    final phone = _phoneController.text.trim();
    if (phone.isEmpty) {
      AppToast.error('order.enter_phone'.tr());
      return;
    }

    setState(() => _isLoading = true);
    try {
      final user = Supabase.instance.client.auth.currentUser;
      if (user == null) throw Exception('order.user_not_authenticated'.tr());

      await Supabase.instance.client
          .from('profiles')
          .update({'phone': phone})
          .eq('id', user.id);

      ref.invalidate(profileProvider);
      AppToast.success('order.phone_saved'.tr());
    } catch (e) {
      AppToast.error('order.phone_save_failed'.tr());
    } finally {
      setState(() => _isLoading = false);
    }
  }

  Future<void> _confirmOrder(
    BuildContext context,
    WidgetRef ref,
    GlobalVariablesModel globals,
  ) async {
    final cart = ref.read(cartProvider);

    // Final Validations
    if (cart.diskOrdered && cart.selectedDisk == null) {
      AppToast.error('cart.select_disk_first'.tr());
      return;
    }
    if (cart.selectedDisk != null &&
        cart.selectedDisk!.realSize < cart.totalSize) {
      AppToast.error('cart.disk_small_error'.tr());
      return;
    }

    setState(() => _isLoading = true);
    try {
      final user = Supabase.instance.client.auth.currentUser;

      if (user == null) throw Exception('User not authenticated');

      // Calculate total with same logic
      final double totalSizeGB = cart.totalSize;
      final double itemsPriceBeforeDiscount =
          totalSizeGB * (globals.pricePerGiGa / 100.0);
      final double discount =
          itemsPriceBeforeDiscount * globals.discountPercentage;
      final double itemsPriceAfterDiscount =
          itemsPriceBeforeDiscount - discount;
      final double diskPrice = (cart.diskOrdered && cart.selectedDisk != null)
          ? cart.selectedDisk!.price
          : 0.0;
      final double totalPrice =
          itemsPriceAfterDiscount +
          diskPrice +
          (cart.deliveryNeeded ? globals.priceForDelivery.toDouble() : 0.0);

      // Create order
      final order = OrderModel(
        id: 0,
        // Will be assigned by database
        clientId: user.id,
        itemsIds: cart.itemsIds,
        selectedDisk: cart.selectedDisk,
        createdAt: DateTime.now(),
        diskOrdered: cart.diskOrdered,
        deliveryOrdered: cart.deliveryNeeded,
        paymentMethod: cart.paymentMethod,
        status: OrderStatus.pending,
        total: totalPrice,
        discount: discount,
      );

      await OrdersRepository.createOrder(order);

      // Clear cart
      ref.read(cartProvider.notifier).clearCart();

      if (mounted) {
        context.pop();
        AppToast.success('order.order_placed'.tr());
      }
    } catch (e) {
      AppToast.error('order.failed'.tr(args: [""]));
    } finally {
      setState(() => _isLoading = false);
    }
  }
}
