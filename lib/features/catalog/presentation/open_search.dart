import 'package:downloadak3alaya/features/catalog/domain/item_filter.dart';
import 'package:downloadak3alaya/features/catalog/presentation/providers/item_filter_provider.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

/// Opens the search page with only the given filters set.
void openSearch(
  BuildContext context,
  WidgetRef ref, {
  String? category,
  String? subCategory,
  String? sortBy,
}) {
  final notifier = ref.read(itemFilterProvider.notifier)
    ..reset()
    ..setCategory(category)
    ..setSubCategory(subCategory);
  if (sortBy != null) notifier.setSortBy(sortBy);

  final ItemFilter filter = ref.read(itemFilterProvider);
  context.goNamed('find', queryParameters: filter.toQueryParams());
}
