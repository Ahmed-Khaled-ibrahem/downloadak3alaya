import 'package:downloadak3alaya/core/formatters/locale_extension.dart';
import 'package:downloadak3alaya/core/theme/app_palette.dart';
import 'package:downloadak3alaya/core/widgets/auto_direction_text.dart';
import 'package:downloadak3alaya/core/widgets/error_icon.dart';
import 'package:downloadak3alaya/core/widgets/loading_icon.dart';
import 'package:downloadak3alaya/core/widgets/run_action.dart';
import 'package:downloadak3alaya/features/auth/presentation/require_sign_in.dart';
import 'package:downloadak3alaya/features/cart/presentation/providers/cart_provider.dart';
import 'package:downloadak3alaya/features/catalog/domain/item_category.dart';
import 'package:downloadak3alaya/features/catalog/domain/item_model.dart';
import 'package:downloadak3alaya/features/catalog/domain/item_quality.dart';
import 'package:downloadak3alaya/features/catalog/domain/item_sub_category.dart';
import 'package:downloadak3alaya/features/catalog/presentation/item_details/item_details_poster.dart';
import 'package:downloadak3alaya/features/catalog/presentation/providers/search_results_provider.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

class ItemDetailsDialog extends ConsumerStatefulWidget {
  final ItemModel item;

  const ItemDetailsDialog({super.key, required this.item});

  @override
  ConsumerState<ItemDetailsDialog> createState() => _ItemDetailsDialogState();
}

class _ItemDetailsDialogState extends ConsumerState<ItemDetailsDialog> {
  @override
  Widget build(BuildContext context) {
    final isInCart = ref.watch(isInCartProvider(widget.item.id));
    final size = MediaQuery.of(context).size;
    final isMobile = size.width < 700;
    final palette = context.palette;
    final ratingColor = _readable(Colors.amber);

    return Dialog(
      backgroundColor: Colors.transparent,
      elevation: 0,
      child: SelectionArea(
        child: Container(
          width: isMobile ? size.width * 0.9 : 800,
          height: size.height * 0.85,
          decoration: BoxDecoration(
            color: palette.surface,
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: palette.border),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.5),
                blurRadius: 30,
                spreadRadius: 10,
              ),
            ],
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(24),
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  ItemDetailsPoster(item: widget.item),

                  // Content Area
                  Padding(
                    padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Title and Rating
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              child: AutoDirectionText(
                                widget.item.title,
                                style: TextStyle(
                                  fontSize: isMobile ? 24 : 36,
                                  fontWeight: FontWeight.bold,
                                  color: palette.textPrimary,
                                ),
                              ),
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 6,
                              ),
                              decoration: BoxDecoration(
                                color: Colors.amber.withValues(alpha: 0.2),
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(
                                  color: Colors.amber.withValues(alpha: 0.5),
                                ),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(
                                    Icons.star,
                                    color: ratingColor,
                                    size: 20,
                                  ),
                                  const SizedBox(width: 4),
                                  Text(
                                    widget.item.rate.toString() == '0'
                                        ? '--'
                                        : widget.item.rate.toString(),
                                    style: TextStyle(
                                      color: ratingColor,
                                      fontWeight: FontWeight.bold,
                                      fontSize: 16,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),

                        // Tags / Metadata
                        Wrap(
                          spacing: 12,
                          runSpacing: 12,
                          children: [
                            _buildMetaTag(
                              categoryLabel(
                                widget.item.category,
                                isArabic: context.isArabic,
                              ),
                              Colors.red,
                            ),
                            _buildMetaTag(
                              subCategoryLabel(
                                widget.item.subCategory,
                                isArabic: context.isArabic,
                              ),
                              Colors.blue,
                            ),
                            _buildMetaTag(
                              qualityLabel(
                                widget.item.quality,
                                isArabic: context.isArabic,
                              ),
                              Colors.green,
                            ),
                            _buildMetaTag(widget.item.year, Colors.orange),
                            _buildMetaTag(
                              "${widget.item.size} GB",
                              Colors.purple,
                            ),
                            if (widget.item.numberOfSeasons != null)
                              _buildMetaTag(
                                'item.sessions'.tr(
                                  args: [
                                    widget.item.numberOfSeasons.toString(),
                                  ],
                                ),
                                Colors.pink,
                              ),
                            if (widget.item.numberOfEpisodes != null)
                              _buildMetaTag(
                                'item.episodes'.tr(
                                  args: [
                                    widget.item.numberOfEpisodes.toString(),
                                  ],
                                ),
                                Colors.cyan,
                              ),
                          ],
                        ),
                        const SizedBox(height: 24),

                        // Description
                        Text(
                          'item.description'.tr(),
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: palette.textSecondary,
                          ),
                        ),
                        const SizedBox(height: 8),
                        _Description(item: widget.item),
                        const SizedBox(height: 32),

                        // Action Buttons
                        Row(
                          children: [
                            Expanded(
                              child: ElevatedButton.icon(
                                onPressed: () => _toggleCart(isInCart),
                                icon: Icon(
                                  isInCart
                                      ? Icons.remove_shopping_cart
                                      : Icons.add_shopping_cart,
                                ),
                                label: Text(
                                  isInCart
                                      ? 'item.remove_from_cart'.tr()
                                      : 'item.add_to_cart'.tr(),
                                ),
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: isInCart
                                      ? Colors.orange
                                      : Colors.red,
                                  foregroundColor: Colors.white,
                                  padding: const EdgeInsets.symmetric(
                                    vertical: 20,
                                  ),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(width: 16),
                            Expanded(
                              child: OutlinedButton.icon(
                                onPressed: () => context.pop(),
                                icon: const Icon(Icons.close),
                                label: Text('item.close'.tr()),
                                style: OutlinedButton.styleFrom(
                                  foregroundColor: palette.textPrimary,
                                  side: BorderSide(color: palette.border),
                                  padding: const EdgeInsets.symmetric(
                                    vertical: 20,
                                  ),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                ),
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
          ),
        ),
      ),
    );
  }

  /// The bright tag colors are too light for text on a white dialog.
  Color _readable(Color color) =>
      context.palette.isDark ? color : Color.lerp(color, Colors.black, 0.45)!;

  Widget _buildMetaTag(String? label, Color color) {
    if (label == null || label.isEmpty) return const SizedBox();
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: color.withValues(alpha: 0.3)),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: _readable(color),
          fontSize: 12,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }

  void _toggleCart(bool isInCart) {
    if (!requireSignIn(context, ref)) return;
    final cart = ref.read(cartProvider.notifier);
    final id = widget.item.id;
    runAction(() => isInCart ? cart.removeItem(id) : cart.addItem(id));
  }
}

class _Description extends ConsumerWidget {
  const _Description({required this.item});

  final ItemModel item;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final description = switch (item.description) {
      final description? => AsyncData(description),
      null => ref.watch(itemDescriptionProvider(item.id)),
    };
    return description.when(
      data: (text) => AutoDirectionText(
        text.isNotEmpty ? text : 'item.no_description'.tr(),
        style: TextStyle(
          fontSize: 16,
          color: context.palette.textPrimary.withValues(alpha: 0.8),
          height: 1.5,
        ),
      ),
      loading: () => const LoadingIcon(),
      error: (_, _) => const ErrorIcon(),
    );
  }
}
