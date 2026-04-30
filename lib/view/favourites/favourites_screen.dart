import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../providers/favourites/favourites_items_provider.dart';
import '../footer/footer.dart';
import '../nav_bar/nav_bar.dart';
import '../home/widgets/movie_card.dart';

class FavouritesScreen extends ConsumerWidget {
  const FavouritesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final itemsAsync = ref.watch(favouriteItemsProvider);
    final isMobile = MediaQuery.of(context).size.width < 700;

    return Scaffold(
      body: SingleChildScrollView(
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
                  itemsAsync.when(
                    data: (items) {
                      if (items.isEmpty) {
                        return Center(
                          child: Padding(
                            padding: const EdgeInsets.all(64.0),
                            child: SizedBox(
                              height: MediaQuery.of(context).size.height * 0.5 ,
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                crossAxisAlignment: CrossAxisAlignment.center,
                                children: [
                                  Icon(Icons.favorite_border, size: 64, color: Colors.grey),
                                  SizedBox(height: 16),
                                  Text(
                                    'favourites.empty'.tr(),
                                    style: TextStyle(color: Colors.grey),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        );
                      }
                      return GridView.builder(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: isMobile ? 2 : (MediaQuery.of(context).size.width > 1200 ? 6 : 4),
                          crossAxisSpacing: 16,
                          mainAxisSpacing: 24,
                          childAspectRatio: 0.7,
                        ),
                        itemCount: items.length,
                        itemBuilder: (context, index) => ItemCard(item: items[index]),
                      );
                    },
                    loading: () => const Center(
                      child: Padding(
                        padding: EdgeInsets.all(64.0),
                        child: CircularProgressIndicator(color: Colors.red),
                      ),
                    ),
                    error: (e, s) => Center(child: Text('common.error'.tr(args: [e.toString()]))),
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
}
