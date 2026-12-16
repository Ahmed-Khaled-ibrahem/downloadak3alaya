import 'package:downloadak3alaya/core/theme/app_colors.dart';
import 'package:downloadak3alaya/core/widgets/app_toast.dart';
import 'package:downloadak3alaya/core/widgets/loading_icon.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

class ImageLinkPreview extends StatelessWidget {
  final String url;

  const ImageLinkPreview({super.key, required this.url});

  @override
  Widget build(BuildContext context) {
    if (url.isEmpty) return const SizedBox();

    return Container(
      height: 120,
      width: double.infinity,
      decoration: BoxDecoration(
        color: AppColors.darkSurface,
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
                  errorBuilder: (context, error, stackTrace) {
                    return Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(
                            Icons.broken_image_rounded,
                            color: AppColors.error,
                            size: 32,
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'admin.broken_link'.tr(),
                            style: const TextStyle(
                              color: AppColors.error,
                              fontSize: 10,
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                  loadingBuilder: (context, child, progress) {
                    if (progress == null) return child;
                    return const LoadingIcon();
                  },
                ),
              ),
            ),
            Positioned(
              top: 8,
              left: 8,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                decoration: BoxDecoration(
                  color: Colors.black.withValues(alpha: 0.5),
                  borderRadius: BorderRadius.circular(4),
                ),
                child: Text(
                  'admin.preview'.tr(),
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 8,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 1,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
