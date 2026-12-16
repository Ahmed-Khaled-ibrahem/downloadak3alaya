import 'package:downloadak3alaya/const/items_categories.dart';
import 'package:downloadak3alaya/model/item_model.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../../app/helpers/loading_widget.dart';
import '../../../providers/cart/cart_provider.dart';
import '../../../providers/favourites/favourites_provider.dart';
import '../../../providers/global/global_provider.dart';
import 'item_details_dialog.dart';
import '../../login/login_dialog.dart';

class ItemCard extends ConsumerStatefulWidget {
  final ItemModel item;

  const ItemCard({super.key, required this.item});

  @override
  ConsumerState<ItemCard> createState() => _ItemCardState();
}

class _ItemCardState extends ConsumerState<ItemCard> {
  bool _isHovered = false;
  bool isFavouriteLoading = false;
  bool isCartLoading = false;

  @override
  Widget build(BuildContext context) {
    final isFavourite = ref.watch(isFavouriteProvider(widget.item.id));
    final isInCart = ref.watch(isInCartProvider(widget.item.id));
    final globalAsync = ref.watch(globalVariablesProvider);

    return RepaintBoundary(
      child: MouseRegion(
        onEnter: (_) => setState(() => _isHovered = true),
        onExit: (_) => setState(() => _isHovered = false),
        child: AnimatedScale(
          scale: _isHovered ? 1.05 : 1.0,
          duration: const Duration(milliseconds: 200),
          curve: Curves.easeOut,
          child: InkWell(
            onTap: () {
              showGeneralDialog(
                context: context,
                barrierDismissible: true,
                barrierLabel: '',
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
                            cacheHeight: 300,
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
                              onPressed: isFavouriteLoading
                                  ? null
                                  : () async {
                                      final user = Supabase
                                          .instance
                                          .client
                                          .auth
                                          .currentUser;

                                      if (user == null) {
                                        showGeneralDialog(
                                          context: context,
                                          barrierDismissible: true,
                                          barrierLabel: '',
                                          pageBuilder: (_, _, _) =>
                                              const LoginDialog(),
                                        );
                                        return;
                                      }

                                      setState(() {
                                        isFavouriteLoading = true;
                                      });

                                      await ref
                                          .read(favouritesControllerProvider)
                                          .toggle(widget.item.id);

                                      Future.delayed(
                                        const Duration(seconds: 1),
                                        () {
                                          if (mounted) {
                                            setState(() {
                                              isFavouriteLoading = false;
                                            });
                                          }
                                        },
                                      );
                                    },
                              icon: isFavouriteLoading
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
                            child: GestureDetector(
                              onTap: isCartLoading
                                  ? null
                                  : () async {
                                      final user = Supabase
                                          .instance
                                          .client
                                          .auth
                                          .currentUser;

                                      if (user == null) {
                                        showGeneralDialog(
                                          context: context,
                                          barrierDismissible: true,
                                          barrierLabel: '',
                                          pageBuilder: (_, _, _) =>
                                              const LoginDialog(),
                                        );
                                        return;
                                      }

                                      setState(() {
                                        isCartLoading = true;
                                      });

                                      if (isInCart) {
                                        await ref
                                            .read(cartControllerProvider)
                                            .removeItem(widget.item.id);
                                      } else {
                                        await ref
                                            .read(cartControllerProvider)
                                            .addItem(widget.item.id);
                                      }

                                      Future.delayed(
                                        const Duration(seconds: 1),
                                        () {
                                          if (mounted) {
                                            setState(() {
                                              isCartLoading = false;
                                            });
                                          }
                                        },
                                      );
                                    },
                              child: AnimatedContainer(
                                duration: const Duration(milliseconds: 350),
                                curve: Curves.easeInOut,
                                height: 36,
                                width: isInCart ? 148 : 36,
                                decoration: BoxDecoration(
                                  color: isInCart
                                      ? const Color(0xFF16A34A)
                                      : Colors.grey,
                                  borderRadius: BorderRadius.circular(18),
                                ),
                                clipBehavior: Clip.antiAlias,
                                child: Center(
                                  child: AnimatedSwitcher(
                                    duration: const Duration(milliseconds: 250),
                                    child: isCartLoading
                                        ? Padding(
                                            padding: const EdgeInsets.all(8.0),
                                            child: SizedBox(
                                              width: 18,
                                              height: 18,
                                              child:
                                                  const CircularProgressIndicator(
                                                    strokeWidth: 2,
                                                    color: Colors.white,
                                                  ),
                                            ),
                                          )
                                        : Row(
                                            mainAxisAlignment:
                                                MainAxisAlignment.center,
                                            children: [
                                              AnimatedSwitcher(
                                                duration: const Duration(
                                                  milliseconds: 300,
                                                ),
                                                transitionBuilder:
                                                    (child, anim) =>
                                                        RotationTransition(
                                                          turns: anim,
                                                          child:
                                                              ScaleTransition(
                                                                scale: anim,
                                                                child: child,
                                                              ),
                                                        ),
                                                child: Icon(
                                                  isInCart
                                                      ? Icons.check_rounded
                                                      : Icons.add_rounded,
                                                  key: ValueKey(isInCart),
                                                  color: Colors.white,
                                                  size: 20,
                                                ),
                                              ),

                                              AnimatedSize(
                                                duration: const Duration(
                                                  milliseconds: 300,
                                                ),
                                                curve: Curves.easeInOut,
                                                child: isInCart
                                                    ? const Padding(
                                                        padding:
                                                            EdgeInsets.only(
                                                              left: 6,
                                                              right: 4,
                                                            ),
                                                        child: Text(
                                                          'Added to cart',
                                                          style: TextStyle(
                                                            color: Colors.white,
                                                            fontSize: 13,
                                                            fontWeight:
                                                                FontWeight.w500,
                                                          ),
                                                        ),
                                                      )
                                                    : const SizedBox.shrink(),
                                              ),
                                            ],
                                          ),
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    widget.item.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 14,
                    ),
                  ),
                  Text(
                    "${widget.item.year} • ${_getCategory(widget.item.category, context.locale.languageCode == 'ar')}",
                    style: TextStyle(color: Colors.grey[600], fontSize: 12),
                  ),
                  const SizedBox(height: 4),
                  _buildPrice(globalAsync),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  String _getCategory(String category, bool isArabic) {
    final ItemsCategories cat = ItemsCategories.values.firstWhere(
      (element) => element.name == category,
      orElse: () => ItemsCategories.hindiMovies,
    );
    return isArabic ? cat.nameAr : cat.nameEn;
  }

  Widget _buildPrice(AsyncValue globalAsync) {
    return globalAsync.when(
      data: (global) {
        final double basePrice =
            (widget.item.size * global.pricePerGiGa) / 100.0;
        final double discountedPrice =
            basePrice * (1 - global.discountPercentage);
        final hasDiscount = global.discountPercentage > 0;

        return Row(
          children: [
            if (hasDiscount) ...[
              Text(
                "${basePrice.toStringAsFixed(2)} EGP",
                style: const TextStyle(
                  color: Colors.grey,
                  fontSize: 11,
                  decoration: TextDecoration.lineThrough,
                ),
              ),
              const SizedBox(width: 6),
            ],
            Text(
              "${discountedPrice.toStringAsFixed(2)} EGP",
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
