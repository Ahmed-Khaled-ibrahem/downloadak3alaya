import 'package:downloadak3alaya/core/formatters/formatters.dart';
import 'package:downloadak3alaya/core/formatters/locale_extension.dart';
import 'package:downloadak3alaya/core/widgets/auto_direction_text.dart';
import 'package:downloadak3alaya/core/widgets/loading_icon.dart';
import 'package:downloadak3alaya/core/widgets/run_action.dart';
import 'package:downloadak3alaya/features/auth/presentation/require_sign_in.dart';
import 'package:downloadak3alaya/features/cart/presentation/providers/cart_provider.dart';
import 'package:downloadak3alaya/features/cart/presentation/providers/pricing_settings_provider.dart';
import 'package:downloadak3alaya/features/catalog/domain/item_category.dart';
import 'package:downloadak3alaya/features/catalog/domain/item_model.dart';
import 'package:downloadak3alaya/features/catalog/presentation/item_details/item_details_dialog.dart';
import 'package:downloadak3alaya/features/favourites/presentation/providers/favourites_provider.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

/// Keeps the progress indicator visible long enough to be noticed.
const _settleDelay = Duration(seconds: 1);

class ItemCard extends ConsumerStatefulWidget {
  final ItemModel item;

  const ItemCard({super.key, required this.item});

  @override
  ConsumerState<ItemCard> createState() => _ItemCardState();
}

class _ItemCardState extends ConsumerState<ItemCard> {
  bool _isHovered = false;
  bool _isFavouriteLoading = false;
  bool _isCartLoading = false;

