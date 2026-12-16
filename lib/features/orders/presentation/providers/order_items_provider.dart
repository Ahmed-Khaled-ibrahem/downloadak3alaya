import 'package:downloadak3alaya/features/auth/presentation/providers/auth_provider.dart';
import 'package:downloadak3alaya/features/catalog/domain/category_summary.dart';
import 'package:downloadak3alaya/features/catalog/domain/item_model.dart';
import 'package:downloadak3alaya/features/catalog/presentation/providers/category_page_notifier.dart';
import 'package:downloadak3alaya/features/orders/data/orders_repository.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

const orderItemsPageSize = 24;

// All of these are freed when the order is closed.

final orderItemsPageProvider = NotifierProvider.autoDispose
    .family<CategoryPageNotifier, CategoryPage, int>(
      (orderId) => CategoryPageNotifier(),
    );

final orderCategorySummaryProvider = FutureProvider.autoDispose
    .family<List<CategorySummary>, int>((ref, orderId) {
      // What an order shows depends on who asks.
      ref.watch(currentUserIdProvider);
      return ref.watch(ordersRepositoryProvider).fetchCategorySummary(orderId);
    });

final paginatedOrderItemsProvider = FutureProvider.autoDispose
    .family<List<ItemModel>, int>((ref, orderId) {
      ref.watch(currentUserIdProvider);
      final view = ref.watch(orderItemsPageProvider(orderId));
      return ref
          .watch(ordersRepositoryProvider)
          .fetchItems(
            orderId,
            page: view.page,
            pageSize: orderItemsPageSize,
            category: view.category,
          );
    });
