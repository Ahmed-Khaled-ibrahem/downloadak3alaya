import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../app/helpers/app_toast.dart';
import '../../const/items_categories.dart';
import '../../const/items_qualities.dart';
import '../../const/items_subcategories.dart';
import '../../const/sorting_options.dart';
import '../../model/item_model.dart';
import '../../providers/items/filter_provider.dart';
import '../../providers/items/filtered_items_provider.dart';
import '../../repo/items_repo.dart';
import 'colors.dart';

class ItemsTab extends ConsumerStatefulWidget {
  const ItemsTab({super.key, required this.onEdit, required this.onDelete});

  final void Function(ItemModel) onEdit;
  final void Function(ItemModel) onDelete;

  @override
  ItemsTabState createState() => ItemsTabState();
}

class ItemsTabState extends ConsumerState<ItemsTab> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      floatingActionButton: FloatingActionButton(
        onPressed: showAddDialog,
        child: const Icon(Icons.add),
      ),
      body: Column(
        children: [
          _FilterBar(),
          Expanded(
            child: _ItemsList(onEdit: widget.onEdit, onDelete: widget.onDelete),
          ),
        ],
      ),
    );
  }

  void showAddDialog() {
    showDialog(
      context: context,
      builder: (_) => ItemFormDialog(
        onSave: (item) async {
          await ItemsRepository.addItem(item);
          if (mounted) context.pop();
          AppToast.success('admin.item_added'.tr());
        },
      ),
    );
  }
}

class _FilterBar extends ConsumerStatefulWidget {
  @override
  ConsumerState<_FilterBar> createState() => _FilterBarState();
}

class _FilterBarState extends ConsumerState<_FilterBar> {
  final _searchCtrl = TextEditingController();

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final filter = ref.watch(itemFilterProvider);
    final notifier = ref.read(itemFilterProvider.notifier);
    final countAsync = ref.watch(totalItemsCountProvider);
    final isArabic = context.locale.languageCode == 'ar';

    // Sync controller if search cleared elsewhere
    if (_searchCtrl.text != filter.search && filter.search.isEmpty) {
      _searchCtrl.clear();
    }

