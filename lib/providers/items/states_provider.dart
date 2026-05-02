import 'package:downloadak3alaya/repo/items_repo.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../model/items_status.dart';

final statsProvider = FutureProvider<Stats>((ref) async {
  final json = await ItemsRepository.getStats();
  return Stats.fromJson(json);
});