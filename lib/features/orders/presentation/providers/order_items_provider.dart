import 'package:downloadak3alaya/features/catalog/domain/category_summary.dart';
import 'package:downloadak3alaya/features/catalog/domain/item_model.dart';
import 'package:downloadak3alaya/features/catalog/presentation/providers/category_page_notifier.dart';
import 'package:downloadak3alaya/features/orders/data/orders_repository.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

const orderItemsPageSize = 24;

final orderItemsPageProvider =
    NotifierProvider.family<CategoryPageNotifier, CategoryPage, int>(
      (orderId) => CategoryPageNotifier(),
    );

final orderCategorySummaryProvider =
    FutureProvider.family<List<CategorySummary>, int>(
      (ref, orderId) =>
          ref.watch(ordersRepositoryProvider).fetchCategorySummary(orderId),
    );

final paginatedOrderItemsProvider = FutureProvider.family<List<ItemModel>, int>(
  (ref, orderId) {
    final view = ref.watch(orderItemsPageProvider(orderId));
    return ref
        .watch(ordersRepositoryProvider)
        .fetchItems(
          orderId,
          page: view.page,
          pageSize: orderItemsPageSize,
          category: view.category,
        );
  },
);
