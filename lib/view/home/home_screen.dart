import 'package:downloadak3alaya/view/home/widgets/home_sections.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../providers/items/stream_items_provider.dart';
import '../admin/admin_bar.dart';
import '../cart/floating_cart_button.dart';
import '../footer/footer.dart';
import '../nav_bar/nav_bar.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final recentItems = ref.watch(itemsStreamProvider);
    final mostOrderedItems = ref.watch(mostOrderedStreamProvider);
    return Scaffold(
      body: Stack(
        children: [
          SingleChildScrollView(
            child: Column(
              children: [
                const AdminBar(),
                // 1. Navigation Bar (Logo, Cart, Profile)
                const NavBar(
                  onlyLogo: false,
                ),
                // 2. Hero Section
                recentItems.when(
                  data: (items) => HeroSection(
                    featuredItem: items.isNotEmpty ? items.first : null,
                  ),
                  loading: () => const HeroSection(),
                  error: (e, s) => const HeroSection(),
                ),
                const SizedBox(height: 48),
                // 3. Category Cards
                const CategorySection(),
                const SizedBox(height: 32),
                // Sub Category Cards
                const SubCategorySection(),
                const SizedBox(height: 64),
                // 4. Recent Added Section (Horizontal List)
                recentItems.when(
                  data: (items) =>
                      MovieHorizontalList(title: "Recently Added", movies: items),
                  loading: () => const Center(child: CircularProgressIndicator()),
                  error: (e, s) => Center(child: Text("Error loading items: $e")),
                ),

                const SizedBox(height: 64),
                mostOrderedItems.when(
                  data: (items) =>
                      MovieHorizontalList(title: "Best Choices", movies: items),
                  loading: () => const Center(child: CircularProgressIndicator()),
                  error: (e, s) => Center(child: Text("Error loading items: $e")),
                ),

                const SizedBox(height: 64),
                ref.watch(frequentItemsStreamProvider).when(
                      data: (items) => items.isEmpty
                          ? const SizedBox()
                          : MovieHorizontalList(
                              title: "Frequent Ordered",
                              movies: items,
                            ),
                      loading: () =>
                          const Center(child: CircularProgressIndicator()),
                      error: (e, s) =>
                          Center(child: Text("Error loading items: $e")),
                    ),

                const SizedBox(height: 80),

                // 6. Website Footer
                const WebsiteFooter(),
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
