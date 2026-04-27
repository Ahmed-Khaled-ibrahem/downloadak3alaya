import 'package:downloadak3alaya/providers/items/filter_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:video_player/video_player.dart';
import '../../../const/items_categories.dart';
import '../../../const/items_subcategories.dart';
import '../../../model/item_model.dart';
import 'movie_card.dart';

class HeroSection extends ConsumerStatefulWidget {
  const HeroSection({super.key, this.featuredItem});

  final ItemModel? featuredItem;

  @override
  HeroSectionState createState() => HeroSectionState();
}

class HeroSectionState extends ConsumerState<HeroSection> {
  late VideoPlayerController _controller;

  String _getVideoPath() {
    final hour = DateTime.now().hour;
    if (hour >= 6 && hour < 12) return 'assets/video/1.mp4';
    if (hour >= 12 && hour < 15) return 'assets/video/2.mp4';
    if (hour >= 15 && hour < 18) return 'assets/video/3.mp4';
    if (hour >= 18 && hour < 21) return 'assets/video/4.mp4';
    return 'assets/video/5.mp4';
  }

  @override
  void initState() {
    super.initState();
    _controller = VideoPlayerController.asset(_getVideoPath())
      ..initialize().then((_) {
        setState(() {});
      });
    _controller.setVolume(0.0);
    _controller.setLooping(true);
    _controller.play();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    final isMobile = size.width < 700;

    final title = "Unlimited Movies,\nTV Shows & More";

    return Container(
          height: isMobile ? 400 : 600,
          width: double.infinity,
          margin: EdgeInsets.symmetric(
            horizontal: isMobile ? 16 : 64,
            vertical: 24,
          ),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(24),
            color: Colors.black,
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(24),
            child: Stack(
              children: [
                // 1. Video Background
                if (_controller.value.isInitialized)
                  Positioned.fill(
                    child: FittedBox(
                      fit: BoxFit.cover,
                      clipBehavior: Clip.hardEdge,
                      child: SizedBox(
                        width: _controller.value.size.width,
                        height: _controller.value.size.height,
                        child: VideoPlayer(_controller),
                      ),
                    ),
                  ),

                // 2. Gradient Overlay
                Container(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.bottomRight,
                      end: Alignment.topLeft,
                      colors: [
                        Colors.black.withOpacity(0.9),
                        Colors.black.withOpacity(0.4),
                        Colors.transparent,
                      ],
                    ),
                  ),
                ),

                // 3. Content
                Padding(
                  padding: EdgeInsets.all(isMobile ? 24 : 64),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.end,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                            title,
                            style: TextStyle(
                              fontSize: isMobile ? 32 : 56,
                              fontWeight: FontWeight.bold,
                              height: 1.1,
                              color: Colors.white,
                            ),
                          )
                          .animate()
                          .moveY(
                            begin: 30,
                            end: 0,
                            duration: const Duration(seconds: 1),
                          )
                          .fadeIn(),
                      const SizedBox(height: 24),
                      Row(
                        children: [
                          ElevatedButton(
                            onPressed: () {
                              ref.read(itemFilterProvider.notifier).reset();
                              context.goNamed('find');
                            },
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.red,
                              foregroundColor: Colors.white,
                              padding: const EdgeInsets.symmetric(
                                horizontal: 32,
                                vertical: 20,
                              ),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                            child: const Text(
                              "Search",
                              style: TextStyle(fontWeight: FontWeight.bold),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        )
        .animate()
        .moveY(begin: 30, end: 0, duration: const Duration(seconds: 1))
        .fadeIn();
  }
}

class BrowseSection extends StatelessWidget {
  final String title;
  final IconData Function(ItemsSubCategories) iconMapper;
  final void Function(String) onItemTap;

  const BrowseSection({
    super.key,
    required this.title,
    required this.iconMapper,
    required this.onItemTap,
  });

  @override
  Widget build(BuildContext context) {
    final isMobile = MediaQuery.of(context).size.width < 700;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: EdgeInsets.symmetric(horizontal: isMobile ? 16 : 64),
          child: Text(
            title,
            style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
          ),
        ),
        const SizedBox(height: 16),
        SizedBox(
          height: 100,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            padding: EdgeInsets.symmetric(horizontal: isMobile ? 16 : 64),
            itemCount: ItemsSubCategories.values.length,
            itemBuilder: (context, index) {
              final sub = ItemsSubCategories.values[index];
              return InkWell(
                onTap: () => onItemTap(sub.name),
                borderRadius: BorderRadius.circular(16),
                child: Container(
                  width: 120,
                  margin: const EdgeInsets.only(right: 16),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.05),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: Colors.white10),
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(iconMapper(sub), color: Colors.red, size: 30),
                      const SizedBox(height: 8),
                      Text(sub.nameEn, style: const TextStyle(fontSize: 12)),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}

class BrowseCategorySection extends StatelessWidget {
  final String title;
  final IconData Function(ItemsCategories) iconMapper;
  final void Function(String) onItemTap;

  const BrowseCategorySection({
    super.key,
    required this.title,
    required this.iconMapper,
    required this.onItemTap,
  });

  @override
  Widget build(BuildContext context) {
    final isMobile = MediaQuery.of(context).size.width < 700;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: EdgeInsets.symmetric(horizontal: isMobile ? 16 : 64),
          child: Text(
            title,
            style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
          ),
        ),
        const SizedBox(height: 16),
        SizedBox(
          height: 100,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            padding: EdgeInsets.symmetric(horizontal: isMobile ? 16 : 64),
            itemCount: ItemsCategories.values.length,
            itemBuilder: (context, index) {
              final cat = ItemsCategories.values[index];
              return InkWell(
                onTap: () => onItemTap(cat.name),
                borderRadius: BorderRadius.circular(16),
                child: Container(
                  width: 120,
                  margin: const EdgeInsets.only(right: 16),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.05),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: Colors.white10),
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(iconMapper(cat), color: Colors.red, size: 30),
                      const SizedBox(height: 8),
                      Text(cat.nameEn, style: const TextStyle(fontSize: 12)),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}

class CategorySection extends ConsumerWidget {
  const CategorySection({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return BrowseCategorySection(
      title: "Browse by Category",
      onItemTap: (category) {
        ref.read(itemFilterProvider.notifier).reset();
        ref.read(itemFilterProvider.notifier).setCategory(category);
        context.goNamed('find');
      },
      iconMapper: (cat) {
        switch (cat) {
          case ItemsCategories.arabicMovies:
            return Icons.movie_creation_outlined;        // Film/movie feel
          case ItemsCategories.arabicSeries:
            return Icons.live_tv_outlined;               // TV series feel
          case ItemsCategories.cartoonMovies:
            return Icons.animation_outlined;             // Animation/cartoon
          case ItemsCategories.collections:
            return Icons.video_library_outlined;         // Library/collection
          case ItemsCategories.englishMovies:
            return Icons.local_movies_outlined;          // Cinema/movies
          case ItemsCategories.englishSeries:
            return Icons.tv_outlined;                    // TV series
          case ItemsCategories.hindiMovies:
            return Icons.theaters_outlined;              // Theater/Bollywood feel
          case ItemsCategories.plays:
            return Icons.theater_comedy_outlined;        // Stage plays
          case ItemsCategories.turkishSeries:
            return Icons.personal_video_outlined;        // Foreign series feel
        }
      },
    );
  }
}

class SubCategorySection extends ConsumerWidget {
  const SubCategorySection({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return BrowseSection(
      title: "Browse by Sub Category",
      onItemTap: (subCategory) {
        ref.read(itemFilterProvider.notifier).reset();
        ref.read(itemFilterProvider.notifier).setSubCategory(subCategory);
        context.goNamed('find');
      },
      iconMapper: (name) {
        switch (name) {
          case 'Action':
            return Icons.local_fire_department;
          case 'Comedy':
            return Icons.emoji_emotions;
          case 'Animation':
            return Icons.animation;
          case 'more':
            return Icons.more_horiz;
          default:
            return Icons.label;
        }
      },
    );
  }
}

class MovieHorizontalList extends StatelessWidget {
  final String title;
  final List<ItemModel> movies;

  const MovieHorizontalList({
    super.key,
    required this.title,
    required this.movies,
  });

  @override
  Widget build(BuildContext context) {
    final isMobile = MediaQuery.of(context).size.width < 700;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: EdgeInsets.symmetric(horizontal: isMobile ? 16 : 64),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                title,
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
              TextButton(
                onPressed: () {},
                child: const Text(
                  "See All",
                  style: TextStyle(color: Colors.red),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        SizedBox(
          height: 280,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            padding: EdgeInsets.symmetric(horizontal: isMobile ? 16 : 64),
            itemCount: movies.length,
            itemBuilder: (context, index) => ItemCard(item: movies[index]),
          ),
        ),
      ],
    );
  }
}
