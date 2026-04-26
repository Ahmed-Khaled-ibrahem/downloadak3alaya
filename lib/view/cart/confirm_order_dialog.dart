import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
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

    return BackdropFilter(
      filter: ImageFilter.blur(sigmaX: 5, sigmaY: 5),
      child: Dialog(
        backgroundColor: Colors.transparent,
        elevation: 0,
        child: Container(
          width: 400,
          constraints: const BoxConstraints(maxHeight: 650),
          decoration: BoxDecoration(
            color: const Color(0xFF1A1A1A),
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: Colors.white10),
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
                          Colors.green.withOpacity(0.3),
                          Colors.transparent,
                        ],
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                      ),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Row(
                          children: [
                            Icon(
                              Icons.check_circle,
                              color: Colors.green,
                              size: 28,
                            ),
                            SizedBox(width: 12),
                            Text(
                              'Confirm Order',
                              style: TextStyle(
                                fontSize: 22,
                                fontWeight: FontWeight.bold,
                                color: Colors.white,
                              ),
                            ),
                          ],
                        ),
                        IconButton(
                          onPressed: () => Navigator.pop(context),
                          icon: const Icon(Icons.close, color: Colors.white70),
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
                            return _buildPhoneInputSection();
                          }

                          return _buildConfirmationSection(
                            context,
                            cart,
                            globals,
                            profile.phone!,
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
                        error: (_, __) => _buildPhoneInputSection(),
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
                            onPressed: () => Navigator.pop(context),
                            style: OutlinedButton.styleFrom(
                              foregroundColor: Colors.white,
                              side: const BorderSide(color: Colors.white24),
                              padding: const EdgeInsets.symmetric(vertical: 14),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                            child: const Text('Cancel'),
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
                                : const Text('Place Order'),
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
              error: (e, s) => Center(child: Text('Error: $e')),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildPhoneInputSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.orange.withOpacity(0.1),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: Colors.orange.withOpacity(0.3)),
          ),
          child: const Row(
            children: [
              Icon(Icons.warning, color: Colors.orange, size: 24),
              SizedBox(width: 12),
              Expanded(
                child: Text(
                  'Please add your phone number to complete the order. We will contact you on this number.',
                  style: TextStyle(color: Colors.orange, fontSize: 14),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 24),
        const Text(
          'Phone Number',
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
            color: Colors.grey,
          ),
        ),
        const SizedBox(height: 8),
        TextField(
          controller: _phoneController,
          keyboardType: TextInputType.phone,
          style: const TextStyle(color: Colors.white),
          decoration: InputDecoration(
            hintText: 'Enter your phone number',
            hintStyle: TextStyle(color: Colors.grey[600]),
            prefixIcon: const Icon(Icons.phone, color: Colors.grey),
            filled: true,
            fillColor: Colors.white.withOpacity(0.05),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide.none,
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: Colors.green),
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
            label: const Text('Save & Continue'),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.blue,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(vertical: 14),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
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
    String phone,
  ) {
    final double diskPrice = (cart.diskOrdered && cart.selectedDisk != null)
        ? cart.selectedDisk!.price
        : 0.0;
    final double deliveryPrice = cart.deliveryNeeded
        ? globals.priceForDelivery.toDouble()
        : 0.0;

    // Calculate items price
    final double totalSizeGB = cart.totalSize / 1024.0;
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
            color: Colors.green.withOpacity(0.1),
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
                    const Text(
                      'We will contact you on:',
                      style: TextStyle(color: Colors.green, fontSize: 14),
                    ),
                    Text(
                      phone,
                      style: const TextStyle(
                        color: Colors.white,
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
        const Text(
          'Order Summary',
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
            color: Colors.grey,
          ),
        ),
        const SizedBox(height: 12),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.05),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Column(
            children: [
              _buildSummaryRow('Items', '${cart.itemCount}'),
              _buildSummaryRow('Total Size', _formatSize(cart.totalSize)),
              _buildSummaryRow(
                'Items Price',
                '${itemsPriceAfterDiscount.toStringAsFixed(0)} EGP',
              ),
              if (cart.selectedDisk != null && cart.diskOrdered) ...[
                const Divider(height: 16, color: Colors.white10),
                _buildSummaryRow('Disk', cart.selectedDisk!.englishName),
                _buildSummaryRow(
                  'Disk Price',
                  '${cart.selectedDisk!.price.toStringAsFixed(0)} EGP',
                ),
              ],
              if (cart.selectedDisk != null && !cart.diskOrdered) ...[
                const Divider(height: 16, color: Colors.white10),
                _buildSummaryRow(
                  'Disk (Customer)',
                  cart.selectedDisk!.englishName,
                ),
                _buildSummaryRow('Disk Price', '0 EGP'),
              ],
              if (cart.deliveryNeeded) ...[
                const Divider(height: 16, color: Colors.white10),
                _buildSummaryRow('Delivery', '${globals.priceForDelivery} EGP'),
              ],
              const Divider(height: 16, color: Colors.white10),
              _buildSummaryRow(
                'Total',
                '${totalPrice.toStringAsFixed(0)} EGP',
                isBold: true,
              ),
            ],
          ),
        ),
        const SizedBox(height: 24),

        // Payment Method
        _buildSummaryRow(
          'Payment Method',
          _getPaymentLabel(cart.paymentMethod),
        ),
      ],
    );
  }

  Widget _buildSummaryRow(String label, String value, {bool isBold = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: TextStyle(color: Colors.grey[400], fontSize: 14)),
          Text(
            value,
            style: TextStyle(
              color: isBold ? Colors.green : Colors.white,
              fontSize: 14,
              fontWeight: isBold ? FontWeight.bold : FontWeight.normal,
            ),
          ),
        ],
      ),
    );
  }

  String _formatSize(int sizeInMB) {
    if (sizeInMB < 1024) return '${sizeInMB}MB';
    return '${(sizeInMB / 1024).toStringAsFixed(1)}GB';
  }

  String _getPaymentLabel(String method) {
    switch (method) {
      case 'wallet':
        return 'Wallet';
      case 'instaPay':
        return 'InstaPay';
      case 'cash':
      default:
        return 'Cash';
    }
  }

  Future<void> _savePhoneAndContinue(
    BuildContext context,
    WidgetRef ref,
  ) async {
    final phone = _phoneController.text.trim();
    if (phone.isEmpty) {
      AppToast.error('Please enter a phone number');
      return;
    }

    setState(() => _isLoading = true);
    try {
      final user = Supabase.instance.client.auth.currentUser;
      if (user == null) throw Exception('User not authenticated');

      await Supabase.instance.client
          .from('profiles')
          .update({'phone': phone})
          .eq('id', user.id);

      ref.invalidate(profileProvider);
      AppToast.success('Phone number saved');
    } catch (e) {
      AppToast.error('Failed to save phone number');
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
      AppToast.error('Please select a disk first');
      return;
    }
    if (cart.selectedDisk != null &&
        cart.selectedDisk!.realSize < cart.totalSize) {
      AppToast.error('Selected disk is too small for your items');
      return;
    }

    setState(() => _isLoading = true);
    try {
      final user = Supabase.instance.client.auth.currentUser;

      if (user == null) throw Exception('User not authenticated');

      // Calculate total with same logic
      final double totalSizeGB = cart.totalSize / 1024.0;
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
        Navigator.pop(context);
        AppToast.success('Order placed successfully!');
      }
    } catch (e) {
      AppToast.error('Failed to place order: $e');
    } finally {
      setState(() => _isLoading = false);
    }
  }
}
