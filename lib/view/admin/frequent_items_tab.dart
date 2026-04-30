import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../app/helpers/app_toast.dart';
import '../../model/item_model.dart';
import '../../providers/items/filtered_items_provider.dart';
import '../../providers/items/stream_items_provider.dart';
import '../../providers/items/filter_provider.dart';
import '../../repo/items_repo.dart';
import 'colors.dart';

class FrequentTab extends ConsumerStatefulWidget {
  const FrequentTab({super.key});

  @override
  ConsumerState<FrequentTab> createState() => _FrequentTabState();
}

class _FrequentTabState extends ConsumerState<FrequentTab> {
  late TextEditingController _searchCtrl;

  @override
  void initState() {
    super.initState();
    _searchCtrl = TextEditingController(text: ref.read(itemFilterProvider).search);
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final frequentItemsAsync = ref.watch(frequentItemsStreamProvider);
    final filter = ref.watch(itemFilterProvider);

    // Sync controller if search cleared elsewhere
    if (_searchCtrl.text != filter.search && filter.search.isEmpty) {
      _searchCtrl.clear();
    }

    return Padding(
      padding: const EdgeInsets.all(24.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildHeader(),
          const SizedBox(height: 24),
          Expanded(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Current Frequent Items
                Expanded(
                  flex: 3,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'admin.current_frequent'.tr(),
                        style: TextStyle(
                          fontFamily: 'DM Sans',
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                          color: AdminColors.textSecondary,
                          letterSpacing: 1,
                        ),
                      ),
                      const SizedBox(height: 16),
                      Expanded(
                        child: frequentItemsAsync.when(
                          data: (items) => _buildFrequentList(items, ref),
                          loading: () =>
                              const Center(child: CircularProgressIndicator()),
                          error: (e, _) => Center(child: Text('common.error'.tr(args: [e.toString()]))),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 32),
                // Search and Add Items
                Expanded(
                  flex: 2,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'admin.search_add'.tr(),
                        style: TextStyle(
                          fontFamily: 'DM Sans',
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                          color: AdminColors.textSecondary,
                          letterSpacing: 1,
                        ),
                      ),
                      const SizedBox(height: 16),
                      _buildSearchField(ref),
                      const SizedBox(height: 16),
                      Expanded(
                        child: _buildSearchResults(ref),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeader() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'admin.frequent_ordered'.tr(),
          style: TextStyle(
            fontFamily: 'Bebas Neue',
            fontSize: 24,
            color: AdminColors.textPrimary,
            letterSpacing: 1.5,
          ),
        ),
        Text(
          'admin.frequent_subtitle'.tr(),
          style: TextStyle(
            fontFamily: 'DM Sans',
            fontSize: 13,
            color: AdminColors.textSecondary,
          ),
        ),
      ],
    );
  }

  Widget _buildFrequentList(List<ItemModel> items, WidgetRef ref) {
    if (items.isEmpty) {
      return Container(
        width: double.infinity,
        decoration: BoxDecoration(
          color: AdminColors.surface,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: AdminColors.border),
        ),
        child: const Center(
          child: Text(
            'No frequent items yet.\nSearch and add items from the right panel.',
            textAlign: TextAlign.center,
            style: TextStyle(color: AdminColors.textDisabled),
          ),
        ),
      );
    }

    return ListView.separated(
      itemCount: items.length,
      separatorBuilder: (_, __) => const SizedBox(height: 8),
      itemBuilder: (context, index) {
        final item = items[index];
        return Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: AdminColors.surface,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: AdminColors.border),
          ),
          child: Row(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(6),
                child: Image.network(
                  item.image,
                  width: 40,
                  height: 56,
                  fit: BoxFit.cover,
                  errorBuilder: (_, __, ___) => const Icon(Icons.movie),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      item.title,
                      style: const TextStyle(
                        color: AdminColors.textPrimary,
                        fontWeight: FontWeight.w600,
                        fontSize: 14,
                      ),
                    ),
                    Text(
                      '${item.year} · ${item.category}',
                      style: const TextStyle(
                        color: AdminColors.textSecondary,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
              IconButton(
                onPressed: () async {
                  await ItemsRepository.removeFromFrequent(item.id);
                  AppToast.info('Removed from frequent items');
                  ref.invalidate(frequentItemsStreamProvider);
                },
                icon: const Icon(Icons.remove_circle_outline, color: AdminColors.error, size: 20),
                tooltip: 'Remove',
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildSearchField(WidgetRef ref) {
    return Container(
      decoration: BoxDecoration(
        color: AdminColors.surface,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: AdminColors.border),
      ),
      child: TextField(
        controller: _searchCtrl,
        onSubmitted: (v) {
          final current = ref.read(itemFilterProvider).search;
          if (v.trim() != current) {
            ref.read(itemFilterProvider.notifier).setSearch(v.trim());
          }
        },
        style: const TextStyle(color: Colors.black, fontSize: 13),
        decoration: InputDecoration(
          hintText: 'Search items to add...',
          hintStyle: const TextStyle(color: Colors.black54),
          prefixIcon:
              const Icon(Icons.search, color: Colors.black, size: 18),
          suffixIcon: _searchCtrl.text.isNotEmpty
              ? IconButton(
                  icon: const Icon(Icons.close_rounded,
                      size: 18, color: Colors.black),
                  onPressed: () {
                    _searchCtrl.clear();
                    if (ref.read(itemFilterProvider).search.isNotEmpty) {
                      ref.read(itemFilterProvider.notifier).setSearch("");
                    }
                    setState(() {});
                  },
                )
              : null,
          border: InputBorder.none,
          contentPadding: const EdgeInsets.symmetric(vertical: 12),
        ),
      ),
    );
  }

  Widget _buildSearchResults(WidgetRef ref) {
    final filter = ref.watch(itemFilterProvider);
    if (filter.search.isEmpty) {
      return const Center(
        child: Text(
          'Type to search items...',
          style: TextStyle(color: Colors.grey, fontSize: 13),
        ),
      );
    }

    final itemsAsync = ref.watch(paginatedFindProvider);
    final frequentItemsAsync = ref.watch(frequentItemsStreamProvider);

    return itemsAsync.when(
      data: (items) {
        if (items.isEmpty) return const Center(child: Text('No items found'));
        
        final frequentIds = frequentItemsAsync.whenOrNull(data: (list) => list.map((e) => e.id).toList()) ?? [];

        return ListView.separated(
          itemCount: items.length,
          separatorBuilder: (_, __) => const SizedBox(height: 8),
          itemBuilder: (context, index) {
            final item = items[index];
            final isAdded = frequentIds.contains(item.id);

            return Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: AdminColors.surfaceRaised,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(4),
                    child: Image.network(
                      item.image,
                      width: 32,
                      height: 44,
                      fit: BoxFit.cover,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      item.title,
                      style: const TextStyle(color: AdminColors.textPrimary, fontSize: 12, fontWeight: FontWeight.w500),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  IconButton(
                    onPressed: isAdded ? null : () async {
                      await ItemsRepository.addToFrequent(item.id);
                      AppToast.success('Added to frequent items');
                      ref.invalidate(frequentItemsStreamProvider);
                    },
                    icon: Icon(
                      isAdded ? Icons.check_circle : Icons.add_circle_outline,
                      color: isAdded ? AdminColors.success : AdminColors.primary,
                      size: 20,
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (e, _) => Center(child: Text('Error: $e')),
    );
  }
}
