import 'dart:ui';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../../model/item_model.dart';
import '../../../providers/cart/cart_provider.dart';
import '../../login/login_dialog.dart';

class ItemDetailsDialog extends ConsumerStatefulWidget {
  final ItemModel item;

  const ItemDetailsDialog({super.key, required this.item});

  @override
  ConsumerState<ItemDetailsDialog> createState() => _ItemDetailsDialogState();
}

class _ItemDetailsDialogState extends ConsumerState<ItemDetailsDialog> {
  late PageController _pageController;
  int _currentIndex = 0;

  @override
  void initState() {
    super.initState();
    _pageController = PageController();
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isInCart = ref.read(isInCartProvider(widget.item.id));
    final size = MediaQuery.of(context).size;
    final isMobile = size.width < 700;

    final bool showCarousel =
        widget.item.category.toLowerCase() == 'collections' &&
        widget.item.images.length > 1;

    return BackdropFilter(
      filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
      child: Dialog(
        backgroundColor: Colors.transparent,
        elevation: 0,
        child: SelectionArea(
          child: Container(
            width: isMobile ? size.width * 0.9 : 800,
            height: size.height * 0.85,
            decoration: BoxDecoration(
              color: const Color(0xFF1A1A1A),
              borderRadius: BorderRadius.circular(24),
              border: Border.all(color: Colors.white10),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.5),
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
                    // Hero Image Area
                    Stack(
                      children: [
                        if (showCarousel)
                          SizedBox(
                            height: isMobile ? 250 : 400,
                            width: double.infinity,
                            child: GestureDetector(
                              onHorizontalDragEnd: (details) {
                                if (details.primaryVelocity == null) return;
                                if (details.primaryVelocity! > 0) {
                                  if (_currentIndex > 0) {
                                    _pageController.previousPage(
                                      duration: const Duration(
                                        milliseconds: 300,
                                      ),
                                      curve: Curves.easeInOut,
                                    );
                                  }
                                } else {
                                  if (_currentIndex <
                                      widget.item.images.length - 1) {
                                    _pageController.nextPage(
                                      duration: const Duration(
                                        milliseconds: 300,
                                      ),
                                      curve: Curves.easeInOut,
                                    );
                                  }
                                }
                              },
                              child: PageView.builder(
                                controller: _pageController,
                                onPageChanged: (index) {
                                  setState(() {
                                    _currentIndex = index;
                                  });
                                },
                                itemCount: widget.item.images.length,
                                itemBuilder: (context, index) {
                                  return Container(
                                    decoration: BoxDecoration(
                                      image: DecorationImage(
                                        image: NetworkImage(
                                          widget.item.images[index],
                                        ),
                                        fit: BoxFit.cover,
                                      ),
                                    ),
                                  );
                                },
                              ),
                            ),
                          )
                        else
                          Container(
                            height: isMobile ? 250 : 400,
                            width: double.infinity,
                            decoration: BoxDecoration(
                              image: DecorationImage(
                                image: NetworkImage(widget.item.image),
                                fit: BoxFit.cover,
                              ),
                            ),
                          ),
                        Container(
                          height: isMobile ? 250 : 400,
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              begin: Alignment.topCenter,
                              end: Alignment.bottomCenter,
                              colors: [
                                Colors.transparent,
                                const Color(0xFF1A1A1A).withOpacity(0.8),
                                const Color(0xFF1A1A1A),
                              ],
                            ),
                          ),
                        ),
                        if (showCarousel)
                          Positioned(
                            bottom: 20,
                            left: 0,
                            right: 0,
                            child: Center(
                              child: SingleChildScrollView(
                                scrollDirection: Axis.horizontal,
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 16,
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: List.generate(
                                    widget.item.images.length,
                                    (index) => Container(
                                      margin: const EdgeInsets.symmetric(
                                        horizontal: 4,
                                      ),
                                      width: _currentIndex == index ? 12 : 8,
                                      height: _currentIndex == index ? 12 : 8,
                                      decoration: BoxDecoration(
                                        color: _currentIndex == index
                                            ? Colors.white
                                            : Colors.white54,
                                        shape: BoxShape.circle,
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ),
                        if (showCarousel) ...[
                          Positioned(
                            left: 16,
                            top: 0,
                            bottom: 0,
                            child: Center(
                              child: IconButton(
                                onPressed: _currentIndex > 0
                                    ? () {
                                        _pageController.previousPage(
                                          duration: const Duration(
                                            milliseconds: 300,
                                          ),
                                          curve: Curves.easeInOut,
                                        );
                                      }
                                    : null,
                                icon: const Icon(
                                  Icons.arrow_forward_ios,
                                  color: Colors.white,
                                ),
                                style: IconButton.styleFrom(
                                  backgroundColor: _currentIndex > 0
                                      ? Colors.black54
                                      : Colors.black26,
                                  padding: const EdgeInsets.all(8),
                                ),
                              ),
                            ),
                          ),
                          Positioned(
                            right: 16,
                            top: 0,
                            bottom: 0,
                            child: Center(
                              child: IconButton(
                                onPressed:
                                    _currentIndex <
                                        widget.item.images.length - 1
                                    ? () {
                                        _pageController.nextPage(
                                          duration: const Duration(
                                            milliseconds: 300,
                                          ),
                                          curve: Curves.easeInOut,
                                        );
                                      }
                                    : null,
                                icon: const Icon(
                                  Icons.arrow_back_ios,
                                  color: Colors.white,
                                ),
                                style: IconButton.styleFrom(
                                  backgroundColor:
                                      _currentIndex <
                                          widget.item.images.length - 1
                                      ? Colors.black54
                                      : Colors.black26,
                                  padding: const EdgeInsets.all(8),
                                ),
                              ),
                            ),
                          ),
                        ],
                        Positioned(
                          top: 16,
                          right: 16,
                          child: IconButton(
                            onPressed: () => context.pop(),
                            icon: const Icon(Icons.close, color: Colors.white),
                            style: IconButton.styleFrom(
                              backgroundColor: Colors.black54,
                              padding: const EdgeInsets.all(8),
                            ),
                          ),
                        ),
                      ],
                    ),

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
                                child: Text(
                                  widget.item.title,
                                  style: TextStyle(
                                    fontSize: isMobile ? 24 : 36,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.white,
                                  ),
                                ),
                              ),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 12,
                                  vertical: 6,
                                ),
                                decoration: BoxDecoration(
                                  color: Colors.amber.withOpacity(0.2),
                                  borderRadius: BorderRadius.circular(12),
                                  border: Border.all(
                                    color: Colors.amber.withOpacity(0.5),
                                  ),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    const Icon(
                                      Icons.star,
                                      color: Colors.amber,
                                      size: 20,
                                    ),
                                    const SizedBox(width: 4),
                                    Text(
                                      widget.item.rate.toString() == '0'
                                          ? '--'
                                          : widget.item.rate.toString(),
                                      style: const TextStyle(
                                        color: Colors.amber,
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
                              _buildMetaTag(widget.item.category, Colors.red),
                              _buildMetaTag(
                                widget.item.subCategory,
                                Colors.blue,
                              ),
                              _buildMetaTag(widget.item.quality, Colors.green),
                              _buildMetaTag(widget.item.year, Colors.orange),
                              _buildMetaTag(
                                "${widget.item.size} GB",
                                Colors.purple,
                              ),
                              if (widget.item.numberOfSessions != null)
                                _buildMetaTag(
                                  'item.sessions'.tr(
                                    args: [
                                      widget.item.numberOfSessions.toString(),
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
                              color: Colors.grey,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            widget.item.description.isNotEmpty
                                ? widget.item.description
                                : 'item.no_description'.tr(),
                            style: TextStyle(
                              fontSize: 16,
                              color: Colors.white.withOpacity(0.8),
                              height: 1.5,
                            ),
                          ),
                          const SizedBox(height: 32),

                          // Action Buttons
                          Row(
                            children: [
                              Expanded(
                                child: ElevatedButton.icon(
                                  onPressed: () {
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
                                        pageBuilder: (_, __, ___) =>
                                            const LoginDialog(),
                                      );
                                      return;
                                    }
                                    if (isInCart) {
                                      ref
                                          .read(cartControllerProvider)
                                          .removeItem(widget.item.id);
                                    } else {
                                      ref
                                          .read(cartControllerProvider)
                                          .addItem(widget.item.id);
                                    }
                                  },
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
                                    foregroundColor: Colors.white,
                                    side: const BorderSide(
                                      color: Colors.white24,
                                    ),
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
      ),
    );
  }

  Widget _buildMetaTag(String? label, Color color) {
    if (label == null || label.isEmpty) return const SizedBox();
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: color,
          fontSize: 12,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}
