import 'package:downloadak3alaya/core/shell/nav_bar.dart';
import 'package:downloadak3alaya/core/shell/website_footer.dart';
import 'package:downloadak3alaya/core/widgets/loading_icon.dart';
import 'package:downloadak3alaya/core/widgets/pagination_bar.dart';
import 'package:downloadak3alaya/core/widgets/run_action.dart';
import 'package:downloadak3alaya/features/cart/presentation/floating_cart_button.dart';
import 'package:downloadak3alaya/features/catalog/domain/item_filter.dart';
import 'package:downloadak3alaya/features/catalog/presentation/find/search_filters.dart';
import 'package:downloadak3alaya/features/catalog/presentation/providers/category_page_notifier.dart';
import 'package:downloadak3alaya/features/catalog/presentation/providers/item_filter_provider.dart';
import 'package:downloadak3alaya/features/catalog/presentation/providers/search_results_provider.dart';
import 'package:downloadak3alaya/features/catalog/presentation/widgets/item_card_grid.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

class FindScreen extends ConsumerStatefulWidget {
  const FindScreen({super.key});

  @override
  ConsumerState<FindScreen> createState() => _FindScreenState();
}

class _FindScreenState extends ConsumerState<FindScreen> {
  Uri? _lastUri;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();

    final uri = GoRouterState.of(context).uri;
    if (uri == _lastUri) return;
    _lastUri = uri;

    final urlFilter = ItemFilter.fromUri(uri);

    Future.microtask(() {
      if (mounted) {
        ref.read(itemFilterProvider.notifier).setFromUrl(urlFilter);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final isMobile = screenWidth < 700;

    // Setup listener for filter changes to update URL automatically
    ref.listen<ItemFilter>(itemFilterProvider, (previous, next) {
      if (previous != next) {
        context.goNamed('find', queryParameters: next.toQueryParams());
      }
    });

    return Scaffold(
      // Floating Cart Button
      floatingActionButton: const FloatingCartButton(),
      body: RefreshIndicator(
        onRefresh: () async {
          ref.invalidate(searchResultsProvider);
          ref.invalidate(searchResultsCountProvider);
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
                    style: Theme.of(context).textTheme.displayMedium?.copyWith(
                      fontSize: isMobile ? 28 : 40,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 32),
                  const RepaintBoundary(child: SearchFilters()),
                  const SizedBox(height: 48),
                ]),
              ),
            ),
            SliverPadding(
              padding: EdgeInsets.symmetric(horizontal: isMobile ? 16 : 64),
              sliver: Consumer(
                builder: (context, ref, child) {
                  final itemsAsync = ref.watch(searchResultsProvider);
                  return itemsAsync.when(
                    data: (items) => items.isEmpty
                        ? const SliverToBoxAdapter(child: _NoResults())
                        : SliverItemCardGrid(items: items),
                    loading: () => const SliverFillRemaining(
                      hasScrollBody: false,
                      child: LoadingIcon(),
                    ),
                    error: (e, s) => SliverToBoxAdapter(
                      child: Center(child: Text(errorMessage(e))),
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
                      final countAsync = ref.watch(searchResultsCountProvider);
                      final filter = ref.watch(itemFilterProvider);
                      return countAsync.when(
                        data: (count) => PaginationBar(
                          currentPage: filter.page,
                          totalPages: pageCount(count, filter.pageSize),
                          onPageSelected: ref
                              .read(itemFilterProvider.notifier)
                              .setPage,
                          showPageNumbers: true,
                        ),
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
    );
  }
}

class _NoResults extends StatelessWidget {
  const _NoResults();

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        const Icon(Icons.search_off, size: 64, color: Colors.grey),
        const SizedBox(height: 16),
        Text(
          'find.no_results'.tr(),
          style: const TextStyle(color: Colors.grey),
        ),
      ],
    );
  }
}
