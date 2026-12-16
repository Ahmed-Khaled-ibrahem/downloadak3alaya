import 'dart:ui';

import 'package:downloadak3alaya/core/formatters/locale_extension.dart';
import 'package:downloadak3alaya/features/catalog/domain/item_category.dart';
import 'package:downloadak3alaya/features/catalog/domain/item_sub_category.dart';
import 'package:downloadak3alaya/features/catalog/presentation/open_search.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:material_ui/material_ui.dart';

class CategorySection extends ConsumerWidget {
  const CategorySection({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return _BrowseSection(
      title: 'home.browse_by_category'.tr(),
      tiles: [
        for (final category in ItemCategory.values)
          _BrowseTile(
            width: 150,
            iconSize: 40,
            fontSize: 14,
            color: Colors.white.withValues(alpha: 0.05),
            borderColor: Colors.red.withValues(alpha: 0.2),
            icon: _categoryIcon(category),
            label: category.localizedName(isArabic: context.isArabic),
            onTap: () => openSearch(context, ref, category: category.name),
          ),
      ],
    );
  }
}

class SubCategorySection extends ConsumerWidget {
  const SubCategorySection({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return _BrowseSection(
      title: 'home.browse_by_genre'.tr(),
      tiles: [
        for (final subCategory in ItemSubCategory.values)
          _BrowseTile(
            width: 110,
            iconSize: 30,
            fontSize: 12,
            color: Colors.red.withValues(alpha: 0.05),
            borderColor: Colors.white10,
            icon: _subCategoryIcon(subCategory),
            label: subCategory.localizedName(isArabic: context.isArabic),
            onTap: () =>
                openSearch(context, ref, subCategory: subCategory.name),
          ),
      ],
    );
  }
}

/// A title above a row of tiles that scrolls sideways.
class _BrowseSection extends StatelessWidget {
  const _BrowseSection({required this.title, required this.tiles});

  final String title;
  final List<Widget> tiles;

  @override
  Widget build(BuildContext context) {
    final isMobile = MediaQuery.of(context).size.width < 700;
    final padding = EdgeInsets.symmetric(horizontal: isMobile ? 16 : 64);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: padding,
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
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: padding,
              children: tiles,
            ),
          ),
        ),
      ],
    );
  }
}

class _BrowseTile extends StatelessWidget {
  const _BrowseTile({
    required this.width,
    required this.iconSize,
    required this.fontSize,
    required this.color,
    required this.borderColor,
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final double width;
  final double iconSize;
  final double fontSize;
  final Color color;
  final Color borderColor;
  final String icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        width: width,
        margin: const EdgeInsets.symmetric(horizontal: 8),
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: borderColor),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            SvgPicture.asset(
              icon,
              width: iconSize,
              height: iconSize,
              colorFilter: const ColorFilter.mode(Colors.red, BlendMode.srcIn),
            ),
            const SizedBox(height: 8),
            Text(
              label,
              style: TextStyle(fontSize: fontSize),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}

String _categoryIcon(ItemCategory category) => switch (category) {
  ItemCategory.arabicMovies => 'assets/svg/arabic-movies.svg',
  ItemCategory.arabicSeries => 'assets/svg/arabic-series.svg',
  ItemCategory.cartoonMovies => 'assets/svg/cartoon.svg',
  ItemCategory.collections => 'assets/svg/collections.svg',
  ItemCategory.englishMovies => 'assets/svg/new_m.svg',
  ItemCategory.englishMovie => 'assets/svg/english-movies.svg',
  ItemCategory.englishSeries => 'assets/svg/english-series.svg',
  ItemCategory.hindiMovies => 'assets/svg/hindi-movies.svg',
  ItemCategory.plays => 'assets/svg/theater.svg',
  ItemCategory.turkishSeries => 'assets/svg/turkish-series.svg',
};

String _subCategoryIcon(ItemSubCategory subCategory) => switch (subCategory) {
  ItemSubCategory.drama => 'assets/svg/drama.svg',
  ItemSubCategory.excitement => 'assets/svg/exci.svg',
  ItemSubCategory.action => 'assets/svg/action.svg',
  ItemSubCategory.crime => 'assets/svg/crime.svg',
  ItemSubCategory.war => 'assets/svg/war.svg',
  ItemSubCategory.scienceFiction => 'assets/svg/fantazy.svg',
  ItemSubCategory.horror => 'assets/svg/horror.svg',
  ItemSubCategory.romance => 'assets/svg/romance.svg',
  ItemSubCategory.adventure => 'assets/svg/adventure.svg',
  ItemSubCategory.comedy => 'assets/svg/comedy.svg',
  ItemSubCategory.mystery => 'assets/svg/mystery.svg',
  ItemSubCategory.dubbedInArabic => 'assets/svg/translate2.svg',
  ItemSubCategory.dubbedInEgyptian => 'assets/svg/translated1.svg',
  ItemSubCategory.survival => 'assets/svg/survival.svg',
  ItemSubCategory.medical => 'assets/svg/medical.svg',
  ItemSubCategory.prison => 'assets/svg/prison.svg',
  ItemSubCategory.fantasy => 'assets/svg/fantasy2.svg',
};
