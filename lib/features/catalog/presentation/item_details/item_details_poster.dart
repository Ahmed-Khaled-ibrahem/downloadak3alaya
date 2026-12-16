import 'package:downloadak3alaya/core/theme/app_palette.dart';
import 'package:downloadak3alaya/features/catalog/domain/item_category.dart';
import 'package:downloadak3alaya/features/catalog/domain/item_model.dart';
import 'package:downloadak3alaya/features/catalog/presentation/item_details/full_screen_image.dart';
import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

/// The poster on top of the details. A collection shows all its images, one
/// at a time.
class ItemDetailsPoster extends StatefulWidget {
  const ItemDetailsPoster({super.key, required this.item});

  final ItemModel item;

  @override
  State<ItemDetailsPoster> createState() => _ItemDetailsPosterState();
}

class _ItemDetailsPosterState extends State<ItemDetailsPoster> {
  final _pageController = PageController();
  int _currentIndex = 0;

  bool get _showCarousel =>
      widget.item.category == ItemCategory.collections.name &&
      widget.item.images.length > 1;

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _showFullScreen() => showFullScreenImage(
    context,
    _showCarousel ? widget.item.images[_currentIndex] : widget.item.image,
  );

  void _previous() => _pageController.previousPage(
    duration: const Duration(milliseconds: 300),
    curve: Curves.easeInOut,
  );

  void _next() => _pageController.nextPage(
    duration: const Duration(milliseconds: 300),
    curve: Curves.easeInOut,
  );

  @override
  Widget build(BuildContext context) {
    final isMobile = MediaQuery.of(context).size.width < 700;
    final showCarousel = _showCarousel;
    final background = context.palette.surface;
    final isRtl = Directionality.of(context) == TextDirection.rtl;

    return Stack(
      children: [
        GestureDetector(
          onTap: _showFullScreen,
          child: showCarousel
              ? SizedBox(
                  height: isMobile ? 250 : 400,
                  width: double.infinity,
                  child: GestureDetector(
                    onHorizontalDragEnd: (details) {
                      final velocity = details.primaryVelocity;
                      if (velocity == null) return;
                      // The next image comes from the left in Arabic.
                      if (isRtl ? velocity < 0 : velocity > 0) {
                        if (_currentIndex > 0) {
                          _previous();
                        }
                      } else {
                        if (_currentIndex < widget.item.images.length - 1) {
                          _next();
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
                              image: NetworkImage(widget.item.images[index]),
                              fit: BoxFit.cover,
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                )
              : Container(
                  height: isMobile ? 250 : 400,
                  width: double.infinity,
                  decoration: BoxDecoration(
                    image: DecorationImage(
                      image: NetworkImage(widget.item.image),
                      fit: BoxFit.cover,
                    ),
                  ),
                ),
        ),
        // Lets taps and swipes through to the image.
        IgnorePointer(
          child: Container(
            height: isMobile ? 250 : 400,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Colors.transparent,
                  background.withValues(alpha: 0.8),
                  background,
                ],
              ),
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
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: List.generate(
                    widget.item.images.length,
                    (index) => Container(
                      margin: const EdgeInsets.symmetric(horizontal: 4),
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
          PositionedDirectional(
            start: 16,
            top: 0,
            bottom: 0,
            child: Center(
              child: IconButton(
                onPressed: _currentIndex > 0 ? _previous : null,
                tooltip: 'item.previous_image'.tr(),
                icon: const Icon(Icons.arrow_back_ios, color: Colors.white),
                style: IconButton.styleFrom(
                  backgroundColor: _currentIndex > 0
                      ? Colors.black54
                      : Colors.black26,
                  padding: const EdgeInsets.all(8),
                ),
              ),
            ),
          ),
          PositionedDirectional(
            end: 16,
            top: 0,
            bottom: 0,
            child: Center(
              child: IconButton(
                onPressed: _currentIndex < widget.item.images.length - 1
                    ? _next
                    : null,
                tooltip: 'item.next_image'.tr(),
                icon: const Icon(Icons.arrow_forward_ios, color: Colors.white),
                style: IconButton.styleFrom(
                  backgroundColor: _currentIndex < widget.item.images.length - 1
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
          left: 16,
          child: IconButton(
            onPressed: _showFullScreen,
            icon: const Icon(
              Icons.fullscreen_rounded,
              color: Colors.white,
              size: 22,
            ),
            tooltip: 'item.full_screen'.tr(),
            style: IconButton.styleFrom(
              backgroundColor: Colors.black54,
              padding: const EdgeInsets.all(8),
            ),
          ),
        ),
        Positioned(
          top: 16,
          right: 16,
          child: IconButton(
            onPressed: () => context.pop(),
            tooltip: 'item.close'.tr(),
            icon: const Icon(Icons.close, color: Colors.white),
            style: IconButton.styleFrom(
              backgroundColor: Colors.black54,
              padding: const EdgeInsets.all(8),
            ),
          ),
        ),
      ],
    );
  }
}
