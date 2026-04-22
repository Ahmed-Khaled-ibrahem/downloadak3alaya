import 'package:downloadak3alaya/view/home/widgets/home_sections.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../model/data_mockup/items.dart';
import '../admin/admin_bar.dart';
import '../footer/footer.dart';
import '../nav_bar/nav_bar.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      body: SingleChildScrollView(
        child: Column(
          children: [
            AdminBar(),
            // 1. Navigation Bar (Logo, Cart, Profile)
            const NavBar(),
            // 2. Hero Section
            const HeroSection(),
            const SizedBox(height: 48),
            // 3. Category Cards
            const CategorySection(),
            const SizedBox(height: 64),
            // 4. Recent Added Section (Horizontal List)
            MovieHorizontalList(
              title: "Recently Added",
              movies: mockItems, // In real app, this would be a filtered list
            ),

            const SizedBox(height: 64),

            // 5. Most Ordered Section (Horizontal List)
            MovieHorizontalList(
              title: "Most Ordered",
              movies: mockItems.reversed.toList(),
            ),

            const SizedBox(height: 80),

            // 6. Website Footer
            const WebsiteFooter(),
          ],
        ),
      ),
    );
  }
}
