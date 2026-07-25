import 'package:downloadak3alaya/providers/favourites/favourites_provider.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../app/helpers/error_widget.dart';
import '../../app/helpers/loading_widget.dart';
import '../cart/floating_cart_button.dart';
import '../footer/footer.dart';
import '../nav_bar/nav_bar.dart';
import '../home/widgets/movie_card.dart';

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
    final idsAsync = ref.watch(favouriteIdsProvider);
    final itemsAsync = ref.watch(paginatedFavouritesProvider);
    final totalCount = ref.watch(favouritesCountProvider);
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
            const NavBar(
              onlyLogo: true,
            ),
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
                  idsAsync.when(
                    data: (ids) {
                      if (ids.isEmpty) {
                        return _buildEmptyState(context);
                      }

                      return Column(
                        children: [
                          itemsAsync.when(
                            data: (items) => GridView.builder(
                              shrinkWrap: true,
                              physics: const NeverScrollableScrollPhysics(),
                              gridDelegate:
                                  SliverGridDelegateWithFixedCrossAxisCount(
                                crossAxisCount: isMobile
                                    ? 2
                                    : (MediaQuery.of(context).size.width > 1200
                                        ? 6
                                        : 4),
                                crossAxisSpacing: 16,
                                mainAxisSpacing: 24,
                                childAspectRatio: 0.7,
                              ),
                              itemCount: items.length,
                              itemBuilder: (context, index) =>
                                  ItemCard(item: items[index]),
                            ),
                            loading: () => const LoadingIcon(),
                            error: (e, s) => const ErrorIcon(),
                          ),
                          if (totalCount > favouritesPageSize) ...[
                            const SizedBox(height: 32),
                            _buildPagination(
                              context,
                              currentPage: currentPage,
                              totalCount: totalCount,
                              isMobile: isMobile,
                            ),
                          ],
                        ],
                      );
                    },
                    loading: () => const LoadingIcon(),
                    error: (e, s) => const ErrorIcon(),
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
