import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/legacy.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../model/cart_model.dart';
import '../../model/disk_model.dart';
import '../../model/item_model.dart';
import '../auth/auth_provider.dart';

final cartProvider = StateNotifierProvider<CartNotifier, CartModel>((ref) {
  final user = ref.watch(currentUserProvider);
  return CartNotifier(user?.id);
});

class CartNotifier extends StateNotifier<CartModel> {
  final String? userId;
  final _supabase = Supabase.instance.client;

  CartNotifier(this.userId) : super(CartModel(items: [])) {
    if (userId != null) {
      _loadCart();
    }
  }

  Future<void> _loadCart() async {
    try {
      final data = await _supabase
          .from('carts')
          .select()
          .eq('id', userId!)
          .maybeSingle();

      if (data != null) {
        state = CartModel.fromJson(data);
      }
    } catch (e) {
      if (kDebugMode) {
        print('Error loading cart: $e');
      }
    }
  }

  Future<void> _saveCart() async {
    if (userId == null) return;
    try {
      final cartData = state.toJson();
      cartData['id'] = userId;
      await _supabase.from('carts').upsert(cartData);
    } catch (e) {
      if (kDebugMode) {
        print('Error saving cart: $e');
      }
    }
  }

  void addItem(ItemModel item) {
    if (!isInCart(item.id)) {
      state = state.copyWith(items: [...state.items, item]);
      _saveCart();
    }
  }

  void removeItem(String itemId) {
    state = state.copyWith(
      items: state.items.where((item) => item.id != itemId).toList(),
    );
    _saveCart();
  }

  void clearCart() {
    state = CartModel(items: []);
    _saveCart();
  }

  void setDisk(DiskModel? disk) {
    state = state.copyWith(selectedDisk: disk);
    _saveCart();
  }

  void toggleDelivery(bool needed) {
    state = state.copyWith(deliveryNeeded: needed);
    _saveCart();
  }

  void toggleDiskOrdered(bool ordered) {
    state = state.copyWith(diskOrdered: ordered);
    _saveCart();
  }

  void setPaymentMethod(String method) {
    state = state.copyWith(paymentMethod: method);
    _saveCart();
  }

  bool isInCart(String itemId) {
    return state.items.any((item) => item.id == itemId);
  }

  double get diskPrice => state.selectedDisk?.price ?? 0.0;

  double get deliveryPrice =>
      state.deliveryNeeded ? 50.0 : 0.0; // Fixed delivery price
}
