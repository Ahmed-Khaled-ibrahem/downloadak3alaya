import 'package:downloadak3alaya/features/cart/domain/hard_disk_tier.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:material_ui/material_ui.dart';

/// Reference table listing every configured hard disk tier, its labeled
/// capacity, and its realistic usable space. Reads straight from the same
/// tier list StorageWarningCard uses, so it can never fall out of sync.
class StorageInfoDialog extends StatelessWidget {
  final List<HardDiskTier> tiers;

  const StorageInfoDialog({super.key, required this.tiers});

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text('storageWarning.dialogTitle'.tr()),
      content: SizedBox(
        width: double.maxFinite,
        child: SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: DataTable(
            columns: [
              DataColumn(label: Text('storageWarning.tableType'.tr())),
              DataColumn(label: Text('storageWarning.tableCapacity'.tr())),
              DataColumn(label: Text('storageWarning.tableUsable'.tr())),
            ],
            rows: tiers
                .map(
                  (t) => DataRow(
                    cells: [
                      DataCell(Text(t.labelTrKey.tr())),
                      DataCell(Text('${t.capacityGb.toStringAsFixed(0)} GB')),
                      DataCell(Text('${t.usableGb.toStringAsFixed(0)} GB')),
                    ],
                  ),
                )
                .toList(),
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text('storageWarning.close'.tr()),
        ),
      ],
    );
  }
}
