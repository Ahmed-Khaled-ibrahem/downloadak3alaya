import 'package:downloadak3alaya/model/item_model.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../../providers/cart/cart_provider.dart';
import '../../../providers/favourites/favourites_provider.dart';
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

  @override
  Widget build(BuildContext context) {
    final favouritesAsync = ref.watch(favouritesProvider);
    final isFavourite =
        favouritesAsync.value?.contains(widget.item.id) ?? false;
    final cart = ref.watch(cartProvider);
    final isInCart = cart.items.any((item) => item.id == widget.item.id);

    return MouseRegion(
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
              barrierColor: Colors.black.withOpacity(0.5),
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
                          width: double.infinity,
                          loadingBuilder: (context, child, progress) {
                            if (progress == null) return child;
                            return const Center(
                              child: CircularProgressIndicator(),
                            );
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
                              color: Colors.black.withOpacity(0.7),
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
                                  widget.item.rate.toString(),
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
                            icon: Icon(
                              isFavourite
                                  ? Icons.favorite
                                  : Icons.favorite_border,
                              color: isFavourite ? Colors.red : Colors.white,
                              size: 20,
                            ),
                            onPressed: () {
                              final user =
                                  Supabase.instance.client.auth.currentUser;
                              if (user == null) {
                                showGeneralDialog(
                                  context: context,
                                  barrierDismissible: true,
                                  barrierLabel: '',
                                  pageBuilder: (_, __, ___) =>
                                      const LoginDialog(),
                                );
                                return;
                              }
                              ref
                                  .read(favouritesProvider.notifier)
                                  .toggleFavourite(widget.item.id);
                            },
                          ),
                        ),
                        Positioned(
                          bottom: 4,
                          right: 4,
                          child: IconButton(
                            icon: Icon(
                              isInCart
                                  ? Icons.shopping_cart
                                  : Icons.shopping_cart_outlined,
                              color: isInCart ? Colors.green : Colors.white,
                              size: 20,
                            ),
                            onPressed: () {
                              final user =
                                  Supabase.instance.client.auth.currentUser;
                              if (user == null) {
                                showGeneralDialog(
                                  context: context,
                                  barrierDismissible: true,
                                  barrierLabel: '',
                                  pageBuilder: (_, __, ___) =>
                                      const LoginDialog(),
                                );
                                return;
                              }
                              if (isInCart) {
                                ref
                                    .read(cartProvider.notifier)
                                    .removeItem(widget.item.id);
                              } else {
                                ref
                                    .read(cartProvider.notifier)
                                    .addItem(widget.item);
                              }
                            },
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
                  "${widget.item.year} • ${widget.item.category == 'Series' ? 'Series' : 'Movie'}",
                  style: TextStyle(color: Colors.grey[400], fontSize: 12),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
