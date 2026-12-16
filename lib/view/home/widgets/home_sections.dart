import 'dart:ui';
import 'package:carousel_slider/carousel_slider.dart';
import 'package:downloadak3alaya/providers/items/filter_provider.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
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

    final title = 'home.hero_title'.tr();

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
                        Colors.black.withValues(alpha: 0.9),
                        Colors.black.withValues(alpha: 0.4),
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
                            style: GoogleFonts.cairoPlay(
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
                            child: Text(
                              'home.search'.tr(),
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
  final String Function(ItemsSubCategories) iconMapper;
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
      mainAxisAlignment: MainAxisAlignment.center,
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
          child: ScrollConfiguration(
            behavior: ScrollConfiguration.of(context).copyWith(
              dragDevices: {PointerDeviceKind.touch, PointerDeviceKind.mouse},
            ),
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
                    width: 110,
                    margin: EdgeInsets.symmetric(horizontal: 8),
                    decoration: BoxDecoration(
                      color: Colors.red.withValues(alpha: 0.05),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: Colors.white10),
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        SvgPicture.asset(
                          iconMapper(sub),
                          width: 30,
                          height: 30,
                          colorFilter: ColorFilter.mode(
                            Colors.red,
                            BlendMode.srcIn,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          context.locale.languageCode == 'ar'
                              ? sub.nameAr
                              : sub.nameEn,
                          style: const TextStyle(fontSize: 12),
                          textAlign: TextAlign.center,
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        ),
      ],
    );
  }
}

class BrowseCategorySection extends StatelessWidget {
  final String title;
  final String Function(ItemsCategories) iconMapper;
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
          child: ScrollConfiguration(
            behavior: ScrollConfiguration.of(context).copyWith(
              dragDevices: {PointerDeviceKind.touch, PointerDeviceKind.mouse},
            ),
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
                    width: 150,
                    margin: EdgeInsets.symmetric(horizontal: 8),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.05),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: Colors.red.withValues(alpha: 0.2)),
                    ),
                    child: Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          SvgPicture.asset(
                            iconMapper(cat),
                            width: 40,
                            height: 40,
                            colorFilter: const ColorFilter.mode(
                              Colors.red,
                              BlendMode.srcIn,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            context.locale.languageCode == 'ar'
                                ? cat.nameAr
                                : cat.nameEn,
                            style: const TextStyle(fontSize: 14),
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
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
      title: 'home.browse_by_category'.tr(),
      onItemTap: (category) {
        ref.read(itemFilterProvider.notifier).reset();
        ref.read(itemFilterProvider.notifier).setCategory(category);
        final filter = ref.read(itemFilterProvider);
        final queryParams = filter.toQueryParams();
        context.goNamed('find', queryParameters: queryParams);
      },
      iconMapper: (cat) {
        switch (cat) {
          case ItemsCategories.arabicMovies:
            return 'assets/svg/arabic-movies.svg'; // Film/movie feel
          case ItemsCategories.arabicSeries:
            return 'assets/svg/arabic-series.svg'; // TV series feel
          case ItemsCategories.cartoonMovies:
            return 'assets/svg/cartoon.svg'; // Animation/cartoon
          case ItemsCategories.collections:
            return 'assets/svg/collections.svg'; // Library/collection
          case ItemsCategories.englishMovies:
            return 'assets/svg/new_m.svg'; // Cinema/movies
          case ItemsCategories.englishMovie:
            return 'assets/svg/english-movies.svg'; // Cinema/movies
          case ItemsCategories.englishSeries:
            return 'assets/svg/english-series.svg'; // TV series
          case ItemsCategories.hindiMovies:
            return 'assets/svg/hindi-movies.svg'; // Theater/Bollywood feel
          case ItemsCategories.plays:
            return 'assets/svg/theater.svg'; // Stage plays
          case ItemsCategories.turkishSeries:
            return 'assets/svg/turkish-series.svg'; // Foreign series feel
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
      title: 'home.browse_by_genre'.tr(),
      onItemTap: (subCategory) {
        ref.read(itemFilterProvider.notifier).reset();
        ref.read(itemFilterProvider.notifier).setSubCategory(subCategory);
        final filter = ref.read(itemFilterProvider);
        final queryParams = filter.toQueryParams();
        context.goNamed('find', queryParameters: queryParams);
      },
      iconMapper: (name) {
        switch (name) {
          case ItemsSubCategories.drama:
            return 'assets/svg/drama.svg';
          case ItemsSubCategories.excitement:
            return 'assets/svg/exci.svg';
          case ItemsSubCategories.action:
            return 'assets/svg/action.svg';
          case ItemsSubCategories.crime:
            return 'assets/svg/crime.svg';
          case ItemsSubCategories.war:
            return 'assets/svg/war.svg';
          case ItemsSubCategories.scienceFiction:
            return 'assets/svg/fantazy.svg';
          case ItemsSubCategories.horror:
            return 'assets/svg/horror.svg';
          case ItemsSubCategories.romance:
            return 'assets/svg/romance.svg';
          case ItemsSubCategories.adventure:
            return 'assets/svg/adventure.svg';
          case ItemsSubCategories.comedy:
            return 'assets/svg/comedy.svg';
          case ItemsSubCategories.mystery:
            return 'assets/svg/mystery.svg';
          case ItemsSubCategories.dubbedInArabic:
            return 'assets/svg/translate2.svg';
          case ItemsSubCategories.dubbedInEgyptian:
            return 'assets/svg/translated1.svg';
          case ItemsSubCategories.survival:
            return 'assets/svg/survival.svg';
          case ItemsSubCategories.medical:
            return 'assets/svg/medical.svg';
          case ItemsSubCategories.prison:
            return 'assets/svg/prison.svg';
          case ItemsSubCategories.fantasy:
            return 'assets/svg/fantasy2.svg';
        }
      },
    );
  }
}

class MovieHorizontalList extends StatelessWidget {
  final String title;
  final List<ItemModel> movies;
  final VoidCallback? onSeeAll;

  const MovieHorizontalList({
    super.key,
    required this.title,
    required this.movies,
    this.onSeeAll,
  });

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final isMobile = screenWidth < 700;
    const double cardWidth = 176.0; // 160 width + 16 margin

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
              if (onSeeAll != null)
                TextButton(
                  onPressed: onSeeAll,
                  child: Text(
                    'home.see_all'.tr(),
                    style: const TextStyle(color: Colors.red),
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: LayoutBuilder(
            builder: (context, constraints) {
              final availableWidth = constraints.maxWidth;
              final double fraction = (cardWidth / availableWidth).clamp(
                0.01,
                1.0,
              );

              return CarouselSlider.builder(
                itemCount: movies.length,
                itemBuilder: (context, index, realIndex) =>
                    ItemCard(item: movies[index]),
                options: CarouselOptions(
                  height: 280,
                  viewportFraction: fraction,
                  initialPage: 0,
                  enableInfiniteScroll: true,
                  reverse: false,
                  autoPlay: true,
                  autoPlayInterval: const Duration(seconds: 5),
                  autoPlayAnimationDuration: const Duration(milliseconds: 600),
                  autoPlayCurve: Curves.easeOutCubic,
                  enlargeCenterPage: false,
                  scrollDirection: Axis.horizontal,
                  padEnds: false,
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}
