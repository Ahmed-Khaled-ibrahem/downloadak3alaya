import 'package:downloadak3alaya/providers/favourites/favourites_provider.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../cart/floating_cart_button.dart';
import '../footer/footer.dart';
import '../nav_bar/nav_bar.dart';
import '../home/widgets/movie_card.dart';
import '../../const/items_categories.dart';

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
    ref.read(favouritesPageProvider.notifier).state = page;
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
    final currentPage = ref.watch(favouritesPageProvider);
    final isMobile = MediaQuery.of(context).size.width < 700;

    ref.listen<int>(favouritesCountProvider, (previous, next) {
      final totalPages = (next / favouritesPageSize).ceil();
      if (totalPages == 0) return;
      final page = ref.read(favouritesPageProvider);
      if (page > totalPages) {
        ref.read(favouritesPageProvider.notifier).state = totalPages;
      }
    });

    return Scaffold(
      floatingActionButton: const FloatingCartButton(),
      body: SingleChildScrollView(
        controller: _scrollController,
        child: Column(
          children: [
            const NavBar(onlyLogo: true),
            Container(
              padding: EdgeInsets.symmetric(
                horizontal: isMobile ? 16 : 64,
                vertical: 24,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Text(
                    'favourites.title'.tr(),
                    style: Theme.of(context).textTheme.displayMedium?.copyWith(
                      fontSize: isMobile ? 28 : 40,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 32),
                  // Categories view + paginated items per selected category
                  Builder(
                    builder: (ctx) {
                      final categories = ref.watch(
                        favouritesCategoriesSummaryProvider,
                      );
                      final selectedCat = ref.watch(
                        selectedFavouriteCategoryProvider,
                      );
                      final isArabic = context.locale.languageCode == 'ar';

                      if (categories.isEmpty) {
                        return _buildEmptyState(context);
                      }

                      // Categories list
                      final categoryKeys = categories.keys.toList();

                      Widget buildCategoryCard(String catKey) {
                        final data = categories[catKey]!;
                        final count = data['count'] as int;
                        final size = data['size'] as double;

                        // Try to map to enum for localized name
                        final enumCat = ItemsCategories.values.firstWhere(
                          (e) => e.name == catKey,
                          orElse: () => ItemsCategories.collections,
                        );

                        final title = enumCat.nameEn;
                        final titleAr = enumCat.nameAr;

                        return GestureDetector(
                          onTap: () {
                            ref.read(favouritesPageProvider.notifier).state = 1;
                            ref
                                    .read(
                                      selectedFavouriteCategoryProvider
                                          .notifier,
                                    )
                                    .state =
                                catKey;
                          },
                          child: Card(
                            child: SizedBox(
                              width: 300,
                              height: 100,
                              child: Padding(
                                padding: const EdgeInsets.all(12.0),
                                child: Row(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    const Icon(Icons.folder, size: 36),
                                    const SizedBox(width: 12),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Flexible(
                                            child: FittedBox(
                                              fit: BoxFit.scaleDown,
                                              child: Text(
                                                isArabic ? titleAr : title,
                                                style: const TextStyle(
                                                  fontWeight: FontWeight.bold,
                                                ),
                                              ),
                                            ),
                                          ),
                                          const SizedBox(height: 6),
                                          Text('$count ${'items'.tr()}'),
                                          Text('${size.toStringAsFixed(2)} GB'),
                                        ],
                                      ),
                                    ),
                                    IconButton(
                                      onPressed: () async {
                                        final confirm = await showDialog<bool>(
                                          context: ctx,
                                          builder: (dialogCtx) => AlertDialog(
                                            title: Text(
                                              'favourites.remove_category'.tr(),
                                            ),
                                            content: Text(
                                              'favourites.remove_category_confirm'
                                                  .tr(),
                                            ),
                                            actions: [
                                              TextButton(
                                                onPressed: () => Navigator.of(
                                                  dialogCtx,
                                                ).pop(false),
                                                child: Text('cancel'.tr()),
                                              ),
                                              TextButton(
                                                onPressed: () => Navigator.of(
                                                  dialogCtx,
                                                ).pop(true),
                                                child: Text('ok'.tr()),
                                              ),
                                            ],
                                          ),
                                        );

                                        if (confirm == true) {
                                          try {
                                            await ref
                                                .read(
                                                  favouritesControllerProvider,
                                                )
                                                .removeCategory(catKey);

                                            ScaffoldMessenger.of(
                                              ctx,
                                            ).showSnackBar(
                                              SnackBar(
                                                content: Text(
                                                  'favourites.category_removed'
                                                      .tr(),
                                                ),
                                              ),
                                            );
                                          } catch (e) {
                                            ScaffoldMessenger.of(
                                              ctx,
                                            ).showSnackBar(
                                              SnackBar(
                                                content: Text(
                                                  'common.error'.tr(
                                                    args: ['$e'],
                                                  ),
                                                ),
                                              ),
                                            );
                                          }
                                        }
                                      },
                                      icon: const Icon(Icons.delete_outline),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        );
                      }

                      // If a category is selected, show its paginated items
                      if (selectedCat != null) {
                        final itemsAsync = ref.watch(
                          paginatedFavouritesByCategoryProvider(selectedCat),
                        );
                        final totalForCat =
                            categories[selectedCat]?['count'] as int? ?? 0;

                        return Column(
                          children: [
                            // Selected category header with clear button
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  isArabic
                                      ? ItemsCategories.values
                                            .firstWhere(
                                              (e) => e.name == selectedCat,
                                              orElse: () =>
                                                  ItemsCategories.collections,
                                            )
                                            .nameAr
                                      : ItemsCategories.values
                                            .firstWhere(
                                              (e) => e.name == selectedCat,
                                              orElse: () =>
                                                  ItemsCategories.collections,
                                            )
                                            .nameEn,
                                  style: Theme.of(context).textTheme.titleLarge,
                                ),
                                TextButton(
                                  onPressed: () {
                                    ref
                                            .read(
                                              selectedFavouriteCategoryProvider
                                                  .notifier,
                                            )
                                            .state =
                                        null;
                                    ref
                                            .read(
                                              favouritesPageProvider.notifier,
                                            )
                                            .state =
                                        1;
                                  },
                                  child: Text(
                                    'favourites.show_all_categories'.tr(),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 12),
                            GridView.builder(
                              shrinkWrap: true,
                              physics: const NeverScrollableScrollPhysics(),
                              gridDelegate:
                                  SliverGridDelegateWithFixedCrossAxisCount(
                                    crossAxisCount: isMobile
                                        ? 2
                                        : (MediaQuery.of(context).size.width >
                                                  1200
                                              ? 6
                                              : 4),
                                    crossAxisSpacing: 16,
                                    mainAxisSpacing: 24,
                                    childAspectRatio: 0.7,
                                  ),
                              itemCount: itemsAsync.length,
                              itemBuilder: (context, index) =>
                                  ItemCard(item: itemsAsync[index]),
                            ),

                            if (totalForCat > favouritesPageSize) ...[
                              const SizedBox(height: 32),
                              _buildPagination(
                                context,
                                currentPage: currentPage,
                                totalCount: totalForCat,
                                isMobile: isMobile,
                              ),
                            ],
                          ],
                        );
                      }

                      // Otherwise show categories grid
                      return Column(
                        children: [
                          Wrap(
                            spacing: 12,
                            runSpacing: 12,
                            children: categoryKeys
                                .map((k) => buildCategoryCard(k))
                                .toList(),
                          ),
                          const SizedBox(height: 400),
                        ],
                      );
                    },
                  ),
                ],
              ),
            ),
            const SizedBox(height: 48),
            const WebsiteFooter(),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyState(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(64.0),
        child: SizedBox(
          height: MediaQuery.of(context).size.height * 0.5,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.center,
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
      ),
    );
  }

  Widget _buildPagination(
    BuildContext context, {
    required int currentPage,
    required int totalCount,
    required bool isMobile,
  }) {
    final totalPages = (totalCount / favouritesPageSize).ceil();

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
}
