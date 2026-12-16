import 'package:easy_localization/easy_localization.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../app/helpers/error_widget.dart';
import '../../app/helpers/loading_widget.dart';
import '../../app/theme/app_theme.dart';
import '../../const/items_categories.dart';
import '../../model/item_model.dart';
import '../../providers/cart/cart_provider.dart';

class CartDetailsScreen extends ConsumerStatefulWidget {
  const CartDetailsScreen({super.key});

  @override
  ConsumerState<CartDetailsScreen> createState() => _CartDetailsScreenState();
}

class _CartDetailsScreenState extends ConsumerState<CartDetailsScreen> {
  final _scrollController = ScrollController();

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  void _setPage(int page) {
    ref.read(cartPageProvider.notifier).state = page;
    if (_scrollController.hasClients) {
      _scrollController.animateTo(
        0,
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeOut,
      );
    }
  }

  void _setCategoryFilter(String? category) {
    ref.read(cartCategoryFilterProvider.notifier).state = category;
    ref.read(cartPageProvider.notifier).state = 1;
    if (_scrollController.hasClients) {
      _scrollController.jumpTo(0);
    }
  }

  @override
  Widget build(BuildContext context) {
    final idsAsync = ref.watch(cartIdsProvider);
    final itemsAsync = ref.watch(paginatedCartProvider);
    final totalCount = ref.watch(cartCountProvider);
    final filteredCount = ref.watch(cartFilteredCountProvider);
    final categoryFilter = ref.watch(cartCategoryFilterProvider);
    final categorySummary =
        ref.watch(cartCategorySummaryProvider).value ?? [];
    final currentPage = ref.watch(cartPageProvider);
    final isMobile = MediaQuery.of(context).size.width < 700;
    final totalPages = (filteredCount / cartPageSize).ceil();

    // Clamp the current page whenever the filtered result set shrinks
    // (items removed, or a category filter selected with fewer items).
    ref.listen<int>(cartFilteredCountProvider, (previous, next) {
      if (next == 0) return;
      final pages = (next / cartPageSize).ceil();
      final page = ref.read(cartPageProvider);
      if (page > pages) {
        ref.read(cartPageProvider.notifier).state = pages;
      }
    });

    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bgColor = isDark
        ? AppColors.darkBackground
        : AppColors.lightBackground;
    final textPrimary = isDark
        ? AppColors.darkTextPrimary
        : AppColors.lightTextPrimary;
    final textSecondary = isDark
        ? AppColors.darkTextSecondary
        : AppColors.lightTextSecondary;
    final surfaceColor = isDark
        ? AppColors.darkSurface
        : AppColors.lightSurface;
    final borderColor = isDark ? AppColors.darkBorder : AppColors.lightBorder;

    return Scaffold(
      backgroundColor: bgColor,
      body: CustomScrollView(
        controller: _scrollController,
        slivers: [
          SliverPadding(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
            sliver: SliverToBoxAdapter(
              child: idsAsync.when(
                loading: () => const Center(child: CircularProgressIndicator()),
                error: (error, s) => Center(child: Text('Error: $error')),
                data: (ids) => Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        IconButton(
                          onPressed: () => context.pop(),
                          icon: Icon(
                            Icons.arrow_back_ios_new_rounded,
                            color: textPrimary,
                          ),
                          tooltip: 'cart.back'.tr(),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          'cart.shopping_cart'.tr(),
                          style: AppTextStyles.headlineSmall.copyWith(
                            color: textPrimary,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const Spacer(),
                        if (ids.isNotEmpty)
                          TextButton.icon(
                            onPressed: () =>
                                _showClearConfirmation(context, ref),
                            icon: const Icon(
                              Icons.delete_sweep_outlined,
                              color: Colors.redAccent,
                              size: 20,
                            ),
                            label: Text(
                              'cart.clear_cart'.tr(),
                              style: TextStyle(color: Colors.redAccent),
                            ),
                            style: TextButton.styleFrom(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 16,
                                vertical: 8,
                              ),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(8),
                              ),
                            ),
                          ),
                      ],
                    ),
                    if (ids.isNotEmpty && categorySummary.isNotEmpty) ...[
                      const SizedBox(height: 20),
                      _buildCategoryChips(
                        categorySummary: categorySummary,
                        selected: categoryFilter,
                        totalCount: totalCount,
                        surfaceColor: surfaceColor,
                        borderColor: borderColor,
                        textPrimary: textPrimary,
                      ),
                    ],
                    const SizedBox(height: 24),
                    if (ids.isEmpty) _buildEmptyState(textSecondary),
                    if (ids.isNotEmpty && filteredCount == 0)
                      _buildNoResultsForCategory(textSecondary),
                  ],
                ),
              ),
            ),
          ),
          idsAsync.when(
            data: (ids) {
              if (ids.isEmpty || filteredCount == 0) {
                return const SliverToBoxAdapter();
              }
              return itemsAsync.when(
                data: (items) => SliverMainAxisGroup(
                  slivers: [
                    SliverPadding(
                      padding: const EdgeInsets.symmetric(horizontal: 24),
                      sliver: _buildItemsList(
                        context,
                        ref,
                        items,
                        surfaceColor,
                        borderColor,
                        textPrimary,
                        textSecondary,
                      ),
                    ),
                    if (filteredCount > cartPageSize)
                      SliverPadding(
                        padding: const EdgeInsets.symmetric(vertical: 32),
                        sliver: SliverToBoxAdapter(
                          child: _buildPagination(
                            currentPage: currentPage,
                            totalPages: totalPages,
                            isMobile: isMobile,
                          ),
                        ),
                      ),
                  ],
                ),
                loading: () => const SliverToBoxAdapter(child: LoadingIcon()),
                error: (e, s) => const SliverToBoxAdapter(child: ErrorIcon()),
              );
            },
            error: (e, s) => const SliverToBoxAdapter(),
            loading: () => const SliverToBoxAdapter(),
          ),
          const SliverToBoxAdapter(child: SizedBox(height: 32)),
        ],
      ),
    );
  }

  Widget _buildCategoryChips({
    required List<CartCategorySummary> categorySummary,
    required String? selected,
    required int totalCount,
    required Color surfaceColor,
    required Color borderColor,
    required Color textPrimary,
  }) {
    final isArabic = context.locale.languageCode == 'ar';
    
    return SizedBox(
      height: 36,
      child: ListView(
        scrollDirection: Axis.horizontal,
        children: [
          _CategoryChip(
            label: 'cart.all'.tr(),
            count: totalCount,
            selected: selected == null,
            surfaceColor: surfaceColor,
            borderColor: borderColor,
            textPrimary: textPrimary,
            onTap: () => _setCategoryFilter(null),
          ),
          for (final c in categorySummary)
            Padding(
              padding: const EdgeInsets.only(left: 8),
              child: _CategoryChip(
                label: _getCategoryName(c.category, isArabic),
                count: c.itemCount,
                selected: selected == c.category,
                surfaceColor: surfaceColor,
                borderColor: borderColor,
                textPrimary: textPrimary,
                onTap: () => _setCategoryFilter(c.category),
              ),
            ),
        ],
      ),
    );
  }

  String _getCategoryName(String category, bool isArabic) {
    try {
      final cat = ItemsCategories.values.firstWhere(
        (e) => e.name == category,
        orElse: () => ItemsCategories.arabicMovies,
      );
      return isArabic ? cat.nameAr : cat.nameEn;
    } catch (_) {
      return category;
    }
  }

  Widget _buildPagination({
    required int currentPage,
    required int totalPages,
    required bool isMobile,
  }) {
    return Column(
      children: [
        Text(
          'find.page_info'.tr(
            args: [currentPage.toString(), totalPages.toString()],
          ),
          style: const TextStyle(
            fontSize: 12,
            letterSpacing: 1,
            fontWeight: FontWeight.w500,
          ),
        ),
        const SizedBox(height: 16),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (!isMobile)
              IconButton(
                onPressed: currentPage > 1 ? () => _setPage(1) : null,
                icon: const Icon(Icons.first_page_rounded, size: 20),
                tooltip: 'find.first_page'.tr(),
              ),
            IconButton(
              onPressed: currentPage > 1
                  ? () => _setPage(currentPage - 1)
                  : null,
              icon: const Icon(Icons.chevron_left_rounded, size: 20),
              tooltip: 'find.prev_page'.tr(),
            ),
            const SizedBox(width: 8),
            IconButton(
              onPressed: currentPage < totalPages
                  ? () => _setPage(currentPage + 1)
                  : null,
              icon: const Icon(Icons.chevron_right_rounded, size: 20),
              tooltip: 'find.next_page'.tr(),
            ),
            if (!isMobile)
              IconButton(
                onPressed: currentPage < totalPages
                    ? () => _setPage(totalPages)
                    : null,
                icon: const Icon(Icons.last_page_rounded, size: 20),
                tooltip: 'find.last_page'.tr(),
              ),
          ],
        ),
      ],
    );
  }

  Widget _buildEmptyState(Color textSecondary) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 80),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.shopping_basket_outlined,
              size: 100,
              color: textSecondary.withValues(alpha: 0.3),
            ),
            const SizedBox(height: 24),
            Text(
              'cart.empty_title'.tr(),
              style: AppTextStyles.bodyLarge.copyWith(
                color: textSecondary,
                fontSize: 20,
              ),
            ),
            const SizedBox(height: 12),
            Text(
              'cart.empty_subtitle'.tr(),
              style: AppTextStyles.bodyMedium.copyWith(
                color: textSecondary.withValues(alpha: 0.6),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildNoResultsForCategory(Color textSecondary) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 60),
        child: Text(
          'cart.no_items_in_category'.tr(),
          style: AppTextStyles.bodyMedium.copyWith(color: textSecondary),
        ),
      ),
    );
  }

  Widget _buildItemsList(
      BuildContext context,
      WidgetRef ref,
      List<ItemModel> items,
      Color surfaceColor,
      Color borderColor,
      Color textPrimary,
      Color textSecondary,
      ) {
    final width = MediaQuery.of(context).size.width;

    int crossAxisCount = 2;
    if (width > 1600) {
      crossAxisCount = 7;
    } else if (width > 1200) {
      crossAxisCount = 6;
    } else if (width > 900) {
      crossAxisCount = 5;
    } else if (width > 700) {
      crossAxisCount = 4;
    } else if (width > 500) {
      crossAxisCount = 3;
    }

    return SliverGrid(
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: crossAxisCount,
        crossAxisSpacing: 8,
        mainAxisSpacing: 12,
        childAspectRatio: 0.7,
      ),
      delegate: SliverChildBuilderDelegate((context, index) {
        final item = items[index];
        return RepaintBoundary(
          child: MouseRegion(
            cursor: SystemMouseCursors.click,
            child: Container(
              decoration: BoxDecoration(
                color: surfaceColor,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: borderColor, width: 0.5),
              ),
              clipBehavior: Clip.antiAlias,
              child: Stack(
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        flex: 3,
                        child: Stack(
                          children: [
                            Image.network(
                              item.image,
                              width: double.infinity,
                              height: double.infinity,
                              fit: BoxFit.cover,
                              errorBuilder: (_, _, _) => Container(
                                color: borderColor.withValues(alpha: 0.2),
                                child: const Center(
                                  child: Icon(Icons.movie_outlined, size: 24),
                                ),
                              ),
                            ),
                            Positioned.fill(
                              child: Container(
                                decoration: BoxDecoration(
                                  gradient: LinearGradient(
                                    begin: Alignment.topCenter,
                                    end: Alignment.bottomCenter,
                                    colors: [
                                      Colors.black.withValues(alpha: 0.3),
                                      Colors.transparent,
                                    ],
                                    stops: const [0.0, 0.3],
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      Expanded(
                        flex: 1,
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 6,
                            vertical: 4,
                          ),
                          child: SingleChildScrollView(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Text(
                                  item.title,
                                  style: AppTextStyles.bodyLarge.copyWith(
                                    color: textPrimary,
                                    fontWeight: FontWeight.bold,
                                  ),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  '${item.year} • ${item.category}',
                                  style: TextStyle(
                                    color: textSecondary,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                  maxLines: 1,
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  _formatSize(item.size),
                                  style: TextStyle(
                                    color: AppColors.primary,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                  Positioned(
                    top: 4,
                    right: 4,
                    child: GestureDetector(
                      onTap: () {
                        ref.read(cartControllerProvider).removeItem(item.id);
                      },
                      child: Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: Colors.red.withValues(alpha: 0.8),
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.delete_forever_rounded,
                          color: Colors.white,
                          size: 18,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      }, childCount: items.length),
    );
  }

  String _formatSize(double sizeInGB) {
    return '${sizeInGB.toStringAsFixed(1)} GB';
  }

  void _showClearConfirmation(BuildContext context, WidgetRef ref) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppColors.darkSurface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Text(
          'cart.clear_confirm_title'.tr(),
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
        content: Text(
          'cart.clear_confirm_message'.tr(),
          style: TextStyle(color: AppColors.darkTextSecondary),
        ),
        actions: [
          TextButton(
            onPressed: () => context.pop(),
            child: Text(
              'cart.keep_items'.tr(),
              style: TextStyle(color: Colors.grey),
            ),
          ),
          ElevatedButton(
            onPressed: () {
              ref.read(cartControllerProvider).clearCart();
              context.pop();
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.redAccent,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
            child: Text('cart.clear_all'.tr()),
          ),
        ],
      ),
    );
  }
}

class _CategoryChip extends StatelessWidget {
  final String label;
  final int count;
  final bool selected;
  final Color surfaceColor;
  final Color borderColor;
  final Color textPrimary;
  final VoidCallback onTap;

  const _CategoryChip({
    required this.label,
    required this.count,
    required this.selected,
    required this.surfaceColor,
    required this.borderColor,
    required this.textPrimary,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          color: selected ? AppColors.primary : surfaceColor,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: selected ? AppColors.primary : borderColor,
            width: 1,
          ),
        ),
        child: Text(
          '$label ($count)',
          style: TextStyle(
            color: selected ? Colors.white : textPrimary,
            fontWeight: FontWeight.w600,
            fontSize: 13,
          ),
        ),
      ),
    );
  }
}