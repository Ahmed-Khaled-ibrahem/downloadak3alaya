import 'package:downloadak3alaya/core/formatters/formatters.dart';
import 'package:downloadak3alaya/core/formatters/locale_extension.dart';
import 'package:downloadak3alaya/core/theme/app_colors.dart';
import 'package:downloadak3alaya/core/theme/app_palette.dart';
import 'package:downloadak3alaya/core/theme/app_text_styles.dart';
import 'package:downloadak3alaya/core/widgets/auto_direction_text.dart';
import 'package:downloadak3alaya/features/catalog/domain/item_category.dart';
import 'package:downloadak3alaya/features/catalog/domain/item_model.dart';
import 'package:material_ui/material_ui.dart';

/// A compact grid of posters, used by the cart and the order items.
class SliverPosterGrid extends StatelessWidget {
  const SliverPosterGrid({
    super.key,
    required this.items,
    this.maxColumns = 7,
    this.captionFlex = 1,
    this.footerBuilder,
    this.actionBuilder,
  });

  final List<ItemModel> items;

  /// The number of columns on very wide screens.
  final int maxColumns;

  /// The height of the caption, where the poster takes 3.
  final int captionFlex;

  /// Extra content below the size.
  final Widget Function(ItemModel item)? footerBuilder;

  /// A button on the corner of the poster.
  final Widget Function(ItemModel item)? actionBuilder;

  @override
  Widget build(BuildContext context) {
    final columns = switch (MediaQuery.of(context).size.width) {
      > 1600 => maxColumns,
      > 1200 => 6,
      > 900 => 5,
      > 700 => 4,
      > 500 => 3,
      _ => 2,
    };

    return SliverGrid(
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: columns,
        crossAxisSpacing: 8,
        mainAxisSpacing: 12,
        childAspectRatio: 0.7,
      ),
      delegate: SliverChildBuilderDelegate((context, index) {
        final item = items[index];
        return RepaintBoundary(
          child: _PosterCard(
            item: item,
            captionFlex: captionFlex,
            footer: footerBuilder?.call(item),
            action: actionBuilder?.call(item),
          ),
        );
      }, childCount: items.length),
    );
  }
}

class _PosterCard extends StatelessWidget {
  const _PosterCard({
    required this.item,
    required this.captionFlex,
    this.footer,
    this.action,
  });

  final ItemModel item;
  final int captionFlex;
  final Widget? footer;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final category = categoryLabel(item.category, isArabic: context.isArabic);

    return Container(
      decoration: BoxDecoration(
        color: palette.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: palette.border, width: 0.5),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            flex: 3,
            child: Stack(
              fit: StackFit.expand,
              children: [
                Image.network(
                  item.image,
                  fit: BoxFit.cover,
                  excludeFromSemantics: true,
                  errorBuilder: (_, _, _) => ColoredBox(
                    color: palette.border.withValues(alpha: 0.2),
                    child: const Center(
                      child: Icon(Icons.movie_outlined, size: 24),
                    ),
                  ),
                ),
                DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        Colors.black.withValues(alpha: 0.3),
                        Colors.transparent,
                      ],
                      stops: const [0.0, 0.3],
                    ),
                  ),
                ),
                if (action case final action?)
                  Positioned(top: 4, right: 4, child: action),
              ],
            ),
          ),
          Expanded(
            flex: captionFlex,
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  AutoDirectionText(
                    item.title,
                    style: AppTextStyles.bodyLarge.copyWith(
                      color: palette.textPrimary,
                      fontWeight: FontWeight.bold,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 2),
                  Text(
                    '${item.year} • $category',
                    style: TextStyle(color: palette.textSecondary),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 2),
                  Text(
                    formatSize(item.size),
                    style: const TextStyle(
                      color: AppColors.primary,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  ?footer,
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
