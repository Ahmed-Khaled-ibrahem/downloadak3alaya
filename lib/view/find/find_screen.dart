import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../const/items_categories.dart';
import '../../const/items_qualities.dart';
import '../../const/items_subcategories.dart';
import '../../model/item_model.dart';
import '../../providers/items/filter_provider.dart';
import '../../providers/items/filtered_items_provider.dart';
import '../cart/floating_cart_button.dart';
import '../footer/footer.dart';
import '../nav_bar/nav_bar.dart';
import '../home/widgets/movie_card.dart';

class FindScreen extends ConsumerWidget {
  const FindScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isMobile = MediaQuery.of(context).size.width < 700;

    return Scaffold(
      body: Stack(
        children: [
          CustomScrollView(
            slivers: [
              const SliverToBoxAdapter(child: NavBar(onlyLogo: true)),
              SliverPadding(
                padding: EdgeInsets.symmetric(
                  horizontal: isMobile ? 16 : 64,
                  vertical: 24,
                ),
                sliver: SliverList(
                  delegate: SliverChildListDelegate([
                    Text(
                      "Find Your Favorite Content",
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.displayMedium?.copyWith(
                            fontSize: isMobile ? 28 : 40,
                            fontWeight: FontWeight.bold,
                          ),
                    ),
                    const SizedBox(height: 32),
                    RepaintBoundary(
                      child: Consumer(
                        builder: (context, ref, child) {
                          final filter = ref.watch(itemFilterProvider);
                          return _buildFilters(context, ref, filter, isMobile);
                        },
                      ),
                    ),
                    const SizedBox(height: 48),
                  ]),
                ),
              ),
              SliverPadding(
                padding: EdgeInsets.symmetric(horizontal: isMobile ? 16 : 64),
                sliver: Consumer(
                  builder: (context, ref, child) {
                    final itemsAsync = ref.watch(paginatedFindProvider);
                    return itemsAsync.when(
                      data: (items) =>
                          _buildResultsGrid(context, items, isMobile),
                      loading: () => const SliverFillRemaining(
                        hasScrollBody: false,
                        child: Center(
                          child: CircularProgressIndicator(color: Colors.red),
                        ),
                      ),
                      error: (e, s) => SliverToBoxAdapter(
                        child: Center(child: Text("Error: $e")),
                      ),
                    );
                  },
                ),
              ),
              SliverPadding(
                padding: const EdgeInsets.symmetric(vertical: 48),
                sliver: SliverToBoxAdapter(
                  child: Consumer(
                    builder: (context, ref, child) {
                      final countAsync = ref.watch(totalItemsCountProvider);
                      final filter = ref.watch(itemFilterProvider);
                      return countAsync.when(
                        data: (count) =>
                            _buildPagination(context, ref, filter, count),
                        loading: () => const SizedBox(),
                        error: (e, s) => const SizedBox(),
                      );
                    },
                  ),
                ),
              ),
              const SliverToBoxAdapter(child: WebsiteFooter()),
            ],
          ),
          // Floating Cart Button
          const FloatingCartButton(),
        ],
      ),
    );
  }

  Widget _buildFilters(
    BuildContext context,
    WidgetRef ref,
    itemFilter,
    bool isMobile,
  ) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.05),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: Colors.white10),
      ),
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: TextField(
                  onChanged: (v) =>
                      ref.read(itemFilterProvider.notifier).setSearch(v),
                  decoration: InputDecoration(
                    hintText: "Search by title...",
                    prefixIcon: const Icon(Icons.search),
                    filled: true,
                    fillColor: Colors.white.withOpacity(0.05),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide.none,
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),
          Wrap(
            spacing: 16,
            runSpacing: 16,
            children: [
              _buildDropdown<String?>(
                label: "Category",
                value: itemFilter.category,
                items: [null, ...ItemsCategories.values.map((e) => e.name)],
                onChanged: (v) =>
                    ref.read(itemFilterProvider.notifier).setCategory(v),
                itemLabel: (v) => ItemsCategories.values
                    .firstWhere((e) => e.name == v)
                    .nameEn,
              ),
              _buildDropdown<String?>(
                label: "Sub Category",
                value: itemFilter.subCategory,
                items: [null, ...ItemsSubCategories.values.map((e) => e.name)],
                onChanged: (v) =>
                    ref.read(itemFilterProvider.notifier).setSubCategory(v),
                itemLabel: (v) => ItemsSubCategories.values
                    .firstWhere((e) => e.name == v)
                    .nameEn,
              ),
              _buildDropdown<String?>(
                label: "Quality",
                value: itemFilter.quality,
                items: [null, ...ItemQuality.values.map((e) => e.name)],
                onChanged: (v) =>
                    ref.read(itemFilterProvider.notifier).setQuality(v),
                itemLabel: (v) =>
                    ItemQuality.values.firstWhere((e) => e.name == v).nameEn,
              ),
              _buildDropdown(
                label: "Sort By",
                value: itemFilter.sortBy,
                items: const ['added_at', 'title', 'rate', 'year'],
                onChanged: (v) =>
                    ref.read(itemFilterProvider.notifier).setSortBy(v!),
                itemLabel: (v) {
                  switch (v) {
                    case 'title':
                      return "Name";
                    case 'rate':
                      return "Rate";
                    case 'year':
                      return "Year";
                    default:
                      return "Last Added";
                  }
                },
              ),
              IconButton(
                onPressed: () =>
                    ref.read(itemFilterProvider.notifier).toggleSort(),
                icon: Icon(
                  itemFilter.sortAsc
                      ? Icons.arrow_upward
                      : Icons.arrow_downward,
                  color: Colors.red,
                ),
                tooltip: "Toggle Sort Direction",
              ),
              TextButton.icon(
                onPressed: () => ref.read(itemFilterProvider.notifier).reset(),
                icon: const Icon(Icons.refresh, size: 18),
                label: const Text("Reset Filters"),
                style: TextButton.styleFrom(foregroundColor: Colors.grey),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildDropdown<T>({
    required String label,
    required T value,
    required List<T> items,
    required void Function(T?) onChanged,
    String Function(T)? itemLabel,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(fontSize: 12, color: Colors.grey)),
        const SizedBox(height: 8),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.05),
            borderRadius: BorderRadius.circular(8),
          ),
          child: DropdownButton<T>(
            value: value,
            items: items.map((item) {
              return DropdownMenuItem<T>(
                value: item,
                child: Text(
                  item == null
                      ? "All"
                      : (itemLabel != null ? itemLabel(item) : item.toString()),
                  style: const TextStyle(fontSize: 14, color: Colors.white),
                ),
              );
            }).toList(),
            onChanged: onChanged,
            underline: const SizedBox(),
            icon: const Icon(Icons.keyboard_arrow_down, size: 18),
            dropdownColor: Colors.grey[900],
          ),
        ),
      ],
    );
  }

  Widget _buildResultsGrid(
    BuildContext context,
    List<ItemModel> items,
    bool isMobile,
  ) {
    if (items.isEmpty) {
      return SliverToBoxAdapter(
        child: const Center(
          child: Column(
            children: [
              Icon(Icons.search_off, size: 64, color: Colors.grey),
              SizedBox(height: 16),
              Text(
                "No results found matching your filters.",
                style: TextStyle(color: Colors.grey),
              ),
            ],
          ),
        ),
      );
    }

    return SliverGrid(
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: isMobile
            ? 2
            : (MediaQuery.of(context).size.width > 1200 ? 6 : 4),
        crossAxisSpacing: 16,
        mainAxisSpacing: 24,
        childAspectRatio: 0.7,
      ),
      delegate: SliverChildBuilderDelegate(
        (context, index) => ItemCard(item: items[index]),
        childCount: items.length,
      ),
    );
  }

  Widget _buildPagination(
    BuildContext context,
    WidgetRef ref,
    filter,
    int totalCount,
  ) {
    final totalPages = (totalCount / filter.pageSize).ceil();
    if (totalPages <= 1) return const SizedBox();

    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        IconButton(
          onPressed: filter.page > 1
              ? () => ref
                    .read(itemFilterProvider.notifier)
                    .setPage(filter.page - 1)
              : null,
          icon: const Icon(Icons.chevron_left),
        ),
        const SizedBox(width: 16),
        Wrap(
          children: List.generate(totalPages, (index) {
            final pageNum = index + 1;
            final isCurrent = pageNum == filter.page;
            return Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4.0),
              child: InkWell(
                onTap: () =>
                    ref.read(itemFilterProvider.notifier).setPage(pageNum),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 8,
                  ),
                  decoration: BoxDecoration(
                    color: isCurrent ? Colors.red : Colors.transparent,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(
                      color: isCurrent ? Colors.red : Colors.white10,
                    ),
                  ),
                  child: Text(
                    pageNum.toString(),
                    style: TextStyle(
                      color: isCurrent ? Colors.white : Colors.grey,
                      fontWeight: isCurrent
                          ? FontWeight.bold
                          : FontWeight.normal,
                    ),
                  ),
                ),
              ),
            );
          }),
        ),
        const SizedBox(width: 16),
        IconButton(
          onPressed: filter.page < totalPages
              ? () => ref
                    .read(itemFilterProvider.notifier)
                    .setPage(filter.page + 1)
              : null,
          icon: const Icon(Icons.chevron_right),
        ),
      ],
    );
  }
}
