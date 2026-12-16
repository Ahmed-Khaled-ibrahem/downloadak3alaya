import 'package:downloadak3alaya/features/cart/domain/hard_disk_tier.dart';
import 'package:downloadak3alaya/features/cart/presentation/widgets/storage_info_dialog.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:material_ui/material_ui.dart';

class StorageWarningCard extends StatelessWidget {
  final double totalSizeGb;
  final List<HardDiskTier> tiers;

  const StorageWarningCard({
    super.key,
    required this.totalSizeGb,
    this.tiers = kHardDiskTiers,
  });

  @override
  Widget build(BuildContext context) {
    final matchIndex = tiers.indexWhere((t) => t.isInWarningRange(totalSizeGb));

    if (matchIndex == -1) {
      return const SizedBox.shrink();
    }

    final tier = tiers[matchIndex];
    final nextTier = matchIndex + 1 < tiers.length
        ? tiers[matchIndex + 1]
        : null;
    final theme = Theme.of(context);
    final sizeText = totalSizeGb.toStringAsFixed(1);

    final message = nextTier != null
        ? 'storageWarning.message'.tr(
            namedArgs: {
              'size': sizeText,
              'tier': tier.labelTrKey.tr(),
              'nextTier': nextTier.labelTrKey.tr(),
            },
          )
        : 'storageWarning.messageNoNextTier'.tr(
            namedArgs: {'size': sizeText, 'tier': tier.labelTrKey.tr()},
          );

    return Card(
      margin: EdgeInsets.zero,
      color: theme.colorScheme.errorContainer.withValues(alpha: 0.15),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: theme.colorScheme.error.withValues(alpha: 0.4)),
      ),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(Icons.warning_amber_rounded, color: theme.colorScheme.error),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'storageWarning.title'.tr(),
                    style: theme.textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: theme.colorScheme.error,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(message, style: theme.textTheme.bodyMedium),
                ],
              ),
            ),
            IconButton(
              tooltip: 'storageWarning.infoTooltip'.tr(),
              icon: const Icon(Icons.info_outline),
              onPressed: () => showDialog(
                context: context,
                builder: (_) => StorageInfoDialog(tiers: tiers),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
