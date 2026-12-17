import 'package:downloadak3alaya/core/theme/app_colors.dart';
import 'package:downloadak3alaya/core/widgets/app_toast.dart';
import 'package:downloadak3alaya/features/admin/domain/image_urls.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

class CollectionImageManager extends StatefulWidget {
  final TextEditingController imagesCtrl;
  final VoidCallback onChanged;
  final ValueChanged<bool> onHover;

  const CollectionImageManager({
    super.key,
    required this.imagesCtrl,
    required this.onChanged,
    required this.onHover,
  });

  @override
  State<CollectionImageManager> createState() => _CollectionImageManagerState();
}

class _CollectionImageManagerState extends State<CollectionImageManager> {
  final ScrollController _scrollController = ScrollController();

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final urls = parseImageUrls(widget.imagesCtrl.text);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'admin.collection_images'.tr(),
          style: const TextStyle(
            fontSize: 10,
            fontWeight: FontWeight.bold,
            color: AppColors.darkTextSecondary,
            letterSpacing: 1,
          ),
        ),
        const SizedBox(height: 8),
        Container(
          height: 160,
          width: double.infinity,
          decoration: BoxDecoration(
            color: AppColors.darkSurface,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: AppColors.darkBorder, width: 1),
          ),
          child: urls.isEmpty
              ? _buildEmpty(context)
              : MouseRegion(
                  onEnter: (_) => widget.onHover(true),
                  onExit: (_) => widget.onHover(false),
                  child: Listener(
                    onPointerSignal: (pointerSignal) {
                      if (pointerSignal is PointerScrollEvent) {
                        final newOffset =
                            _scrollController.offset +
                            pointerSignal.scrollDelta.dy;
                        if (newOffset < 0) {
                          _scrollController.jumpTo(0);
                        } else if (newOffset >
                            _scrollController.position.maxScrollExtent) {
                          _scrollController.jumpTo(
                            _scrollController.position.maxScrollExtent,
                          );
                        } else {
                          _scrollController.jumpTo(newOffset);
                        }
                      }
                    },
                    child: GridView.builder(
                      controller: _scrollController,
                      padding: const EdgeInsets.all(8),
                      scrollDirection: Axis.horizontal,
                      gridDelegate:
                          const SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: 1,
                            mainAxisSpacing: 8,
                            childAspectRatio: 1.4,
                          ),
                      itemCount: urls.length + 1,
                      itemBuilder: (context, index) {
                        if (index == urls.length) {
                          return _AddImageCard(onAdd: _addImage);
                        }
                        return _ImagePreviewCard(
                          url: urls[index],
                          onRemove: () => _removeImage(index),
                        );
                      },
                    ),
                  ),
                ),
        ),
      ],
    );
  }

  Widget _buildEmpty(BuildContext context) {
    return InkWell(
      onTap: () => _addImage(context),
      borderRadius: BorderRadius.circular(12),
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.add_photo_alternate_outlined,
              color: AppColors.darkTextDisabled,
              size: 32,
            ),
            const SizedBox(height: 8),
            Text(
              'admin.add_first_image'.tr(),
              style: const TextStyle(
                color: AppColors.darkTextDisabled,
                fontSize: 12,
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _addImage(BuildContext context) async {
    final ctrl = TextEditingController();
    final url = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppColors.darkSurfaceRaised,
        title: Text(
          'admin.add_image_url'.tr(),
          style: const TextStyle(letterSpacing: 1),
        ),
        content: TextField(
          controller: ctrl,
          autofocus: true,
          style: const TextStyle(
            color: AppColors.darkTextPrimary,
            fontSize: 13,
          ),
          decoration: InputDecoration(
            hintText: 'admin.paste_image_url'.tr(),
            hintStyle: const TextStyle(color: AppColors.darkTextDisabled),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => context.pop(),
            child: Text('admin.cancel'.tr()),
          ),
          ElevatedButton(
            onPressed: () => context.pop(ctrl.text.trim()),
            child: Text('admin.add'.tr()),
          ),
        ],
      ),
    );

    if (url != null && url.isNotEmpty) {
      if (!isImageUrl(url)) {
        AppToast.error('admin.invalid_image_url'.tr());
        return;
      }
      final current = widget.imagesCtrl.text.trim();
      if (current.isEmpty) {
        widget.imagesCtrl.text = url;
      } else {
        widget.imagesCtrl.text = '$current, $url';
      }
      widget.onChanged();
    }
  }

  void _removeImage(int index) {
    final urls = parseImageUrls(widget.imagesCtrl.text);
    urls.removeAt(index);
    widget.imagesCtrl.text = urls.join(', ');
    widget.onChanged();
  }
}

class _ImagePreviewCard extends StatelessWidget {
  final String url;
  final VoidCallback onRemove;

  const _ImagePreviewCard({required this.url, required this.onRemove});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: AppColors.darkBorder),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(8),
        child: Stack(
          children: [
            Positioned.fill(
              child: InkWell(
                onTap: () {
                  Clipboard.setData(ClipboardData(text: url));
                  AppToast.info('admin.image_url_copied'.tr());
                },
                child: Image.network(
                  url,
                  fit: BoxFit.cover,
                  errorBuilder: (_, _, _) => const Icon(Icons.broken_image),
                ),
              ),
            ),
            Positioned(
              top: 4,
              right: 4,
              child: IconButton(
                onPressed: onRemove,
                tooltip: 'admin.remove'.tr(),
                icon: const Icon(Icons.close, size: 14),
                constraints: const BoxConstraints(minWidth: 28, minHeight: 28),
                padding: EdgeInsets.zero,
                style: IconButton.styleFrom(
                  backgroundColor: Colors.black.withValues(alpha: 0.6),
                  foregroundColor: Colors.white,
                  shape: const CircleBorder(),
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _AddImageCard extends StatelessWidget {
  final void Function(BuildContext) onAdd;

  const _AddImageCard({required this.onAdd});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () => onAdd(context),
      borderRadius: BorderRadius.circular(8),
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: AppColors.darkBorder,
            style: BorderStyle.none,
          ),
          color: AppColors.darkSurfaceRaised,
        ),
        child: Center(
          child: Icon(
            Icons.add_rounded,
            color: AppColors.primary,
            size: 28,
            semanticLabel: 'admin.add'.tr(),
          ),
        ),
      ),
    );
  }
}
