
import 'package:downloadak3alaya/providers/items/stream_items_provider.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../model/items_status.dart';

final statsProvider = Provider<AsyncValue<Stats>>((ref) {
  final raw = ref.watch(itemsStreamProvider);
  return raw.whenData((items) => Stats.from(items));
});