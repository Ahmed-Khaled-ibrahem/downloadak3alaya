import 'package:downloadak3alaya/model/item_model.dart';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'movie_card.dart';

class HeroSection extends StatelessWidget {
  final ItemModel? featuredItem;

  const HeroSection({super.key, this.featuredItem});

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    final isMobile = size.width < 700;

    final imageUrl =
        "https://images.unsplash.com/photo-1536440136628-849c177e76a1?q=80&w=2050&auto=format&fit=crop";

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
        image: DecorationImage(
          image: NetworkImage(imageUrl),
          fit: BoxFit.cover,
        ),
      ),
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(24),
          gradient: LinearGradient(
            begin: Alignment.bottomRight,
            colors: [
              Colors.black.withOpacity(0.9),
              Colors.black.withOpacity(0.3),
            ],
          ),
        ),
        padding: EdgeInsets.all(isMobile ? 24 : 64),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.end,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Text(
            //   featuredItem != null
            //       ? "Featured: ${featuredItem!.category}"
            //       : "Featured Today",
            //   style: const TextStyle(
            //     color: Colors.red,
            //     fontWeight: FontWeight.bold,
            //   ),
            // ),
            const SizedBox(height: 8),
            Text(
                  title,
                  style: TextStyle(
                    fontSize: isMobile ? 32 : 56,
                    fontWeight: FontWeight.bold,
                    height: 1.1,
                  ),
                )
                .animate()
                .moveY(begin: 30, end: 0, duration: Duration(seconds: 1))
                .fadeIn(),
            const SizedBox(height: 24),
            // Row(
            //   children: [
            //     ElevatedButton(
            //       onPressed: () {},
            //       style: ElevatedButton.styleFrom(
            //         backgroundColor: Colors.red,
            //         foregroundColor: Colors.white,
            //         padding: const EdgeInsets.symmetric(
            //           horizontal: 32,
            //           vertical: 20,
            //         ),
            //         shape: RoundedRectangleBorder(
            //           borderRadius: BorderRadius.circular(12),
            //         ),
            //       ),
            //       child: const Text(
            //         "Watch Now",
            //         style: TextStyle(fontWeight: FontWeight.bold),
            //       ),
            //     ),
            //     const SizedBox(width: 16),
            //     OutlinedButton(
            //       onPressed: () {},
            //       style: OutlinedButton.styleFrom(
            //         foregroundColor: Colors.white,
            //         side: const BorderSide(color: Colors.white),
            //         padding: const EdgeInsets.symmetric(
            //           horizontal: 32,
            //           vertical: 20,
            //         ),
            //         shape: RoundedRectangleBorder(
            //           borderRadius: BorderRadius.circular(12),
            //         ),
            //       ),
            //       child: const Text("Add to List"),
            //     ),
            //   ],
            // ),
          ],
        ),
      ),
    ).animate().moveY(
        begin: 30,
        end: 0,
        duration: Duration(seconds: 1)
    ).fadeIn();
  }
}

class CategorySection extends StatelessWidget {
  const CategorySection({super.key});

  final List<Map<String, dynamic>> categories = const [
    {"name": "Action", "icon": Icons.local_fire_department},
    {"name": "Comedy", "icon": Icons.emoji_emotions},
    {"name": "Drama", "icon": Icons.theater_comedy},
    {"name": "Sci-Fi", "icon": Icons.rocket_launch},
    {"name": "Horror", "icon": Icons.scuba_diving},
    {"name": "Romance", "icon": Icons.favorite},
  ];

  @override
  Widget build(BuildContext context) {
    final isMobile = MediaQuery.of(context).size.width < 700;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: EdgeInsets.symmetric(horizontal: isMobile ? 16 : 64),
          child: const Text(
            "Browse by Category",
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
          ),
        ),
        const SizedBox(height: 16),
        SizedBox(
          height: 100,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            padding: EdgeInsets.symmetric(horizontal: isMobile ? 16 : 64),
            itemCount: categories.length,
            itemBuilder: (context, index) {
              return Container(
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
                    Icon(
                      categories[index]["icon"],
                      color: Colors.red,
                      size: 30,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      categories[index]["name"],
                      style: const TextStyle(fontSize: 12),
                    ),
                  ],
                ),
              );
            },
          ),
        ),
      ],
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
