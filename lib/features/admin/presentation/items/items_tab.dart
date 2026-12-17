import 'package:downloadak3alaya/core/formatters/formatters.dart';
import 'package:downloadak3alaya/core/theme/app_colors.dart';
import 'package:downloadak3alaya/core/widgets/app_toast.dart';
import 'package:downloadak3alaya/core/widgets/error_icon.dart';
import 'package:downloadak3alaya/core/widgets/loading_icon.dart';
import 'package:downloadak3alaya/core/widgets/run_action.dart';
import 'package:downloadak3alaya/features/admin/presentation/items/item_filter_bar.dart';
import 'package:downloadak3alaya/features/admin/presentation/items/item_form_dialog.dart';
import 'package:downloadak3alaya/features/admin/presentation/items/item_grid_card.dart';
import 'package:downloadak3alaya/features/admin/presentation/providers/catalog_stats_provider.dart';
import 'package:downloadak3alaya/features/catalog/data/items_repository.dart';
import 'package:downloadak3alaya/features/catalog/domain/item_model.dart';
import 'package:downloadak3alaya/features/catalog/presentation/providers/home_items_provider.dart';
import 'package:downloadak3alaya/features/catalog/presentation/providers/search_results_provider.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

/// Adds, edits and deletes the items of the catalog.
class ItemsTab extends ConsumerWidget {
  const ItemsTab({super.key});

  void _refresh(WidgetRef ref) {
    ref.invalidate(searchResultsProvider);
    ref.invalidate(adminSearchResultsProvider);
    ref.invalidate(adminSearchResultsCountProvider);
    ref.invalidate(frequentSearchResultsProvider);
    ref.invalidate(itemDescriptionProvider);
    ref.invalidate(searchResultsCountProvider);
    ref.invalidate(recentItemsProvider);
    ref.invalidate(topRatedItemsProvider);
    ref.invalidate(frequentItemsProvider);
    ref.invalidate(catalogStatsProvider);
  }

  void _showForm(BuildContext context, WidgetRef ref, [ItemModel? existing]) {
    final repository = ref.read(itemsRepositoryProvider);
    showDialog<void>(
      context: context,
      builder: (_) => ItemFormDialog(
        existingItem: existing,
        onSave: (item) async {
          if (existing == null) {
            await repository.add(item);
            AppToast.success('admin.item_added'.tr());
          } else {
            await repository.update(item);
            AppToast.success('admin.item_updated'.tr());
          }
          _refresh(ref);
        },
      ),
    );
  }

  Future<void> _delete(
    BuildContext context,
    WidgetRef ref,
    ItemModel item,
  ) async {
    final repository = ref.read(itemsRepositoryProvider);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (_) => _DeleteItemDialog(item: item),
    );
    if (confirmed != true) return;
    if (await runAction(() => repository.delete(item.id))) {
      AppToast.success('admin.item_deleted'.tr());
      _refresh(ref);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showForm(context, ref),
        child: const Icon(Icons.add),
      ),
      body: Column(
        children: [
          const ItemFilterBar(),
          Expanded(
            child: _ItemsList(
              onEdit: (item) => _showForm(context, ref, item),
              onDelete: (item) => _delete(context, ref, item),
            ),
          ),
        ],
      ),
    );
  }
}

/// Closes with true when the admin confirms.
class _DeleteItemDialog extends StatelessWidget {
  const _DeleteItemDialog({required this.item});

  final ItemModel item;

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      backgroundColor: AppColors.darkSurfaceRaised,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      title: Text(
        'admin.delete_item'.tr(),
        style: const TextStyle(
          color: AppColors.darkTextPrimary,
          fontWeight: FontWeight.w700,
        ),
      ),
      content: Text(
        'admin.confirm_delete_item'.tr(args: [isolateDirection(item.title)]),
        style: const TextStyle(color: AppColors.darkTextSecondary),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(false),
          child: Text(
            'admin.cancel'.tr(),
            style: const TextStyle(color: AppColors.darkTextSecondary),
          ),
        ),
        ElevatedButton(
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.error,
            foregroundColor: Colors.white,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(8),
            ),
          ),
          onPressed: () => Navigator.of(context).pop(true),
          child: Text('admin.delete'.tr()),
        ),
      ],
    );
  }
}

class _ItemsList extends ConsumerWidget {
  final ValueChanged<ItemModel> onEdit;
  final ValueChanged<ItemModel> onDelete;

  const _ItemsList({required this.onEdit, required this.onDelete});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final async = ref.watch(adminSearchResultsProvider);

    return async.when(
      loading: () => const LoadingIcon(),
      error: (_, _) => const ErrorIcon(),
      data: (items) {
        if (items.isEmpty) {
          return Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(
                  Icons.inbox_rounded,
                  color: AppColors.darkTextDisabled,
                  size: 48,
                ),
                const SizedBox(height: 12),
                Text(
                  'admin.no_items'.tr(),
                  style: const TextStyle(
                    fontSize: 15,
                    color: AppColors.darkTextDisabled,
                  ),
                ),
              ],
            ),
          );
        }
        return LayoutBuilder(
          builder: (context, constraints) {
            final isDesktop = constraints.maxWidth >= 900;
            return GridView.builder(
              padding: const EdgeInsets.all(16),
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: isDesktop ? 6 : 2,
                childAspectRatio: 0.7,
                crossAxisSpacing: 16,
                mainAxisSpacing: 16,
              ),
              itemCount: items.length,
              itemBuilder: (_, i) => ItemGridCard(
                item: items[i],
                onEdit: () => onEdit(items[i]),
                onDelete: () => onDelete(items[i]),
              ),
            );
          },
        );
      },
    );
  }
}
