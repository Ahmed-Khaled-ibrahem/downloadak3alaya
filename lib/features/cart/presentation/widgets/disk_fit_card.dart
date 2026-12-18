import 'package:downloadak3alaya/core/formatters/formatters.dart';
import 'package:downloadak3alaya/core/theme/app_colors.dart';
import 'package:downloadak3alaya/core/theme/app_palette.dart';
import 'package:downloadak3alaya/core/theme/app_text_styles.dart';
import 'package:downloadak3alaya/features/cart/domain/disk_size.dart';
import 'package:downloadak3alaya/features/cart/presentation/providers/cart_provider.dart';
import 'package:downloadak3alaya/features/cart/presentation/providers/disk_size_provider.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

/// Shows whether the cart fits on the disk of the customer. Only advice: the
/// order can be placed either way.
class DiskFitCard extends ConsumerWidget {
  const DiskFitCard({super.key, required this.sizeGb});

  /// The size of the whole cart.
  final double sizeGb;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final palette = context.palette;
    final chosen = ref.watch(diskSizeProvider);
    final unsizedCount = ref.watch(cartUnsizedCountProvider).value ?? 0;
    final secondary = AppTextStyles.bodySmall.copyWith(
      color: palette.textSecondary,
      height: 1.5,
    );

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: palette.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: palette.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'disk.title'.tr(),
            style: AppTextStyles.labelLarge.copyWith(
              color: palette.textPrimary,
            ),
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final disk in DiskSize.values)
                _DiskChip(
                  disk: disk,
                  isChosen: disk == chosen,
                  onChosen: () =>
                      ref.read(diskSizeProvider.notifier).choose(disk),
                ),
            ],
          ),
          const SizedBox(height: 12),
          if (chosen == null)
            Text('disk.choose'.tr(), style: secondary)
          else
            _Usage(sizeGb: sizeGb, disk: chosen),
          if (unsizedCount > 0) ...[
            const SizedBox(height: 8),
            Text('disk.unsized'.tr(args: ['$unsizedCount']), style: secondary),
          ],
        ],
      ),
    );
  }
}

class _DiskChip extends StatelessWidget {
  const _DiskChip({
    required this.disk,
    required this.isChosen,
    required this.onChosen,
  });

  final DiskSize disk;
  final bool isChosen;
  final VoidCallback onChosen;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return ChoiceChip(
      label: Text(isolateDirection(disk.label)),
      selected: isChosen,
      onSelected: (_) => onChosen(),
      showCheckmark: false,
      labelStyle: AppTextStyles.labelMedium.copyWith(
        color: isChosen ? Colors.white : palette.textPrimary,
      ),
      selectedColor: AppColors.primary,
      backgroundColor: palette.background,
      side: BorderSide(color: isChosen ? AppColors.primary : palette.border),
    );
  }
}

class _Usage extends StatelessWidget {
  const _Usage({required this.sizeGb, required this.disk});

  final double sizeGb;
  final DiskSize disk;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final left = disk.usableGb - sizeGb;
    final fits = left >= 0;
    final share = sizeGb / disk.usableGb;
    final color = !fits
        ? AppColors.error
        : share > 0.9
        ? AppColors.warning
        : AppColors.success;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // The text below says the same.
        ExcludeSemantics(
          child: LinearProgressIndicator(
            value: share.clamp(0, 1),
            minHeight: 10,
            borderRadius: BorderRadius.circular(5),
            color: color,
            backgroundColor: palette.border,
          ),
        ),
        const SizedBox(height: 10),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(
              fits ? Icons.check_circle_rounded : Icons.error_rounded,
              color: color,
              size: 20,
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                fits ? 'disk.fits'.tr(args: [_size(left)]) : _tooBig(-left),
                style: AppTextStyles.labelMedium.copyWith(
                  color: palette.textPrimary,
                  height: 1.5,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 4),
        Text(
          'disk.used'.tr(args: [_size(sizeGb), _size(disk.usableGb)]),
          style: AppTextStyles.bodySmall.copyWith(
            color: palette.textSecondary,
            height: 1.5,
          ),
        ),
      ],
    );
  }

  String _tooBig(double over) {
    final better = DiskSize.smallestFor(sizeGb);
    return better == null
        ? 'disk.too_big'.tr(args: [_size(over)])
        : 'disk.too_big_choose'.tr(
            args: [_size(over), isolateDirection(better.label)],
          );
  }

  String _size(double gigabytes) => isolateDirection(formatSize(gigabytes));
}
