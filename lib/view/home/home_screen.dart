import 'package:go_router/go_router.dart';
import 'package:downloadak3alaya/view/home/widgets/home_sections.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../app/helpers/loading_widget.dart';
import '../../providers/items/filter_provider.dart';
import '../../providers/items/stream_items_provider.dart';
import '../admin/admin_bar.dart';
import '../cart/floating_cart_button.dart';
import '../footer/footer.dart';
import '../nav_bar/nav_bar.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      body: Stack(
        children: [
          RefreshIndicator(
            onRefresh: () async {
              ref.refresh(recentItemsFutureProvider);
              ref.refresh(mostOrderedFutureProvider);
            },
            child: CustomScrollView(
              slivers: [
                const SliverToBoxAdapter(child: AdminBar()),
                // 1. Navigation Bar (Logo, Cart, Profile)
                const SliverToBoxAdapter(child: NavBar(onlyLogo: false)),
                // 2. Hero Section
                SliverToBoxAdapter(
                  child: RepaintBoundary(
                    child: Consumer(
                      builder: (context, ref, child) {
                        final recentItems = ref.watch(
                            recentItemsFutureProvider);
                        return recentItems.when(
                          data: (items) =>
                              HeroSection(
                                featuredItem: items.isNotEmpty
                                    ? items.first
                                    : null,
                              ),
                          loading: () => const HeroSection(),
                          error: (e, s) => const HeroSection(),
                        );
                      },
                    ),
                  ),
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
                        final recentItems = ref.watch(
                            recentItemsFutureProvider);
                        return recentItems.when(
                          data: (items) =>
                              MovieHorizontalList(
                                title: 'home.recently_added'.tr(),
                                movies: items,
                                onSeeAll: () {
                                  ref.read(itemFilterProvider.notifier).reset();
                                  ref
                                      .read(itemFilterProvider.notifier)
                                      .setSortBy('added_at');
                                  final filter = ref.read(itemFilterProvider);
                                  final queryParams = filter.toQueryParams();
                                  context.goNamed('find', queryParameters: queryParams);
                                },
                              ),
                          loading: () => LoadingIcon(),
                          error: (e, s) =>
                              Center(
                                child: Text('common.error'.tr(args: [''])),
                              ),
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
                        final mostOrderedItems = ref.watch(
                          mostOrderedFutureProvider,
                        );
                        return mostOrderedItems.when(
                          data: (items) =>
                              MovieHorizontalList(
                                title: 'home.best_choices'.tr(),
                                movies: items,
                                onSeeAll: () {
                                  ref.read(itemFilterProvider.notifier).reset();
                                  ref
                                      .read(itemFilterProvider.notifier)
                                      .setSortBy('rate');
                                  final filter = ref.read(itemFilterProvider);
                                  final queryParams = filter.toQueryParams();
                                  context.goNamed('find', queryParameters: queryParams);
                                },
                              ),
                          loading: () =>
                              LoadingIcon(),
                          error: (e, s) =>
                              Center(
                                child: Text('common.error'.tr(args: [''])),
                              ),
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
                            .watch(frequentItemsFutureProvider)
                            .when(
                          data: (items) =>
                          items.isEmpty
                              ? const SizedBox()
                              : MovieHorizontalList(
                            title: 'home.frequent_ordered'.tr(),
                            movies: items,
                            onSeeAll: null,
                          ),
                          loading: () => LoadingIcon(),
                          error: (e, s) =>
                              Center(
                                child: Text(
                                  'common.error'.tr(args: ['']),
                                ),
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
          // Floating Cart Button
          const FloatingCartButton(),
        ],
      ),
    );
  }
}
