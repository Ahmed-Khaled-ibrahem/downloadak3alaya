import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../app/helpers/loading_widget.dart';
import '../../app/theme/app_theme.dart';
import '../../const/items_categories.dart';
import '../../const/items_qualities.dart';
import '../../const/items_subcategories.dart';
import '../../model/item_filter.dart';
import '../../model/item_model.dart';
import '../../providers/items/filter_provider.dart';
import '../../providers/items/filtered_items_provider.dart';
import '../cart/floating_cart_button.dart';
import '../footer/footer.dart';
import '../nav_bar/nav_bar.dart';
import '../home/widgets/movie_card.dart';

class FindScreen extends ConsumerStatefulWidget {
  const FindScreen({super.key});

  @override
  ConsumerState<FindScreen> createState() => _FindScreenState();
}

class _FindScreenState extends ConsumerState<FindScreen> {
  late TextEditingController _searchController;

  @override
  void initState() {
    super.initState();
    _searchController = TextEditingController();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    
    // Always sync from URL parameters to ensure state matches URL
    final uri = GoRouterState.of(context).uri;
    final urlFilter = ItemFilter.fromUri(uri);
    
    // Delay provider modification to avoid lifecycle error
    Future.microtask(() {
      ref.read(itemFilterProvider.notifier).setFromUrl(urlFilter);
      _searchController.text = urlFilter.search;
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final isMobile = screenWidth < 700;

    return Scaffold(
      body: Stack(
        children: [
          RefreshIndicator(
            onRefresh: () async {
              ref.invalidate(paginatedFindProvider);
            },
            child: CustomScrollView(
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
                        'find.title'.tr(),
                        textAlign: TextAlign.center,
                        style: Theme.of(context).textTheme.displayMedium
                            ?.copyWith(
                              fontSize: isMobile ? 28 : 40,
                              fontWeight: FontWeight.bold,
                            ),
                      ),
                      const SizedBox(height: 32),
                      RepaintBoundary(
                        child: Consumer(
                          builder: (context, ref, child) {
                            final filter = ref.watch(itemFilterProvider);
                            // Sync controller if provider changed externally (e.g. reset)
                            if (_searchController.text != filter.search) {
                              _searchController.text = filter.search;
                            }
                            return _buildFilters(
                              context,
                              ref,
                              filter,
                              isMobile,
                            );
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
                            _buildResultsGrid(context, items, isMobile, screenWidth),
                        loading: () => const SliverFillRemaining(
                          hasScrollBody: false,
                          child: LoadingIcon(),
                        ),
                        error: (e, s) => SliverToBoxAdapter(
                          child: Center(child: Text("Error")),
                        ),
                      );
                    },
                  ),
                ),
                SliverPadding(
                  padding: const EdgeInsets.symmetric(vertical: 48),
                  sliver: SliverToBoxAdapter(
                    child: RepaintBoundary(
                      child: Consumer(
                        builder: (context, ref, child) {
                          final countAsync = ref.watch(totalItemsCountProvider);
                          final filter = ref.watch(itemFilterProvider);
                          return countAsync.when(
                            data: (count) =>
                                _buildPagination(context, ref, filter, count, screenWidth),
                            loading: () => const SizedBox(),
                            error: (e, s) => const SizedBox(),
                          );
                        },
                      ),
                    ),
                  ),
                ),
                const SliverToBoxAdapter(child: WebsiteFooter()),
              ],
            ),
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
    dynamic itemFilter,
    bool isMobile,
  ) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: AppColors.darkSurface.withOpacity(0.6),
        borderRadius: BorderRadius.circular(28),
        border: Border.all(color: AppColors.darkBorder.withOpacity(0.5)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.2),
            blurRadius: 20,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Column(
        children: [
          // Search Bar Row
          Row(
            children: [
              Expanded(
                child: Container(
                  decoration: BoxDecoration(
                    color: Colors.black.withOpacity(0.2),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: TextField(
                    controller: _searchController,
                    onSubmitted: (v) {
                      final currentSearch = ref.read(itemFilterProvider).search;
                      if (v.trim() != currentSearch) {
                        ref.read(itemFilterProvider.notifier).setSearch(v);
                        // Update URL after search
                        final filter = ref.read(itemFilterProvider);
                        final queryParams = filter.toQueryParams();
                        context.goNamed('find', queryParameters: queryParams);
                      }
                    },
                    style: const TextStyle(color: Colors.white),
                    decoration: InputDecoration(
                      hintText: 'find.search_hint'.tr(),
                      hintStyle: TextStyle(
                        color: Colors.white.withOpacity(0.3),
                      ),
                      prefixIcon: Icon(
                        Icons.search_rounded,
                        color: AppColors.primary,
                        size: 22,
                      ),
                      suffixIcon: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          if (_searchController.text.isNotEmpty)
                            IconButton(
                              icon: const Icon(Icons.close_rounded, size: 20),
                              onPressed: () {
                                _searchController.clear();
                                if (ref.read(itemFilterProvider).search != "") {
                                  ref
                                      .read(itemFilterProvider.notifier)
                                      .setSearch("");
                                  // Update URL after clearing search
                                  final filter = ref.read(itemFilterProvider);
                                  final queryParams = filter.toQueryParams();
                                  context.goNamed('find', queryParameters: queryParams);
                                }
                              },
                            ),
                          IconButton(
                            icon: const Icon(
                              Icons.arrow_forward_rounded,
                              size: 20,
                            ),
                            onPressed: () {
                              final currentSearch = ref
                                  .read(itemFilterProvider)
                                  .search;
                              final newSearch = _searchController.text;
                              if (newSearch.trim() != currentSearch) {
                                ref
                                    .read(itemFilterProvider.notifier)
                                    .setSearch(newSearch);
                                // Update URL after search
                                final filter = ref.read(itemFilterProvider);
                                final queryParams = filter.toQueryParams();
                                context.goNamed('find', queryParameters: queryParams);
                              }
                            },
                            color: AppColors.primary,
                          ),
                          const SizedBox(width: 8),
                        ],
                      ),
                      filled: true,
                      fillColor: Colors.transparent,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(16),
                        borderSide: BorderSide.none,
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(16),
                        borderSide: BorderSide.none,
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(16),
                        borderSide: BorderSide(
                          color: AppColors.primary.withOpacity(0.5),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              if (!isMobile) ...[
                const SizedBox(width: 16),
                _buildActionButton(
                  icon: Icons.refresh_rounded,
                  label: 'find.reset'.tr(),
                  onPressed: () {
                    ref.read(itemFilterProvider.notifier).reset();
                    // Update URL after reset
                    final filter = ref.read(itemFilterProvider);
                    final queryParams = filter.toQueryParams();
                    context.goNamed('find', queryParameters: queryParams);
                  },
                  color: Colors.white.withOpacity(0.05),
                  textColor: Colors.white70,
                ),
              ],
            ],
          ),
          const SizedBox(height: 24),
          // Advanced Filters Grid
          _buildFiltersGrid(context, ref, itemFilter, isMobile),
          if (isMobile) ...[
            const SizedBox(height: 16),
            _buildActionButton(
              icon: Icons.refresh_rounded,
              label: 'find.reset_all'.tr(),
              onPressed: () {
                ref.read(itemFilterProvider.notifier).reset();
                // Update URL after reset
                final filter = ref.read(itemFilterProvider);
                final queryParams = filter.toQueryParams();
                context.goNamed('find', queryParameters: queryParams);
              },
              color: Colors.white.withOpacity(0.05),
              textColor: Colors.white70,
              isFullWidth: true,
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildFiltersGrid(
    BuildContext context,
    WidgetRef ref,
    dynamic itemFilter,
    bool isMobile,
  ) {
    final isTablet = !isMobile && MediaQuery.of(context).size.width < 1100;

    int crossAxisCount = isMobile
        ? 1
        : isTablet
        ? 2
        : 4;

    // Calculate card width based on spacing and count
    const spacing = 16.0;
    final totalSpacing = spacing * (crossAxisCount - 1);
    final width = MediaQuery.of(context).size.width - (isMobile ? 32 : 128);
    final cardWidth = (width - totalSpacing) / crossAxisCount;

    // Fix height per card, derive ratio from it
    const cardHeight = 64.0;
    final ratio = cardWidth / cardHeight;

    return GridView.count(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      crossAxisCount: crossAxisCount,
      crossAxisSpacing: spacing,
      mainAxisSpacing: spacing,
      childAspectRatio: ratio,
      children: [
        _buildFilterCard<String?>(
          context: context,
          label: 'find.filter_category'.tr(),
          icon: Icons.category_rounded,
          value: itemFilter.category,
          items: [null, ...ItemsCategories.values.map((e) => e.name)],
          onChanged: (v) {
            ref.read(itemFilterProvider.notifier).setCategory(v);
            // Update URL after category change
            final filter = ref.read(itemFilterProvider);
            final queryParams = filter.toQueryParams();
            context.goNamed('find', queryParameters: queryParams);
          },
          itemLabel: (v) {
            final cat = ItemsCategories.values.firstWhere(
              (e) => e.name == v,
            );
            return context.locale.languageCode == 'ar'
                ? cat.nameAr
                : cat.nameEn;
          },
        ),
        _buildFilterCard<String?>(
          context: context,
          label: 'find.filter_sub_category'.tr(),
          icon: Icons.movie_filter_rounded,
          value: itemFilter.subCategory,
          items: [
            null,
            ...ItemsSubCategories.values.map((e) => e.name),
          ],
          onChanged: (v) {
            ref.read(itemFilterProvider.notifier).setSubCategory(v);
            // Update URL after subcategory change
            final filter = ref.read(itemFilterProvider);
            final queryParams = filter.toQueryParams();
            context.goNamed('find', queryParameters: queryParams);
          },
          itemLabel: (v) {
            final sub = ItemsSubCategories.values.firstWhere(
              (e) => e.name == v,
            );
            return context.locale.languageCode == 'ar'
                ? sub.nameAr
                : sub.nameEn;
          },
        ),
        _buildFilterCard<String?>(
          context: context,
          label: 'find.filter_quality'.tr(),
          icon: Icons.high_quality_rounded,
          value: itemFilter.quality,
          items: [null, ...ItemQuality.values.map((e) => e.name)],
          onChanged: (v) {
            ref.read(itemFilterProvider.notifier).setQuality(v);
            // Update URL after quality change
            final filter = ref.read(itemFilterProvider);
            final queryParams = filter.toQueryParams();
            context.goNamed('find', queryParameters: queryParams);
          },
          itemLabel: (v) {
            final q = ItemQuality.values.firstWhere(
              (e) => e.name == v,
            );
            return context.locale.languageCode == 'ar'
                ? q.nameAr
                : q.nameEn;
          },
        ),
        _buildSortCard(context, ref, itemFilter),
      ],
    );
  }

  Widget _buildFilterCard<T>({
    required BuildContext context,
    required String label,
    required IconData icon,
    required T value,
    required List<T> items,
    required void Function(T?) onChanged,
    String Function(T)? itemLabel,
  }) {
    final isActive = value != null;
    final displayValue = value == null
        ? 'find.filter_all'.tr()
        : (itemLabel != null ? itemLabel(value) : value.toString());

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: () => _showSelectionDialog<T>(
          context: context,
          title: label,
          items: items,
          selectedValue: value,
          onChanged: onChanged,
          itemLabel: itemLabel,
        ),
        borderRadius: BorderRadius.circular(16),
        child: Container(
          decoration: BoxDecoration(
            color: isActive
                ? AppColors.primary.withOpacity(0.1)
                : Colors.white.withOpacity(0.03),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: isActive
                  ? AppColors.primary.withOpacity(0.3)
                  : Colors.white.withOpacity(0.05),
            ),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          child: Row(
            children: [
              Icon(
                icon,
                size: 20,
                color: isActive
                    ? AppColors.primary
                    : Colors.white.withOpacity(0.4),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      label.toUpperCase(),
                      style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                        color: Colors.white.withOpacity(0.4),
                        letterSpacing: 0.5,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            displayValue,
                            style: const TextStyle(
                              fontSize: 13,
                              color: Colors.white,
                              fontWeight: FontWeight.w500,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        Icon(
                          Icons.keyboard_arrow_down_rounded,
                          size: 16,
                          color: isActive
                              ? AppColors.primary
                              : Colors.white.withOpacity(0.3),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSortCard(
    BuildContext context,
    WidgetRef ref,
    dynamic itemFilter,
  ) {
    final displayValue = () {
      switch (itemFilter.sortBy) {
        case 'title':
          return 'find.sort_name'.tr();
        case 'rate':
          return 'find.sort_rate'.tr();
        case 'year':
          return 'find.sort_year'.tr();
        case 'size':
          return 'find.sort_size'.tr();
        default:
          return 'find.sort_date'.tr();
      }
    }();

    return Container(
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.03),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white.withOpacity(0.05)),
      ),
      child: Row(
        children: [
          Expanded(
            child: Material(
              color: Colors.transparent,
              child: InkWell(
                onTap: () => _showSelectionDialog<String>(
                  context: context,
                  title: 'find.sort_by'.tr(),
                  items: const ['title', 'size', 'year', 'added_at', 'rate'],
                  selectedValue: itemFilter.sortBy,
                  onChanged: (v) {
                    ref.read(itemFilterProvider.notifier).setSortBy(v!);
                    // Update URL after sort change
                    final filter = ref.read(itemFilterProvider);
                    final queryParams = filter.toQueryParams();
                    context.goNamed('find', queryParameters: queryParams);
                  },
                  itemLabel: (v) {
                    switch (v) {
                      case 'title':
                        return 'find.sort_name'.tr();
                      case 'rate':
                        return 'find.sort_rate'.tr();
                      case 'year':
                        return 'find.sort_year'.tr();
                      case 'size':
                        return 'find.sort_size'.tr();
                      default:
                        return 'find.sort_date'.tr();
                    }
                  },
                ),
                borderRadius: const BorderRadius.horizontal(
                  left: Radius.circular(16),
                ),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 8,
                  ),
                  child: Row(
                    children: [
                      Icon(
                        Icons.sort_rounded,
                        size: 20,
                        color: Colors.white.withOpacity(0.4),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              'find.sort_by'.tr().toUpperCase(),
                              style: TextStyle(
                                fontSize: 10,
                                fontWeight: FontWeight.bold,
                                color: Colors.white.withOpacity(0.4),
                                letterSpacing: 0.5,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              displayValue,
                              style: const TextStyle(
                                fontSize: 13,
                                color: Colors.white,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
          IconButton(
            visualDensity: VisualDensity.compact,
            onPressed: () {
              ref.read(itemFilterProvider.notifier).toggleSort();
              // Update URL after sort toggle
              final filter = ref.read(itemFilterProvider);
              final queryParams = filter.toQueryParams();
              context.goNamed('find', queryParameters: queryParams);
            },
            icon: Icon(
              itemFilter.sortAsc
                  ? Icons.arrow_upward_rounded
                  : Icons.arrow_downward_rounded,
              size: 16,
              color: AppColors.primary,
            ),
          ),
          const SizedBox(width: 4),
        ],
      ),
    );
  }

  void _showSelectionDialog<T>({
    required BuildContext context,
    required String title,
    required List<T> items,
    required T selectedValue,
    required void Function(T?) onChanged,
    String Function(T)? itemLabel,
  }) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppColors.darkSurfaceRaised,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        titlePadding: const EdgeInsets.fromLTRB(24, 24, 24, 8),
        title: Row(
          children: [
            Text(
              'find.select'.tr(args: [title]),
              style: AppTextStyles.headlineSmall.copyWith(color: Colors.white),
            ),
            const Spacer(),
            IconButton(
              onPressed: () => context.pop(),
              icon: const Icon(Icons.close_rounded, size: 20),
            ),
          ],
        ),
        contentPadding: const EdgeInsets.symmetric(vertical: 8),
        content: SizedBox(
          width: 400,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Divider(height: 1),
              ConstrainedBox(
                constraints: BoxConstraints(
                  maxHeight: MediaQuery.of(context).size.height * 0.6,
                ),
                child: ListView.builder(
                  shrinkWrap: true,
                  itemCount: items.length,
                  itemBuilder: (context, index) {
                    final item = items[index];
                    final isSelected = item == selectedValue;
                    final label = item == null
                        ? 'find.filter_all'.tr()
                        : (itemLabel != null
                              ? itemLabel(item)
                              : item.toString());

                    return ListTile(
                      onTap: () {
                        onChanged(item);
                        context.pop();
                      },
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 24,
                      ),
                      leading: Icon(
                        isSelected
                            ? Icons.radio_button_checked_rounded
                            : Icons.radio_button_off_rounded,
                        color: isSelected ? AppColors.primary : Colors.white24,
                        size: 20,
                      ),
                      title: Text(
                        label,
                        style: TextStyle(
                          color: isSelected ? Colors.white : Colors.white70,
                          fontWeight: isSelected
                              ? FontWeight.bold
                              : FontWeight.normal,
                        ),
                      ),
                      trailing: isSelected
                          ? const Icon(
                              Icons.check_rounded,
                              color: AppColors.primary,
                              size: 20,
                            )
                          : null,
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildActionButton({
    required IconData icon,
    required String label,
    required VoidCallback onPressed,
    required Color color,
    required Color textColor,
    bool isFullWidth = false,
  }) {
    return SizedBox(
      width: isFullWidth ? double.infinity : null,
      height: 48,
      child: ElevatedButton.icon(
        onPressed: onPressed,
        icon: Icon(icon, size: 18),
        label: Text(label),
        style: ElevatedButton.styleFrom(
          backgroundColor: color,
          foregroundColor: textColor,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 20),
        ),
      ),
    );
  }

  Widget _buildResultsGrid(
    BuildContext context,
    List<ItemModel> items,
    bool isMobile,
    double screenWidth,
  ) {
    if (items.isEmpty) {
      return SliverToBoxAdapter(
        child: Center(
          child: Column(
            children: [
              const Icon(Icons.search_off, size: 64, color: Colors.grey),
              const SizedBox(height: 16),
              Text(
                'find.no_results'.tr(),
                style: const TextStyle(color: Colors.grey),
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
            : (screenWidth > 1200 ? 6 : 4),
        crossAxisSpacing: 16,
        mainAxisSpacing: 24,
        childAspectRatio: 0.7,
      ),
      delegate: SliverChildBuilderDelegate(
        (context, index) => RepaintBoundary(
          child: ItemCard(item: items[index]),
        ),
        childCount: items.length,
      ),
    );
  }

  Widget _buildPagination(
    BuildContext context,
    WidgetRef ref,
    filter,
    int totalCount,
    double screenWidth,
  ) {
    final totalPages = (totalCount / filter.pageSize).ceil();
    if (totalPages <= 1) return const SizedBox();

    final currentPage = filter.page;
    final isMobile = screenWidth < 600;

    // Logic to determine which pages to show
    List<int?> pages = [];
    const int maxVisiblePages = 5;

    if (totalPages <= maxVisiblePages) {
      for (int i = 1; i <= totalPages; i++) {
        pages.add(i);
      }
    } else {
      pages.add(1);

      int start = currentPage - 1;
      int end = currentPage + 1;

      if (currentPage <= 2) {
        start = 2;
        end = 3;
      } else if (currentPage >= totalPages - 1) {
        start = totalPages - 2;
        end = totalPages - 1;
      }

      if (start > 2) pages.add(null); // ellipsis

      for (int i = start; i <= end; i++) {
        if (i > 1 && i < totalPages) pages.add(i);
      }

      if (end < totalPages - 1) pages.add(null); // ellipsis

      pages.add(totalPages);
    }

    return Column(
      children: [
        // Page Info
        Text(
          'find.page_info'.tr(
            args: [currentPage.toString(), totalPages.toString()],
          ),
          style: TextStyle(
            fontSize: 12,
            letterSpacing: 1,
            fontWeight: FontWeight.w500,
          ),
        ),
        const SizedBox(height: 16),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // First Page
            if (!isMobile)
              _buildPaginationButton(
                icon: Icons.first_page_rounded,
                onPressed: currentPage > 1
                    ? () {
                        ref.read(itemFilterProvider.notifier).setPage(1);
                        // Update URL after page change
                        final filter = ref.read(itemFilterProvider);
                        final queryParams = filter.toQueryParams();
                        context.goNamed('find', queryParameters: queryParams);
                      }
                    : null,
                tooltip: 'find.first_page'.tr(),
              ),

            // Previous
            _buildPaginationButton(
              icon: Icons.chevron_left_rounded,
              onPressed: currentPage > 1
                  ? () {
                      ref.read(itemFilterProvider.notifier).setPage(currentPage - 1);
                      // Update URL after page change
                      final filter = ref.read(itemFilterProvider);
                      final queryParams = filter.toQueryParams();
                      context.goNamed('find', queryParameters: queryParams);
                    }
                  : null,
              tooltip: 'find.prev_page'.tr(),
            ),

            const SizedBox(width: 8),

            // Page Numbers
            Flexible(
              child: Wrap(
                spacing: 8,
                runSpacing: 8,
                alignment: WrapAlignment.center,
                children: pages.map((p) {
                  if (p == null) {
                    return Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 8,
                      ),
                      child: Text(
                        '...',
                        style: TextStyle(
                          color: Colors.white.withOpacity(0.3),
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    );
                  }
                  final isCurrent = p == currentPage;
                  return _buildPageNumber(
                    number: p,
                    isCurrent: isCurrent,
                    onTap: () {
                      ref.read(itemFilterProvider.notifier).setPage(p);
                      // Update URL after page change
                      final filter = ref.read(itemFilterProvider);
                      final queryParams = filter.toQueryParams();
                      context.goNamed('find', queryParameters: queryParams);
                    },
                  );
                }).toList(),
              ),
            ),

            const SizedBox(width: 8),

            // Next
            _buildPaginationButton(
              icon: Icons.chevron_right_rounded,
              onPressed: currentPage < totalPages
                  ? () {
                      ref.read(itemFilterProvider.notifier).setPage(currentPage + 1);
                      // Update URL after page change
                      final filter = ref.read(itemFilterProvider);
                      final queryParams = filter.toQueryParams();
                      context.goNamed('find', queryParameters: queryParams);
                    }
                  : null,
              tooltip: 'find.next_page'.tr(),
            ),

            // Last Page
            if (!isMobile)
              _buildPaginationButton(
                icon: Icons.last_page_rounded,
                onPressed: currentPage < totalPages
                    ? () {
                        ref.read(itemFilterProvider.notifier).setPage(totalPages);
                        // Update URL after page change
                        final filter = ref.read(itemFilterProvider);
                        final queryParams = filter.toQueryParams();
                        context.goNamed('find', queryParameters: queryParams);
                      }
                    : null,
                tooltip: 'find.last_page'.tr(),
              ),
          ],
        ),
      ],
    );
  }

  Widget _buildPaginationButton({
    required IconData icon,
    required VoidCallback? onPressed,
    required String tooltip,
  }) {
    return IconButton(
      onPressed: onPressed,
      icon: Icon(icon, size: 20),
      tooltip: tooltip,
      style: IconButton.styleFrom(
        // foregroundColor: Colors.white,
        // disabledForegroundColor: Colors.grey,
        // backgroundColor: Colors.white.withOpacity(0.05),
        padding: const EdgeInsets.all(8),
      ),
    );
  }

  Widget _buildPageNumber({
    required int number,
    required bool isCurrent,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: BoxDecoration(
          color: isCurrent ? AppColors.primary : Colors.white.withOpacity(0.03),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isCurrent
                ? AppColors.primary
                : Colors.white.withOpacity(0.1),
            width: 1,
          ),
          boxShadow: isCurrent
              ? [
                  BoxShadow(
                    color: AppColors.primary.withOpacity(0.3),
                    blurRadius: 10,
                    offset: const Offset(0, 4),
                  ),
                ]
              : [],
        ),
        child: Text(
          number.toString(),
          style: TextStyle(
            color: isCurrent ? Colors.white : Colors.black.withOpacity(0.7),
            fontWeight: isCurrent ? FontWeight.bold : FontWeight.normal,
            fontSize: 14,
          ),
        ),
      ),
    );
  }
}
