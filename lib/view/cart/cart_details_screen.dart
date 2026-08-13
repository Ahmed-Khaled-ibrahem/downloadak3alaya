import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../app/helpers/error_widget.dart';
import '../../app/helpers/loading_widget.dart';
import '../../app/theme/app_theme.dart';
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

  @override
  Widget build(BuildContext context) {
    final idsAsync = ref.watch(cartIdsProvider);
    final itemsAsync = ref.watch(paginatedCartProvider);
    final totalCount = ref.watch(cartCountProvider);
    final currentPage = ref.watch(cartPageProvider);
    final isMobile = MediaQuery.of(context).size.width < 700;
    final totalPages = (totalCount / cartPageSize).ceil();

    ref.listen<int>(cartCountProvider, (previous, next) {
      if (next == 0) return;
      final totalPages = (next / cartPageSize).ceil();
      final page = ref.read(cartPageProvider);
      if (page > totalPages) {
        ref.read(cartPageProvider.notifier).state = totalPages;
      }
    });

    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bgColor =
        isDark ? AppColors.darkBackground : AppColors.lightBackground;
    final textPrimary =
        isDark ? AppColors.darkTextPrimary : AppColors.lightTextPrimary;
    final textSecondary =
        isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary;
    final surfaceColor =
        isDark ? AppColors.darkSurface : AppColors.lightSurface;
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
                loading: () =>
                    const Center(child: CircularProgressIndicator()),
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
                    const SizedBox(height: 32),
                    if (ids.isEmpty) _buildEmptyState(textSecondary),
                  ],
                ),
              ),
            ),
          ),
          idsAsync.when(
            data: (ids) {
              if (ids.isEmpty) return const SliverToBoxAdapter();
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
                    if (totalCount > cartPageSize)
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
                loading: () => const SliverToBoxAdapter(
                  child: LoadingIcon(),
                ),
                error: (e, s) => const SliverToBoxAdapter(
                  child: ErrorIcon(),
                ),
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
                              cacheWidth: 200,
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
                        padding: const EdgeInsets.all(4),
                        decoration: BoxDecoration(
                          color: Colors.black.withValues(alpha: 0.6),
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.close_rounded,
                          color: Colors.white,
                          size: 14,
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