    return Container(
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 10),
      decoration: BoxDecoration(
        color: AdminColors.surface,
        border: const Border(
          bottom: BorderSide(color: AdminColors.border, width: 0.5),
        ),
      ),
      child: Column(
        children: [
          // Search row
          Row(
            children: [
              Expanded(
                child: Container(
                  height: 40,
                  decoration: BoxDecoration(
                    color: AdminColors.surfaceRaised,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: AdminColors.border),
                  ),
                  child: TextField(
                    controller: _searchCtrl,
                    onSubmitted: (v) {
                      if (v.trim() != filter.search) {
                        notifier.setSearch(v.trim());
                      }
                    },
                    style: const TextStyle(
                      color: Colors.black,
                      fontFamily: 'DM Sans',
                      fontSize: 13,
                    ),
                    decoration: InputDecoration(
                      hintText: 'admin.search_hint'.tr(),
                      hintStyle: const TextStyle(
                        color: Colors.black,
                        fontFamily: 'DM Sans',
                        fontSize: 13,
                      ),
                      prefixIcon: const Icon(
                        Icons.search_rounded,
                        color: Colors.black,
                        size: 18,
                      ),
                      suffixIcon: _searchCtrl.text.isNotEmpty
                          ? IconButton(
                              icon: const Icon(Icons.close_rounded, size: 18),
                              onPressed: () {
                                _searchCtrl.clear();
                                if (filter.search.isNotEmpty) {
                                  notifier.setSearch("");
                                }
                                setState(() {});
                              },
                              color: Colors.black,
                            )
                          : null,
                      border: InputBorder.none,
                      contentPadding: const EdgeInsets.symmetric(vertical: 10),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              _SortButton(
                current: filter.sortBy,
                asc: filter.sortAsc,
                notifier: notifier,
              ),
              const SizedBox(width: 8),
              // Reset filters
              if (filter.category != null ||
                  filter.quality != null ||
                  filter.search.isNotEmpty)
                IconButton(
                  onPressed: () {
                    notifier.reset();
                    _searchCtrl.clear();
                  },
                  icon: const Icon(
                    Icons.filter_alt_off_rounded,
                    color: AdminColors.primary,
                    size: 20,
                  ),
                  tooltip: 'admin.reset_filters'.tr(),
                ),
            ],
          ),
          const SizedBox(height: 8),
          // Chip filters
          SizedBox(
            height: 30,
            child: ListView(
              scrollDirection: Axis.horizontal,
              children: [
                Padding(
                  padding: EdgeInsets.only(right: 6, top: 5),
                  child: Text(
                    'admin.cat_label'.tr(),
                    style: TextStyle(
                      fontFamily: 'DM Sans',
                      fontSize: 10,
                      color: AdminColors.textDisabled,
                      letterSpacing: 0.5,
                    ),
                  ),
                ),

                ...ItemsCategories.values.map(
                  (cat) => Padding(
                    padding: const EdgeInsets.only(right: 6),
                    child: _FilterChip(
                      label: isArabic ? cat.nameAr : cat.nameEn,
                      selected: filter.category == cat.name,
                      onTap: () => notifier.setCategory(
                        filter.category == cat.name ? null : cat.name,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 6),
                Padding(
                  padding: EdgeInsets.only(right: 6, top: 5),
                  child: Text(
                    'admin.quality_label'.tr(),
                    style: TextStyle(
                      fontFamily: 'DM Sans',
                      fontSize: 10,
                      color: AdminColors.textDisabled,
                      letterSpacing: 0.5,
                    ),
                  ),
                ),
                ...ItemQuality.values.map(
                  (q) => Padding(
                    padding: const EdgeInsets.only(right: 6),
                    child: _FilterChip(
                      label: isArabic ? q.nameAr : q.nameEn,
                      selected: filter.quality == q.name,
                      onTap: () => notifier.setQuality(
                        filter.quality == q.name ? null : q.name,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 6),
          Row(
            children: [
              countAsync.when(
                data: (count) => Text(
                  'admin.results_count'.tr(args: [count.toString()]),
                  style: const TextStyle(
                    fontFamily: 'DM Sans',
                    fontSize: 11,
                    color: AdminColors.textDisabled,
                  ),
                ),
                loading: () => const SizedBox(
                  width: 10,
                  height: 10,
                  child: CircularProgressIndicator(strokeWidth: 1),
                ),
                error: (_, __) => const SizedBox(),
              ),
              const Spacer(),
              // Pagination
              IconButton(
                onPressed: filter.page > 1
                    ? () => notifier.setPage(filter.page - 1)
                    : null,
                icon: const Icon(Icons.chevron_left_rounded, size: 20),
                visualDensity: VisualDensity.compact,
              ),
              Text(
                '${filter.page}',
                style: const TextStyle(
                  fontFamily: 'DM Sans',
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                  color: AdminColors.primary,
                ),
              ),
              IconButton(
                onPressed: countAsync.when(
                  data: (count) => filter.page * filter.pageSize < count
                      ? () => notifier.setPage(filter.page + 1)
                      : null,
                  loading: () => null,
                  error: (_, __) => null,
                ),
                icon: const Icon(Icons.chevron_right_rounded, size: 20),
                visualDensity: VisualDensity.compact,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _FilterChip extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _FilterChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
        decoration: BoxDecoration(
          color: selected ? AdminColors.primary : AdminColors.surfaceRaised,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: selected ? AdminColors.primary : AdminColors.border,
            width: 0.8,
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontFamily: 'DM Sans',
            fontSize: 11,
            fontWeight: FontWeight.w600,
            color: selected ? Colors.white : AdminColors.textSecondary,
          ),
        ),
      ),
    );
  }
}

class _SortButton extends StatelessWidget {
  final String current;
  final bool asc;
  final ItemFilterNotifier notifier;

  const _SortButton({
    required this.current,
    required this.asc,
    required this.notifier,
  });

  @override
  Widget build(BuildContext context) {
    return PopupMenuButton<String>(
      color: AdminColors.surfaceRaised,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(10),
        side: const BorderSide(color: AdminColors.border),
      ),
      offset: const Offset(0, 36),
      itemBuilder: (_) => sortOptions
          .map(
            (s) => PopupMenuItem(
              value: s,
              child: Row(
                children: [
                  Icon(
                    current == s
                        ? Icons.check_rounded
                        : Icons.swap_vert_rounded,
                    color: current == s
                        ? AdminColors.primary
                        : AdminColors.textSecondary,
                    size: 16,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    s.toUpperCase(),
                    style: TextStyle(
                      fontFamily: 'DM Sans',
                      fontSize: 12,
                      color: current == s
                          ? AdminColors.primary
                          : AdminColors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
          )
          .toList(),
      onSelected: (v) {
        if (v == current) {
          notifier.toggleSort();
        } else {
          notifier.setSortBy(v);
        }
      },
      child: Container(
        height: 40,
        padding: const EdgeInsets.symmetric(horizontal: 12),
        decoration: BoxDecoration(
          color: AdminColors.surfaceRaised,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: AdminColors.border),
        ),
        child: Row(
          children: [
            const Icon(
              Icons.sort_rounded,
              color: AdminColors.textSecondary,
              size: 16,
            ),
            const SizedBox(width: 4),
            Text(
              current.toUpperCase(),
              style: const TextStyle(
                fontFamily: 'DM Sans',
                fontSize: 11,
                color: AdminColors.textSecondary,
              ),
            ),
            const SizedBox(width: 4),
            Icon(
              asc ? Icons.arrow_upward_rounded : Icons.arrow_downward_rounded,
              color: AdminColors.primary,
              size: 14,
            ),
          ],
        ),
      ),
    );
  }
}

class _ItemsList extends ConsumerWidget {
  final void Function(ItemModel) onEdit;
  final void Function(ItemModel) onDelete;

  const _ItemsList({required this.onEdit, required this.onDelete});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final async = ref.watch(paginatedFindProvider);

    return async.when(
      loading: () => const Center(
        child: CircularProgressIndicator(color: AdminColors.primary),
      ),
      error: (e, _) => Center(
        child: Text(
          'common.error'.tr(args: [e.toString()]),
          style: const TextStyle(color: AdminColors.error),
        ),
      ),
      data: (items) {
        if (items.isEmpty) {
          return Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.inbox_rounded,
                  color: AdminColors.textDisabled,
                  size: 48,
                ),
                SizedBox(height: 12),
                Text(
                  'admin.no_items'.tr(),
                  style: TextStyle(
                    fontFamily: 'DM Sans',
                    fontSize: 15,
                    color: AdminColors.textDisabled,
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
                childAspectRatio: 0.75,
                crossAxisSpacing: 16,
                mainAxisSpacing: 16,
              ),
              itemCount: items.length,
              itemBuilder: (_, i) => _ItemGridCard(
                item: items[i],
                onEdit: onEdit,
                onDelete: onDelete,
              ),
            );
          },
        );
      },
    );
  }
}

// ──────────────────────────────────────────────
//  ITEM GRID CARD
// ──────────────────────────────────────────────
class _ItemGridCard extends StatelessWidget {
  final ItemModel item;
  final void Function(ItemModel) onEdit;
  final void Function(ItemModel) onDelete;

  const _ItemGridCard({
    required this.item,
    required this.onEdit,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final qualityColor = _qualityColor(item.quality);
    return Container(
      decoration: BoxDecoration(
        color: AdminColors.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AdminColors.border, width: 0.5),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Image
          Expanded(
            flex: 3,
            child: Container(
              decoration: BoxDecoration(
                color: AdminColors.surfaceRaised,
                borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(12),
                ),
              ),
              child: ClipRRect(
                borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(12),
                ),
                child: item.images.isNotEmpty
                    ? Image.network(
                        item.image,
                        width: double.infinity,
                        height: double.infinity,
                        fit: BoxFit.cover,
                        loadingBuilder: (context, child, progress) {
                          if (progress == null) return child;
                          return const Center(
                            child: CircularProgressIndicator(),
                          );
                        },
                        errorBuilder: (context, error, stackTrace) {
                          return const Icon(Icons.movie, size: 50);
                        },
                      )
                    : const Center(
                        child: Icon(
                          Icons.movie_creation_outlined,
                          color: AdminColors.textDisabled,
                          size: 32,
                        ),
                      ),
              ),
            ),
          ),
          // Content
          Expanded(
            flex: 2,
            child: Padding(
              padding: const EdgeInsets.all(10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          item.title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontFamily: 'DM Sans',
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color: AdminColors.textPrimary,
                          ),
                        ),
                      ),
                      _StarRating(rate: item.rate),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Expanded(
                    child: Text(
                      item.description,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontFamily: 'DM Sans',
                        fontSize: 10,
                        color: AdminColors.textSecondary,
                        height: 1.3,
                      ),
                    ),
                  ),
                  Wrap(
                    spacing: 4,
                    runSpacing: 4,
                    children: [
                      _Tag(item.category, AdminColors.primary),
                      _Tag(item.quality, qualityColor),
                      _Tag(
                        item.year.isNotEmpty ? item.year : '----',
                        AdminColors.textDisabled,
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          // Actions
          Container(
            decoration: BoxDecoration(
              border: Border(
                top: BorderSide(color: AdminColors.border, width: 0.5),
              ),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                IconButton(
                  onPressed: () => onEdit(item),
                  icon: const Icon(
                    Icons.edit_rounded,
                    color: AdminColors.accent,
                    size: 18,
                  ),
                  tooltip: 'admin.edit'.tr(),
                  constraints: const BoxConstraints(),
                  padding: const EdgeInsets.all(8),
                ),
                Container(width: 1, height: 24, color: AdminColors.border),
                IconButton(
                  onPressed: () => onDelete(item),
                  icon: const Icon(
                    Icons.delete_outline_rounded,
                    color: AdminColors.error,
                    size: 18,
                  ),
                  tooltip: 'admin.delete'.tr(),
                  constraints: const BoxConstraints(),
                  padding: const EdgeInsets.all(8),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Color _qualityColor(String q) {
    switch (q.toUpperCase()) {
      case '4K':
        return AdminColors.success;
      case 'FHD':
        return AdminColors.info;
      case 'HD':
        return AdminColors.accent;
      case 'CAM':
        return AdminColors.error;
      default:
        return AdminColors.textSecondary;
    }
  }
}

class _Tag extends StatelessWidget {
  final String label;
  final Color color;

  const _Tag(this.label, this.color);

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(4),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontFamily: 'DM Sans',
          fontSize: 10,
          fontWeight: FontWeight.w600,
          color: color,
        ),
      ),
    );
  }
}

class _StarRating extends StatelessWidget {
  final double rate;

  const _StarRating({required this.rate});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        const Icon(Icons.star_rounded, color: AdminColors.ratingStar, size: 13),
        const SizedBox(width: 2),
        Text(
          rate.toStringAsFixed(1),
          style: const TextStyle(
            fontFamily: 'DM Sans',
            fontSize: 11,
            fontWeight: FontWeight.w600,
            color: AdminColors.ratingStar,
          ),
        ),
      ],
    );
  }
}

// ──────────────────────────────────────────────
//  ITEM FORM DIALOG  (Add / Edit)
// ──────────────────────────────────────────────
class ItemFormDialog extends StatefulWidget {
  final ItemModel? existingItem;
  final Future<void> Function(ItemModel) onSave;

  const ItemFormDialog({super.key, this.existingItem, required this.onSave});

  @override
  State<ItemFormDialog> createState() => _ItemFormDialogState();
}

class _ItemFormDialogState extends State<ItemFormDialog> {
  final _formKey = GlobalKey<FormState>();

  late final TextEditingController _titleCtrl;
  late final TextEditingController _descCtrl;
  late final TextEditingController _imagesCtrl; // comma-separated URLs
  late final TextEditingController _sizeCtrl;
  late final TextEditingController _rateCtrl;
  late final TextEditingController _yearCtrl;
  late final TextEditingController _sessionsCtrl;
  late final TextEditingController _episodesCtrl;

  String _category = ItemsCategories.values.first.name;
  List<String> _subCategories = [];
  String _quality = ItemQuality.values.first.name;
  bool _loading = false;
  bool _isHoveringCollection = false;

  @override
  void initState() {
    super.initState();
    final e = widget.existingItem;
    _titleCtrl = TextEditingController(text: e?.title ?? '');
    _descCtrl = TextEditingController(text: e?.description ?? '');
    _imagesCtrl = TextEditingController(text: e?.images.join(',') ?? '');
    _sizeCtrl = TextEditingController(text: e?.size.toString() ?? '');
    _rateCtrl = TextEditingController(
      text: e?.rate.toStringAsFixed(1) ?? '0.0',
    );
    _yearCtrl = TextEditingController(text: e?.year ?? '');
    _sessionsCtrl = TextEditingController(
      text: e?.numberOfSessions?.toString() ?? '',
    );
    _episodesCtrl = TextEditingController(
      text: e?.numberOfEpisodes?.toString() ?? '',
    );
    if (e != null) {
      _category = e.category.isNotEmpty
          ? e.category
          : ItemsCategories.values.first.name;
      _subCategories = e.subCategory.isNotEmpty
          ? e.subCategory
                .split(',')
                .map((s) => s.trim())
                .where((s) => s.isNotEmpty)
                .toList()
          : [ItemsSubCategories.values.first.name];
      _quality = e.quality.isNotEmpty
          ? e.quality
          : ItemQuality.values.first.name;
    }
  }

  @override
  void dispose() {
    _titleCtrl.dispose();
    _descCtrl.dispose();
    _imagesCtrl.dispose();
    _sizeCtrl.dispose();
    _rateCtrl.dispose();
    _yearCtrl.dispose();
    _sessionsCtrl.dispose();
    _episodesCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _loading = true);
    try {
      final images = _imagesCtrl.text
          .split(',')
          .map((s) => s.trim())
          .where((s) => s.isNotEmpty)
          .toList();

      final item = ItemModel(
        id: widget.existingItem?.id ?? '',
        title: _titleCtrl.text.trim(),
        description: _descCtrl.text.trim(),
        images: images,
        category: _category,
        subCategory: _subCategories.join(','),
        size: double.tryParse(_sizeCtrl.text) ?? 0.0,
        quality: _quality,
        rate: double.tryParse(_rateCtrl.text) ?? 0.0,
        addedAt: widget.existingItem?.addedAt ?? DateTime.now(),
        year: _yearCtrl.text.trim(),
        numberOfSessions: int.tryParse(_sessionsCtrl.text),
        numberOfEpisodes: int.tryParse(_episodesCtrl.text),
      );

      await widget.onSave(item);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'common.error'.tr(args: [e.toString()]),
              style: const TextStyle(
                color: AdminColors.textPrimary,
                fontFamily: 'DM Sans',
              ),
            ),
            backgroundColor: AdminColors.error,
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isEdit = widget.existingItem != null;
    return Dialog(
      backgroundColor: AdminColors.surfaceRaised,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      insetPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 520, maxHeight: 680),
        child: Column(
          children: [
            // Dialog header
            Container(
              padding: const EdgeInsets.fromLTRB(20, 16, 8, 16),
              decoration: const BoxDecoration(
                border: Border(
                  bottom: BorderSide(color: AdminColors.border, width: 0.5),
                ),
              ),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(6),
                    decoration: BoxDecoration(
                      gradient: AdminColors.primaryGrad,
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Icon(
                      isEdit ? Icons.edit_rounded : Icons.add_rounded,
                      color: Colors.white,
                      size: 16,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Text(
                    isEdit ? 'admin.edit_item'.tr() : 'admin.add_item'.tr(),
                    style: const TextStyle(
                      fontFamily: 'Bebas Neue',
                      fontSize: 18,
                      color: AdminColors.textPrimary,
                      letterSpacing: 1.5,
                    ),
                  ),
                  const Spacer(),
                  IconButton(
                    onPressed: () => Navigator.pop(context),
                    icon: const Icon(
                      Icons.close_rounded,
                      color: AdminColors.textSecondary,
                      size: 20,
                    ),
                  ),
                ],
              ),
            ),

            // Form body
            Expanded(
              child: Form(
                key: _formKey,
                child: ListView(
                  physics: _isHoveringCollection
                      ? const NeverScrollableScrollPhysics()
                      : const BouncingScrollPhysics(),
                  padding: const EdgeInsets.all(20),
                  children: [
                    _DField(
                      ctrl: _titleCtrl,
                      label: 'admin.title'.tr(),
                      required: true,
                    ),
                    const SizedBox(height: 12),
                    _DField(
                      ctrl: _descCtrl,
                      label: 'admin.description'.tr(),
                      maxLines: 3,
                    ),
                    const SizedBox(height: 12),
                    if (_category == ItemsCategories.collections.name) ...[
                      const SizedBox(height: 12),
                      _CollectionImageManager(
                        imagesCtrl: _imagesCtrl,
                        onChanged: () => setState(() {}),
                        onHover: (hovering) {
                          setState(() => _isHoveringCollection = hovering);
                        },
                      ),
                    ] else ...[
                      _DField(
                        ctrl: _imagesCtrl,
                        label: 'admin.image_urls'.tr(),
                        onChanged: (v) => setState(() {}),
                      ),
                      if (_imagesCtrl.text.trim().isNotEmpty) ...[
                        const SizedBox(height: 12),
                        _ImageLinkPreview(
                          url: _imagesCtrl.text.split(',').first.trim(),
                        ),
                      ],
                    ],
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: _CatDropdown(
                            label: 'admin.category'.tr(),
                            value: _category,
                            onChanged: (v) => setState(() => _category = v!),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    _MultiSubCatSelector(
                      selected: _subCategories,
                      onChanged: (v) => setState(() => _subCategories = v),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: _QualityDropdown(
                            label: 'admin.quality'.tr(),
                            value: _quality,
                            onChanged: (v) => setState(() => _quality = v!),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: _DField(
                            ctrl: _sizeCtrl,
                            label: 'admin.size_gb'.tr(),
                            keyboardType: const TextInputType.numberWithOptions(
                              decimal: true,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: _DField(
                            ctrl: _rateCtrl,
                            label: 'admin.rate'.tr(),
                            keyboardType: const TextInputType.numberWithOptions(
                              decimal: true,
                            ),
                            validator: (v) {
                              final d = double.tryParse(v ?? '');
                              if (d == null) return 'admin.invalid'.tr();
                              if (d < 0 || d > 5)
                                return 'admin.rate_range'.tr();
                              return null;
                            },
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: _DField(
                            ctrl: _yearCtrl,
                            label: 'admin.year'.tr(),
                            keyboardType: TextInputType.number,
                            validator: (v) {
                              if (v == null || v.trim().isEmpty) {
                                return 'admin.year_required'.tr();
                              }
                              final year = int.tryParse(v);
                              if (year == null)
                                return 'admin.invalid_year'.tr();
                              if (year < 1900 || year > 2100) {
                                return 'admin.year_range'.tr();
                              }
                              return null;
                            },
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: _DField(
                            ctrl: _sessionsCtrl,
                            label: 'admin.sessions'.tr(),
                            keyboardType: TextInputType.number,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: _DField(
                            ctrl: _episodesCtrl,
                            label: 'admin.episodes'.tr(),
                            keyboardType: TextInputType.number,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            // Save button
            Padding(
              padding: const EdgeInsets.all(16),
              child: SizedBox(
                width: double.infinity,
                height: 46,
                child: _loading
                    ? const Center(
                        child: CircularProgressIndicator(
                          color: AdminColors.primary,
                        ),
                      )
                    : DecoratedBox(
                        decoration: BoxDecoration(
                          gradient: AdminColors.primaryGrad,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.transparent,
                            shadowColor: Colors.transparent,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(8),
                            ),
                          ),
                          onPressed: _submit,
                          child: Text(
                            isEdit
                                ? 'admin.save_changes'.tr()
                                : 'admin.add_item'.tr(),
                            style: const TextStyle(
                              fontFamily: 'Bebas Neue',
                              fontSize: 16,
                              letterSpacing: 1.5,
                              color: Colors.white,
                            ),
                          ),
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

// ──────────────────────────────────────────────
//  FORM HELPERS
// ──────────────────────────────────────────────
class _DField extends StatelessWidget {
  final TextEditingController ctrl;
  final String label;
  final int maxLines;
  final TextInputType? keyboardType;
  final String? Function(String?)? validator;
  final bool required;
  final void Function(String)? onChanged;

  const _DField({
    required this.ctrl,
    required this.label,
    this.maxLines = 1,
    this.keyboardType,
    this.validator,
    this.required = false,
    this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: ctrl,
      maxLines: maxLines,
      keyboardType: keyboardType,
      onChanged: onChanged,
      style: const TextStyle(
        color: AdminColors.textPrimary,
        fontFamily: 'DM Sans',
        fontSize: 13,
      ),
      decoration: InputDecoration(
        labelText: label,
        labelStyle: const TextStyle(
          color: AdminColors.textSecondary,
          fontFamily: 'DM Sans',
          fontSize: 12,
        ),
        filled: true,
        fillColor: AdminColors.surface,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 12,
          vertical: 12,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: const BorderSide(color: AdminColors.border),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: const BorderSide(color: AdminColors.border),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: const BorderSide(color: AdminColors.primary, width: 1.5),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: const BorderSide(color: AdminColors.error),
        ),
      ),
      validator:
          validator ??
          (required
              ? (v) => (v == null || v.trim().isEmpty)
                    ? '$label is required'
                    : null
              : null),
    );
  }
}

class _CatDropdown extends StatelessWidget {
  final String label, value;
  final void Function(String?) onChanged;

  const _CatDropdown({
    required this.label,
    required this.value,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return DropdownButtonFormField<String>(
      initialValue: value,
      onChanged: onChanged,
      dropdownColor: AdminColors.surfaceRaised,
      style: const TextStyle(
        color: AdminColors.textPrimary,
        fontFamily: 'DM Sans',
        fontSize: 13,
      ),
      decoration: InputDecoration(
        labelText: label.toString(),
        labelStyle: const TextStyle(
          color: AdminColors.textSecondary,
          fontFamily: 'DM Sans',
          fontSize: 12,
        ),
        filled: true,
        fillColor: AdminColors.surface,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 12,
          vertical: 12,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: const BorderSide(color: AdminColors.border),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: const BorderSide(color: AdminColors.border),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: const BorderSide(color: AdminColors.primary, width: 1.5),
        ),
      ),
      items: ItemsCategories.values
          .map(
            (i) => DropdownMenuItem(
              value: i.name,
              child: Text(
                context.locale.languageCode == 'ar' ? i.nameAr : i.nameEn,
              ),
            ),
          )
          .toList(),
    );
  }
}

class _QualityDropdown extends StatelessWidget {
  final String label, value;
  final void Function(String?) onChanged;

  const _QualityDropdown({
    required this.label,
    required this.value,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return DropdownButtonFormField<String>(
      initialValue: value,
      onChanged: onChanged,
      dropdownColor: AdminColors.surfaceRaised,
      style: const TextStyle(
        color: AdminColors.textPrimary,
        fontFamily: 'DM Sans',
        fontSize: 13,
      ),
      decoration: InputDecoration(
        labelText: label.toString(),
        labelStyle: const TextStyle(
          color: AdminColors.textSecondary,
          fontFamily: 'DM Sans',
          fontSize: 12,
        ),
        filled: true,
        fillColor: AdminColors.surface,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 12,
          vertical: 12,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: const BorderSide(color: AdminColors.border),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: const BorderSide(color: AdminColors.border),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: const BorderSide(color: AdminColors.primary, width: 1.5),
        ),
      ),
      items: ItemQuality.values
          .map(
            (i) => DropdownMenuItem(
              value: i.name,
              child: Text(
                context.locale.languageCode == 'ar' ? i.nameAr : i.nameEn,
              ),
            ),
          )
          .toList(),
    );
  }
}

class _MultiSubCatSelector extends StatelessWidget {
  final List<String> selected;
  final void Function(List<String>) onChanged;

  const _MultiSubCatSelector({required this.selected, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Sub-categories',
          style: TextStyle(
            color: AdminColors.textSecondary,
            fontFamily: 'DM Sans',
            fontSize: 12,
          ),
        ),
        const SizedBox(height: 8),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: AdminColors.surface,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: AdminColors.border),
          ),
          child: Wrap(
            spacing: 8,
            runSpacing: 8,
            children: ItemsSubCategories.values.map((cat) {
              final isSelected = selected.contains(cat.name);
              return FilterChip(
                label: Text(
                  cat.nameEn,
                  style: TextStyle(
                    fontSize: 11,
                    color: isSelected
                        ? Colors.white
                        : AdminColors.textSecondary,
                  ),
                ),
                selected: isSelected,
                onSelected: (val) {
                  final newList = List<String>.from(selected);
                  if (val) {
                    newList.add(cat.name);
                  } else {
                    newList.remove(cat.name);
                  }
                  onChanged(newList);
                },
                selectedColor: AdminColors.primary,
                backgroundColor: AdminColors.surfaceRaised,
                checkmarkColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
              );
            }).toList(),
          ),
        ),
      ],
    );
  }
}

class _ImageLinkPreview extends StatelessWidget {
  final String url;

  const _ImageLinkPreview({required this.url});

  @override
  Widget build(BuildContext context) {
    if (url.isEmpty) return const SizedBox();

    return Container(
      height: 120,
      width: double.infinity,
      decoration: BoxDecoration(
        color: AdminColors.surface,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: AdminColors.border),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(8),
        child: Stack(
          children: [
            Positioned.fill(
              child: Image.network(
                url,
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) {
                  return const Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.broken_image_rounded,
                          color: AdminColors.error,
                          size: 32,
                        ),
                        SizedBox(height: 4),
                        Text(
                          'Invalid or broken link',
                          style: TextStyle(
                            color: AdminColors.error,
                            fontSize: 10,
                            fontFamily: 'DM Sans',
                          ),
                        ),
                      ],
                    ),
                  );
                },
                loadingBuilder: (context, child, progress) {
                  if (progress == null) return child;
                  return const Center(
                    child: CircularProgressIndicator(strokeWidth: 2),
                  );
                },
              ),
            ),
            Positioned(
              top: 8,
              left: 8,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                decoration: BoxDecoration(
                  color: Colors.black.withOpacity(0.5),
                  borderRadius: BorderRadius.circular(4),
                ),
                child: const Text(
                  'PREVIEW',
                  style: TextStyle(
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

class _CollectionImageManager extends StatefulWidget {
  final TextEditingController imagesCtrl;
  final VoidCallback onChanged;
  final ValueChanged<bool> onHover;

  const _CollectionImageManager({
    required this.imagesCtrl,
    required this.onChanged,
    required this.onHover,
  });

  @override
  State<_CollectionImageManager> createState() =>
      _CollectionImageManagerState();
}

class _CollectionImageManagerState extends State<_CollectionImageManager> {
  final ScrollController _scrollController = ScrollController();

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final urls = widget.imagesCtrl.text
        .split(',')
        .map((s) => s.trim())
        .where((s) => s.isNotEmpty)
        .toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'COLLECTION IMAGES',
          style: TextStyle(
            fontFamily: 'DM Sans',
            fontSize: 10,
            fontWeight: FontWeight.bold,
            color: AdminColors.textSecondary,
            letterSpacing: 1,
          ),
        ),
        const SizedBox(height: 8),
        Container(
          height: 160,
          width: double.infinity,
          decoration: BoxDecoration(
            color: AdminColors.surface,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: AdminColors.border, width: 1),
          ),
          child: urls.isEmpty
              ? _buildEmpty(context)
              : MouseRegion(
                  onEnter: (_) => widget.onHover(true),
                  onExit: (_) => widget.onHover(false),
                  child: Listener(
                    onPointerSignal: (pointerSignal) {
                      if (pointerSignal is PointerScrollEvent) {
                        final newOffset =
                            _scrollController.offset +
                            pointerSignal.scrollDelta.dy;
                        if (newOffset < 0) {
                          _scrollController.jumpTo(0);
                        } else if (newOffset >
                            _scrollController.position.maxScrollExtent) {
                          _scrollController.jumpTo(
                            _scrollController.position.maxScrollExtent,
                          );
                        } else {
                          _scrollController.jumpTo(newOffset);
                        }
                      }
                    },
                    child: GridView.builder(
                      controller: _scrollController,
                      padding: const EdgeInsets.all(8),
                      scrollDirection: Axis.horizontal,
                      gridDelegate:
                          const SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: 1,
                            mainAxisSpacing: 8,
                            childAspectRatio: 1.4,
                          ),
                      itemCount: urls.length + 1,
                      itemBuilder: (context, index) {
                        if (index == urls.length) {
                          return _AddImageCard(onAdd: _addImage);
                        }
                        return _ImagePreviewCard(
                          url: urls[index],
                          onRemove: () => _removeImage(index),
                        );
                      },
                    ),
                  ),
                ),
        ),
      ],
    );
  }

  Widget _buildEmpty(BuildContext context) {
    return InkWell(
      onTap: () => _addImage(context),
      borderRadius: BorderRadius.circular(12),
      child: const Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.add_photo_alternate_outlined,
              color: AdminColors.textDisabled,
              size: 32,
            ),
            SizedBox(height: 8),
            Text(
              'Add first image',
              style: TextStyle(
                color: AdminColors.textDisabled,
                fontSize: 12,
                fontFamily: 'DM Sans',
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _addImage(BuildContext context) async {
    final ctrl = TextEditingController();
    final url = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AdminColors.surfaceRaised,
        title: const Text(
          'Add Image URL',
          style: TextStyle(fontFamily: 'Bebas Neue', letterSpacing: 1),
        ),
        content: TextField(
          controller: ctrl,
          autofocus: true,
          style: const TextStyle(color: AdminColors.textPrimary, fontSize: 13),
          decoration: const InputDecoration(
            hintText: 'Paste image URL here...',
            hintStyle: TextStyle(color: AdminColors.textDisabled),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('CANCEL'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, ctrl.text.trim()),
            child: const Text('ADD'),
          ),
        ],
      ),
    );

    if (url != null && url.isNotEmpty) {
      final current = widget.imagesCtrl.text.trim();
      if (current.isEmpty) {
        widget.imagesCtrl.text = url;
      } else {
        widget.imagesCtrl.text = '$current, $url';
      }
      widget.onChanged();
    }
  }

  void _removeImage(int index) {
    final urls = widget.imagesCtrl.text
        .split(',')
        .map((s) => s.trim())
        .where((s) => s.isNotEmpty)
        .toList();
    urls.removeAt(index);
    widget.imagesCtrl.text = urls.join(', ');
    widget.onChanged();
  }
}

class _ImagePreviewCard extends StatelessWidget {
  final String url;
  final VoidCallback onRemove;

  const _ImagePreviewCard({required this.url, required this.onRemove});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: AdminColors.border),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(8),
        child: Stack(
          children: [
            Positioned.fill(
              child: Image.network(
                url,
                fit: BoxFit.cover,
                errorBuilder: (_, __, ___) => const Icon(Icons.broken_image),
              ),
            ),
            Positioned(
              top: 4,
              right: 4,
              child: GestureDetector(
                onTap: onRemove,
                child: Container(
                  padding: const EdgeInsets.all(4),
                  decoration: BoxDecoration(
                    color: Colors.black.withOpacity(0.6),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.close, color: Colors.white, size: 14),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _AddImageCard extends StatelessWidget {
  final void Function(BuildContext) onAdd;

  const _AddImageCard({required this.onAdd});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () => onAdd(context),
      borderRadius: BorderRadius.circular(8),
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: AdminColors.border,
            style: BorderStyle.none,
          ),
          color: AdminColors.surfaceRaised,
        ),
        child: const Center(
          child: Icon(Icons.add_rounded, color: AdminColors.primary, size: 28),
        ),
      ),
    );
  }
}
