import 'package:downloadak3alaya/core/theme/app_palette.dart';
import 'package:downloadak3alaya/core/widgets/empty_state.dart';
import 'package:downloadak3alaya/core/widgets/error_icon.dart';
import 'package:downloadak3alaya/core/widgets/loading_icon.dart';
import 'package:downloadak3alaya/core/widgets/page_header.dart';
import 'package:downloadak3alaya/core/widgets/pagination_bar.dart';
import 'package:downloadak3alaya/core/widgets/run_action.dart';
import 'package:downloadak3alaya/features/cart/presentation/providers/cart_provider.dart';
import 'package:downloadak3alaya/features/catalog/presentation/providers/category_page_notifier.dart';
import 'package:downloadak3alaya/features/catalog/presentation/widgets/category_filter_chips.dart';
import 'package:downloadak3alaya/features/catalog/presentation/widgets/poster_grid.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

/// Every item in the cart, by page and category.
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
    ref.read(cartPageProvider.notifier).setPage(page);
    _scrollController.animateTo(
      0,
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeOut,
    );
  }

  Future<void> _confirmClear() async {
    final cart = ref.read(cartProvider.notifier);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (_) => const _ClearCartDialog(),
    );
    if (confirmed == true) await runAction(cart.clear);
  }

  @override
  Widget build(BuildContext context) {
    final cart = ref.watch(cartProvider);
    final count = ref.watch(cartCountProvider);
    final summary = ref.watch(cartCategorySummaryProvider).value ?? const [];
    final view = ref.watch(cartPageProvider);

    // Step back when the last page disappears, for example after a removal.
    ref.listen(cartFilteredCountProvider, (_, itemCount) {
      ref
          .read(cartPageProvider.notifier)
          .clampTo(itemCount: itemCount, pageSize: cartPageSize);
    });

    return Scaffold(
      backgroundColor: context.palette.background,
      body: CustomScrollView(
        controller: _scrollController,
        slivers: [
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(24, 32, 24, 24),
            sliver: SliverToBoxAdapter(
              child: Column(
                children: [
                  PageHeader(
                    title: 'cart.shopping_cart'.tr(),
                    // Opened from a link, there is no page to return to.
                    onBack: () => context.canPop()
                        ? context.pop()
                        : context.goNamed('home'),
                    action: count == 0
                        ? null
                        : TextButton.icon(
                            onPressed: _confirmClear,
                            icon: const Icon(
                              Icons.delete_sweep_outlined,
                              size: 20,
                            ),
                            label: Text('cart.clear_cart'.tr()),
                            style: TextButton.styleFrom(
                              foregroundColor: Colors.redAccent,
                            ),
                          ),
                  ),
                  if (count > 0 && summary.isNotEmpty) ...[
                    const SizedBox(height: 20),
                    CategoryFilterChips(
                      summary: summary,
                      totalCount: count,
                      selected: view.category,
                      onSelected: ref
                          .read(cartPageProvider.notifier)
                          .setCategory,
                    ),
                  ],
                ],
              ),
            ),
          ),
          cart.when(
            data: (ids) => ids.isEmpty
                ? SliverToBoxAdapter(
                    child: EmptyState(
                      icon: Icons.shopping_basket_outlined,
                      title: 'cart.empty_title'.tr(),
                      subtitle: 'cart.empty_subtitle'.tr(),
                    ),
                  )
                : _CartItems(onPageSelected: _setPage),
            loading: () => const SliverToBoxAdapter(child: LoadingIcon()),
            error: (_, _) => const SliverToBoxAdapter(child: ErrorIcon()),
          ),
          const SliverToBoxAdapter(child: SizedBox(height: 32)),
        ],
      ),
    );
  }
}

class _CartItems extends ConsumerWidget {
  const _CartItems({required this.onPageSelected});

  final ValueChanged<int> onPageSelected;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return ref
        .watch(paginatedCartProvider)
        .when(
          data: (items) {
            if (items.isEmpty) {
              return SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 60),
                  child: Text(
                    'cart.no_items_in_category'.tr(),
                    textAlign: TextAlign.center,
                    style: TextStyle(color: context.palette.textSecondary),
                  ),
                ),
              );
            }
            return SliverMainAxisGroup(
              slivers: [
                SliverPadding(
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                  sliver: SliverPosterGrid(
                    items: items,
                    actionBuilder: (item) => _RemoveButton(
                      onTap: () => runAction(
                        () =>
                            ref.read(cartProvider.notifier).removeItem(item.id),
                      ),
                    ),
                  ),
                ),
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 32),
                    child: PaginationBar(
                      currentPage: ref.watch(cartPageProvider).page,
                      totalPages: pageCount(
                        ref.watch(cartFilteredCountProvider),
                        cartPageSize,
                      ),
                      onPageSelected: onPageSelected,
                    ),
                  ),
                ),
              ],
            );
          },
          loading: () => const SliverToBoxAdapter(child: LoadingIcon()),
          error: (_, _) => const SliverToBoxAdapter(child: ErrorIcon()),
        );
  }
}

class _RemoveButton extends StatelessWidget {
  const _RemoveButton({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return IconButton(
      onPressed: onTap,
      tooltip: 'item.remove_from_cart'.tr(),
      icon: const Icon(Icons.delete_forever_rounded, size: 18),
      constraints: const BoxConstraints(minWidth: 36, minHeight: 36),
      style: IconButton.styleFrom(
        backgroundColor: Colors.red.withValues(alpha: 0.8),
        foregroundColor: Colors.white,
        shape: const CircleBorder(),
        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
      ),
    );
  }
}

/// Closes with true when the user confirms.
class _ClearCartDialog extends StatelessWidget {
  const _ClearCartDialog();

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      title: Text('cart.clear_confirm_title'.tr()),
      content: Text('cart.clear_confirm_message'.tr()),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(false),
          child: Text(
            'cart.keep_items'.tr(),
            style: TextStyle(color: context.palette.textSecondary),
          ),
        ),
        ElevatedButton(
          onPressed: () => Navigator.of(context).pop(true),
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
    );
  }
}
