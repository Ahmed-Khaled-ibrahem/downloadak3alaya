import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../model/disk_model.dart';
import '../../repo/disks_repo.dart';

final disksAdminProvider = FutureProvider<List<DiskModel>>((ref) async {
  return await DisksRepository.fetchAll();
});

final availableDisksProvider = FutureProvider<List<DiskModel>>((ref) async {
  return await DisksRepository.fetchAll();
});
