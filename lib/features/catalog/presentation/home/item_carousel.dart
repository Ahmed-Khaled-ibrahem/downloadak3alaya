import 'package:carousel_slider/carousel_slider.dart';
import 'package:downloadak3alaya/core/widgets/on_screen.dart';
import 'package:downloadak3alaya/features/catalog/domain/item_model.dart';
import 'package:downloadak3alaya/features/catalog/presentation/widgets/item_card.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:material_ui/material_ui.dart';

class ItemCarousel extends StatelessWidget {
  final String title;
  final List<ItemModel> movies;
  final VoidCallback? onSeeAll;

  const ItemCarousel({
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

              return OnScreen(
                builder: (context, isVisible) => CarouselSlider.builder(
                  itemCount: movies.length,
                  itemBuilder: (context, index, realIndex) =>
                      ItemCard(item: movies[index]),
                  options: CarouselOptions(
                    height: 280,
                    viewportFraction: fraction,
                    initialPage: 0,
                    enableInfiniteScroll: true,
                    reverse: false,
                    autoPlay: isVisible,
                    autoPlayInterval: const Duration(seconds: 5),
                    autoPlayAnimationDuration: const Duration(
                      milliseconds: 600,
                    ),
                    autoPlayCurve: Curves.easeOutCubic,
                    enlargeCenterPage: false,
                    scrollDirection: Axis.horizontal,
                    padEnds: false,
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