  @override
  Widget build(BuildContext context) {
    final isFavourite = ref.watch(isFavouriteProvider(widget.item.id));
    final isInCart = ref.watch(isInCartProvider(widget.item.id));

    return RepaintBoundary(
      child: MouseRegion(
        onEnter: (_) => setState(() => _isHovered = true),
        onExit: (_) => setState(() => _isHovered = false),
        child: AnimatedScale(
          scale: _isHovered ? 1.05 : 1.0,
          duration: const Duration(milliseconds: 200),
          curve: Curves.easeOut,
          child: InkWell(
            onFocusChange: (focused) => setState(() => _isHovered = focused),
            onTap: () {
              showGeneralDialog(
                context: context,
                barrierDismissible: true,
                barrierLabel: 'item.close'.tr(),
                barrierColor: Colors.black.withValues(alpha: 0.5),
                transitionDuration: const Duration(milliseconds: 300),
                pageBuilder: (context, anim1, anim2) {
                  return ItemDetailsDialog(item: widget.item);
                },
                transitionBuilder: (context, anim1, anim2, child) {
                  return FadeTransition(
                    opacity: anim1,
                    child: ScaleTransition(
                      scale: Tween<double>(begin: 0.8, end: 1.0).animate(anim1),
                      child: child,
                    ),
                  );
                },
              );
            },
            borderRadius: BorderRadius.circular(8),
            child: Container(
              width: 160,
              margin: const EdgeInsets.only(right: 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: Stack(
                        children: [
                          Image.network(
                            widget.item.image,
                            fit: BoxFit.cover,
                            height: double.infinity,
                            width: double.infinity,
                            cacheWidth: 300,
                            excludeFromSemantics: true,
                            loadingBuilder: (context, child, progress) {
                              if (progress == null) return child;
                              return const LoadingIcon();
                            },
                            frameBuilder:
                                (
                                  context,
                                  child,
                                  frame,
                                  wasSynchronouslyLoaded,
                                ) {
                                  if (wasSynchronouslyLoaded || frame != null) {
                                    return child;
                                  }
                                  return const LoadingIcon();
                                },
                            errorBuilder: (context, error, stackTrace) {
                              return const Icon(Icons.movie, size: 50);
                            },
                          ),
                          Positioned(
                            top: 8,
                            right: 8,
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 6,
                                vertical: 2,
                              ),
                              decoration: BoxDecoration(
                                color: Colors.black.withValues(alpha: 0.7),
                                borderRadius: BorderRadius.circular(4),
                              ),
                              child: Row(
                                children: [
                                  const Icon(
                                    Icons.star,
                                    color: Colors.amber,
                                    size: 12,
                                  ),
                                  const SizedBox(width: 4),
                                  Text(
                                    widget.item.rate.toString() == '0'
                                        ? '--'
                                        : widget.item.rate.toString(),
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 10,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                          Positioned(
                            top: 4,
                            left: 4,
                            child: IconButton(
                              tooltip: isFavourite
                                  ? 'item.remove_from_favourites'.tr()
                                  : 'item.add_to_favourites'.tr(),
                              onPressed: _isFavouriteLoading
                                  ? null
                                  : _toggleFavourite,
                              icon: _isFavouriteLoading
                                  ? const SizedBox(
                                      width: 22,
                                      height: 22,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 4,
                                        color: Colors.red,
                                      ),
                                    )
                                  : Icon(
                                      isFavourite
                                          ? Icons.favorite
                                          : Icons.favorite_border,
                                      color: isFavourite
                                          ? Colors.red
                                          : Colors.white,
                                      size: 25,
                                    ),
                            ),
                          ),
                          Positioned(
                            bottom: 4,
                            right: 4,
                            child: _CartButton(
                              isInCart: isInCart,
                              isLoading: _isCartLoading,
                              onPressed: _toggleCart,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  AutoDirectionText(
                    widget.item.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 14,
                    ),
                  ),
                  Text(
                    "${widget.item.year} • ${categoryLabel(widget.item.category, isArabic: context.isArabic)}",
                    style: TextStyle(color: Colors.grey[600], fontSize: 12),
                  ),
                  const SizedBox(height: 4),
                  _Price(sizeGb: widget.item.size),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _toggleFavourite() async {
    if (!requireSignIn(context, ref)) return;
    setState(() => _isFavouriteLoading = true);
    await runAction(
      () => ref.read(favouritesProvider.notifier).toggle(widget.item.id),
    );
    await Future<void>.delayed(_settleDelay);
    if (mounted) setState(() => _isFavouriteLoading = false);
  }

  Future<void> _toggleCart() async {
    if (!requireSignIn(context, ref)) return;
    setState(() => _isCartLoading = true);
    final cart = ref.read(cartProvider.notifier);
    final id = widget.item.id;
    final isInCart = ref.read(isInCartProvider(id));
    await runAction(() => isInCart ? cart.removeItem(id) : cart.addItem(id));
    await Future<void>.delayed(_settleDelay);
    if (mounted) setState(() => _isCartLoading = false);
  }
}

/// A round button that grows to say that the item is in the cart.
class _CartButton extends StatelessWidget {
  const _CartButton({
    required this.isInCart,
    required this.isLoading,
    required this.onPressed,
  });

  final bool isInCart;
  final bool isLoading;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: isInCart
          ? 'item.remove_from_cart'.tr()
          : 'item.add_to_cart'.tr(),
      child: Semantics(
        button: true,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 350),
          curve: Curves.easeInOut,
          height: 36,
          width: isInCart ? 148 : 36,
          decoration: BoxDecoration(
            color: isInCart ? const Color(0xFF15803D) : Colors.grey[700],
            borderRadius: BorderRadius.circular(18),
          ),
          clipBehavior: Clip.antiAlias,
          child: Material(
            type: MaterialType.transparency,
            child: InkWell(
              onTap: isLoading ? null : onPressed,
              focusColor: Colors.white38,
              child: Center(
                child: AnimatedSwitcher(
                  duration: const Duration(milliseconds: 250),
                  child: isLoading
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : _content(),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _content() {
    // Scrolls instead of overflowing while the button grows.
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      physics: const NeverScrollableScrollPhysics(),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            isInCart ? Icons.check_rounded : Icons.add_rounded,
            color: Colors.white,
            size: 20,
          ),
          if (isInCart) ...[
            const SizedBox(width: 6),
            Text(
              'item.added_to_cart'.tr(),
              style: const TextStyle(
                color: Colors.white,
                fontSize: 13,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _Price extends ConsumerWidget {
  const _Price({required this.sizeGb});

  final double sizeGb;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return ref
        .watch(pricingSettingsProvider)
        .when(
          data: (settings) {
            final quote = settings.quoteFor(sizeGb);
            return Row(
              children: [
                if (quote.hasDiscount) ...[
                  Text(
                    formatEgp(quote.subtotal, decimals: 2),
                    style: const TextStyle(
                      color: Colors.grey,
                      fontSize: 11,
                      decoration: TextDecoration.lineThrough,
                    ),
                  ),
                  const SizedBox(width: 6),
                ],
                Text(
                  formatEgp(quote.total, decimals: 2),
                  style: const TextStyle(
                    color: Colors.redAccent,
                    fontSize: 13,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            );
          },
          loading: () => const SizedBox(height: 16),
          error: (_, _) => const SizedBox(),
        );
  }
}
