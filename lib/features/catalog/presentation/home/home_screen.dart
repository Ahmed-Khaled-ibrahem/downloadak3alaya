import 'package:downloadak3alaya/core/shell/nav_bar.dart';
import 'package:downloadak3alaya/core/shell/website_footer.dart';
import 'package:downloadak3alaya/core/widgets/loading_icon.dart';
import 'package:downloadak3alaya/features/admin/presentation/admin_bar.dart';
import 'package:downloadak3alaya/features/cart/presentation/floating_cart_button.dart';
import 'package:downloadak3alaya/features/catalog/presentation/home/browse_sections.dart';
import 'package:downloadak3alaya/features/catalog/presentation/home/hero_section.dart';
import 'package:downloadak3alaya/features/catalog/presentation/home/item_carousel.dart';
import 'package:downloadak3alaya/features/catalog/presentation/open_search.dart';
import 'package:downloadak3alaya/features/catalog/presentation/providers/home_items_provider.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      floatingActionButton: const FloatingCartButton(),
      body: RefreshIndicator(
        onRefresh: () async {
          ref.invalidate(recentItemsProvider);
          ref.invalidate(topRatedItemsProvider);
        },
        child: CustomScrollView(
          slivers: [
            const SliverToBoxAdapter(child: AdminBar()),
            // 1. Navigation Bar (Logo, Cart, Profile)
            const SliverToBoxAdapter(child: NavBar(onlyLogo: false)),
            // 2. Hero Section
            const SliverToBoxAdapter(
              child: RepaintBoundary(child: HeroSection()),
            ),
            const SliverToBoxAdapter(child: SizedBox(height: 48)),
            // 3. Category Cards
            const SliverToBoxAdapter(
              child: RepaintBoundary(child: CategorySection()),
            ),
            const SliverToBoxAdapter(child: SizedBox(height: 32)),
            // Sub Category Cards
            const SliverToBoxAdapter(
              child: RepaintBoundary(child: SubCategorySection()),
            ),
            const SliverToBoxAdapter(child: SizedBox(height: 64)),
            // 4. Recent Added Section (Horizontal List)
            SliverToBoxAdapter(
              child: RepaintBoundary(
                child: Consumer(
                  builder: (context, ref, child) {
                    final recentItems = ref.watch(recentItemsProvider);
                    return recentItems.when(
                      data: (items) => ItemCarousel(
                        title: 'home.recently_added'.tr(),
                        movies: items,
                        onSeeAll: () =>
                            openSearch(context, ref, sortBy: 'added_at'),
                      ),
                      loading: () => const LoadingIcon(),
                      error: (e, s) =>
                          Center(child: Text('common.error'.tr(args: ['']))),
                    );
                  },
                ),
              ),
            ),

            const SliverToBoxAdapter(child: SizedBox(height: 64)),
            SliverToBoxAdapter(
              child: RepaintBoundary(
                child: Consumer(
                  builder: (context, ref, child) {
                    final mostOrderedItems = ref.watch(topRatedItemsProvider);
                    return mostOrderedItems.when(
                      data: (items) => ItemCarousel(
                        title: 'home.best_choices'.tr(),
                        movies: items,
                        onSeeAll: () =>
                            openSearch(context, ref, sortBy: 'rate'),
                      ),
                      loading: () => const LoadingIcon(),
                      error: (e, s) =>
                          Center(child: Text('common.error'.tr(args: ['']))),
                    );
                  },
                ),
              ),
            ),

            const SliverToBoxAdapter(child: SizedBox(height: 64)),
            SliverToBoxAdapter(
              child: RepaintBoundary(
                child: Consumer(
                  builder: (context, ref, child) {
                    return ref
                        .watch(frequentItemsProvider)
                        .when(
                          data: (items) => items.isEmpty
                              ? const SizedBox()
                              : ItemCarousel(
                                  title: 'home.frequent_ordered'.tr(),
                                  movies: items,
                                  onSeeAll: null,
                                ),
                          loading: () => const LoadingIcon(),
                          error: (e, s) => Center(
                            child: Text('common.error'.tr(args: [''])),
                          ),
                        );
                  },
                ),
              ),
            ),

            const SliverToBoxAdapter(child: SizedBox(height: 80)),

            // 6. Website Footer
            const SliverToBoxAdapter(child: WebsiteFooter()),
          ],
        ),
      ),
    );
  }
}
