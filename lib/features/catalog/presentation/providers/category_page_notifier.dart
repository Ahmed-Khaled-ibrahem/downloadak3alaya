import 'package:flutter_riverpod/flutter_riverpod.dart';

/// The page and the category shown by a paged list of items.
class CategoryPage {
  const CategoryPage({this.page = 1, this.category});

  final int page;

  /// Null shows every category.
  final String? category;

  @override
  bool operator ==(Object other) =>
      other is CategoryPage && other.page == page && other.category == category;

  @override
  int get hashCode => Object.hash(page, category);
}

/// Shared by the cart, the order items and the favourites.
class CategoryPageNotifier extends Notifier<CategoryPage> {
  @override
  CategoryPage build() => const CategoryPage();

  void setPage(int page) =>
      state = CategoryPage(page: page, category: state.category);

  /// Starts again from the first page.
  void setCategory(String? category) =>
      state = CategoryPage(category: category);

  void reset() => state = const CategoryPage();

  /// Steps back to the last page when the list became shorter.
  void clampTo({required int itemCount, required int pageSize}) {
    final lastPage = pageCount(itemCount, pageSize);
    if (lastPage > 0 && state.page > lastPage) setPage(lastPage);
  }
}

int pageCount(int itemCount, int pageSize) => (itemCount / pageSize).ceil();
