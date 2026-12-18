import 'package:downloadak3alaya/features/cart/domain/disk_size.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// The disk of the customer, remembered on this device. Null until they choose
/// one.
final diskSizeProvider = NotifierProvider<DiskSizeNotifier, DiskSize?>(
  DiskSizeNotifier.new,
);

class DiskSizeNotifier extends Notifier<DiskSize?> {
  static const _key = 'disk_size';

  @override
  DiskSize? build() {
    _load();
    return null;
  }

  Future<void> _load() async {
    final preferences = await SharedPreferences.getInstance();
    final saved = DiskSize.values.asNameMap()[preferences.getString(_key)];
    // Not if the customer was faster.
    if (saved != null && ref.mounted && state == null) state = saved;
  }

  Future<void> choose(DiskSize disk) async {
    state = disk;
    final preferences = await SharedPreferences.getInstance();
    await preferences.setString(_key, disk.name);
  }
}
