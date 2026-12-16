import 'package:downloadak3alaya/core/formatters/formatters.dart';
import 'package:downloadak3alaya/core/formatters/locale_extension.dart';
import 'package:downloadak3alaya/core/shell/nav_bar.dart';
import 'package:downloadak3alaya/core/shell/website_footer.dart';
import 'package:downloadak3alaya/core/widgets/app_toast.dart';
import 'package:downloadak3alaya/core/widgets/error_icon.dart';
import 'package:downloadak3alaya/core/widgets/loading_icon.dart';
import 'package:downloadak3alaya/core/widgets/pagination_bar.dart';
import 'package:downloadak3alaya/core/widgets/run_action.dart';
import 'package:downloadak3alaya/features/cart/presentation/floating_cart_button.dart';
import 'package:downloadak3alaya/features/catalog/domain/category_summary.dart';
import 'package:downloadak3alaya/features/catalog/domain/item_category.dart';
import 'package:downloadak3alaya/features/catalog/presentation/providers/category_page_notifier.dart';
import 'package:downloadak3alaya/features/catalog/presentation/widgets/item_card_grid.dart';
import 'package:downloadak3alaya/features/favourites/presentation/providers/favourites_provider.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

/// The favourites grouped by category. Opening a category shows its items.
class FavouritesScreen extends ConsumerStatefulWidget {
  const FavouritesScreen({super.key});

  @override
  ConsumerState<FavouritesScreen> createState() => _FavouritesScreenState();
}

class _FavouritesScreenState extends ConsumerState<FavouritesScreen> {
  final _scrollController = ScrollController();

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  void _setPage(int page) {
    ref.read(favouritesPageProvider.notifier).setPage(page);
    _scrollController.animateTo(
      0,
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeOut,
    );
  }

  @override
  Widget build(BuildContext context) {
    final isMobile = MediaQuery.of(context).size.width < 700;
    final category = ref.watch(
      favouritesPageProvider.select((view) => view.category),
    );

    ref.listen(favouritesSummaryProvider, (_, summary) {
      final notifier = ref.read(favouritesPageProvider.notifier);
      notifier.clampTo(
        itemCount: summary.countOf(ref.read(favouritesPageProvider).category),
        pageSize: favouritesPageSize,
      );
    });

    return Scaffold(
      floatingActionButton: const FloatingCartButton(),
      body: CustomScrollView(
        controller: _scrollController,
        slivers: [
          const SliverToBoxAdapter(child: NavBar(onlyLogo: true)),
          SliverPadding(
            padding: EdgeInsets.symmetric(
              horizontal: isMobile ? 16 : 64,
              vertical: 24,
            ),
            sliver: SliverMainAxisGroup(
              slivers: [
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.only(bottom: 32),
                    child: Text(
                      'favourites.title'.tr(),
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.displayMedium
                          ?.copyWith(
                            fontSize: isMobile ? 28 : 40,
                            fontWeight: FontWeight.bold,
                          ),
                    ),
                  ),
                ),
                ref
                    .watch(favouritesProvider)
                    .when(
                      data: (items) {
                        if (items.isEmpty) {
                          return const SliverToBoxAdapter(child: _EmptyState());
                        }
                        if (category == null) {
                          return const SliverToBoxAdapter(
                            child: _CategoryFolders(),
                          );
                        }
                        return _CategoryItems(
                          category: category,
                          onPageSelected: _setPage,
                        );
                      },
                      loading: () =>
                          const SliverToBoxAdapter(child: LoadingIcon()),
                      error: (_, _) =>
                          const SliverToBoxAdapter(child: ErrorIcon()),
                    ),
              ],
            ),
          ),
          const SliverToBoxAdapter(child: SizedBox(height: 48)),
          const SliverToBoxAdapter(child: WebsiteFooter()),
        ],
      ),
    );
  }
}

class _CategoryFolders extends ConsumerWidget {
  const _CategoryFolders();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return ConstrainedBox(
      constraints: const BoxConstraints(minHeight: 500),
      child: Align(
        alignment: Alignment.topCenter,
        child: Wrap(
          spacing: 12,
          runSpacing: 12,
          children: [
            for (final entry in ref.watch(favouritesSummaryProvider))
              _CategoryFolder(entry: entry),
          ],
        ),
      ),
    );
  }
}

class _CategoryFolder extends ConsumerWidget {
  const _CategoryFolder({required this.entry});

  final CategorySummary entry;

  Future<void> _confirmRemoval(BuildContext context, WidgetRef ref) async {
    final favourites = ref.read(favouritesProvider.notifier);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text('favourites.remove_category'.tr()),
        content: Text('favourites.remove_category_confirm'.tr()),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: Text('cancel'.tr()),
          ),
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: Text('ok'.tr()),
          ),
        ],
      ),
    );
    if (confirmed != true) return;

    final removed = await runAction(
      () => favourites.removeCategory(entry.category),
    );
    if (removed) AppToast.success('favourites.category_removed'.tr());
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => ref
            .read(favouritesPageProvider.notifier)
            .setCategory(entry.category),
        child: SizedBox(
          width: 300,
          height: 100,
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Icon(Icons.folder, size: 36),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Flexible(
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Text(
                            categoryLabel(
                              entry.category,
                              isArabic: context.isArabic,
                            ),
                            style: const TextStyle(fontWeight: FontWeight.bold),
                          ),
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text('${entry.itemCount} ${'items'.tr()}'),
                      Text(formatSize(entry.totalSize)),
                    ],
                  ),
                ),
                IconButton(
                  onPressed: () => _confirmRemoval(context, ref),
                  tooltip: 'favourites.remove_category'.tr(),
                  icon: const Icon(Icons.delete_outline),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _CategoryItems extends ConsumerWidget {
  const _CategoryItems({required this.category, required this.onPageSelected});

  final String category;
  final ValueChanged<int> onPageSelected;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final count = ref.watch(favouritesSummaryProvider).countOf(category);

    return SliverMainAxisGroup(
      slivers: [
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  categoryLabel(category, isArabic: context.isArabic),
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                TextButton(
                  onPressed: () =>
                      ref.read(favouritesPageProvider.notifier).reset(),
                  child: Text('favourites.show_all_categories'.tr()),
                ),
              ],
            ),
          ),
        ),
        ref
            .watch(paginatedFavouritesProvider)
            .when(
              // Keeps the cards in place while one is removed.
              skipLoadingOnReload: true,
              data: (items) => SliverItemCardGrid(items: items),
              loading: () => const SliverToBoxAdapter(child: LoadingIcon()),
              error: (_, _) => const SliverToBoxAdapter(child: ErrorIcon()),
            ),
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.only(top: 32),
            child: PaginationBar(
              currentPage: ref.watch(favouritesPageProvider).page,
              totalPages: pageCount(count, favouritesPageSize),
              onPageSelected: onPageSelected,
            ),
          ),
        ),
      ],
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(64),
      child: SizedBox(
        height: MediaQuery.of(context).size.height * 0.5,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.favorite_border, size: 64, color: Colors.grey),
            const SizedBox(height: 16),
            Text(
              'favourites.empty'.tr(),
              style: const TextStyle(color: Colors.grey),
            ),
          ],
        ),
      ),
    );
  }
}
