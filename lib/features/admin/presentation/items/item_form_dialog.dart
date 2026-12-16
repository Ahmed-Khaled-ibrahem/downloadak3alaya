import 'package:downloadak3alaya/core/formatters/locale_extension.dart';
import 'package:downloadak3alaya/core/theme/app_colors.dart';
import 'package:downloadak3alaya/core/widgets/loading_icon.dart';
import 'package:downloadak3alaya/core/widgets/run_action.dart';
import 'package:downloadak3alaya/features/admin/domain/image_urls.dart';
import 'package:downloadak3alaya/features/admin/presentation/items/collection_image_manager.dart';
import 'package:downloadak3alaya/features/admin/presentation/items/image_link_preview.dart';
import 'package:downloadak3alaya/features/admin/presentation/items/item_form_fields.dart';
import 'package:downloadak3alaya/features/catalog/domain/item_category.dart';
import 'package:downloadak3alaya/features/catalog/domain/item_model.dart';
import 'package:downloadak3alaya/features/catalog/domain/item_quality.dart';
import 'package:downloadak3alaya/features/catalog/domain/item_sub_category.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

class ItemFormDialog extends StatefulWidget {
  final ItemModel? existingItem;

  /// Throws when the item was not saved, which keeps the dialog open.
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
  late final TextEditingController _seasonsCtrl;
  late final TextEditingController _episodesCtrl;

  String _category = ItemCategory.values.first.name;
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
    _seasonsCtrl = TextEditingController(
      text: e?.numberOfSeasons?.toString() ?? '',
    );
    _episodesCtrl = TextEditingController(
      text: e?.numberOfEpisodes?.toString() ?? '',
    );
    if (e != null) {
      _category = e.category.isNotEmpty
          ? e.category
          : ItemCategory.values.first.name;
      _subCategories = e.subCategory.isNotEmpty
          ? e.subCategory
                .split(',')
                .map((s) => s.trim())
                .where((s) => s.isNotEmpty)
                .toList()
          : [ItemSubCategory.values.first.name];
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
    _seasonsCtrl.dispose();
    _episodesCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    final item = ItemModel(
      id: widget.existingItem?.id ?? '',
      title: _titleCtrl.text.trim(),
      description: _descCtrl.text.trim(),
      images: parseImageUrls(_imagesCtrl.text),
      category: _category,
      subCategory: _subCategories.join(','),
      size: double.tryParse(_sizeCtrl.text) ?? 0.0,
      quality: _quality,
      rate: double.tryParse(_rateCtrl.text) ?? 0.0,
      addedAt: widget.existingItem?.addedAt ?? DateTime.now(),
      year: _yearCtrl.text.trim(),
      numberOfSeasons: int.tryParse(_seasonsCtrl.text),
      numberOfEpisodes: int.tryParse(_episodesCtrl.text),
    );

    setState(() => _loading = true);
    final saved = await runAction(() => widget.onSave(item));
    if (!mounted) return;
    setState(() => _loading = false);
    if (saved) context.pop();
  }

  @override
  Widget build(BuildContext context) {
    final isEdit = widget.existingItem != null;
    return Dialog(
      backgroundColor: AppColors.darkSurfaceRaised,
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
                  bottom: BorderSide(color: AppColors.darkBorder, width: 0.5),
                ),
              ),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(6),
                    decoration: BoxDecoration(
                      gradient: AppColors.primaryGradient,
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
                      fontSize: 18,
                      color: AppColors.darkTextPrimary,
                      letterSpacing: 1.5,
                    ),
                  ),
                  const Spacer(),
                  IconButton(
                    onPressed: () => context.pop(),
                    tooltip: 'item.close'.tr(),
                    icon: const Icon(
                      Icons.close_rounded,
                      color: AppColors.darkTextSecondary,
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
                    ItemTextField(
                      ctrl: _titleCtrl,
                      label: 'admin.title'.tr(),
                      required: true,
                    ),
                    const SizedBox(height: 12),
                    ItemTextField(
                      ctrl: _descCtrl,
                      label: 'admin.description'.tr(),
                      maxLines: 3,
                    ),
                    const SizedBox(height: 12),
                    if (_category == ItemCategory.collections.name) ...[
                      const SizedBox(height: 12),
                      CollectionImageManager(
                        imagesCtrl: _imagesCtrl,
                        onChanged: () => setState(() {}),
                        onHover: (hovering) {
                          setState(() => _isHoveringCollection = hovering);
                        },
                      ),
                    ] else ...[
                      ItemTextField(
                        ctrl: _imagesCtrl,
                        label: 'admin.image_urls'.tr(),
                        onChanged: (v) => setState(() {}),
                      ),
                      if (_imagesCtrl.text.trim().isNotEmpty) ...[
                        const SizedBox(height: 12),
                        ImageLinkPreview(
                          url: _imagesCtrl.text.split(',').first.trim(),
                        ),
                      ],
                    ],
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: ItemDropdown(
                            label: 'admin.category'.tr(),
                            value: _category,
                            options: {
                              for (final value in ItemCategory.values)
                                value.name: value.localizedName(
                                  isArabic: context.isArabic,
                                ),
                            },
                            onChanged: (v) => setState(() => _category = v),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    SubCategorySelector(
                      selected: _subCategories,
                      onChanged: (v) => setState(() => _subCategories = v),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: ItemDropdown(
                            label: 'admin.quality'.tr(),
                            value: _quality,
                            options: {
                              for (final value in ItemQuality.values)
                                value.name: value.localizedName(
                                  isArabic: context.isArabic,
                                ),
                            },
                            onChanged: (v) => setState(() => _quality = v),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: ItemTextField(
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
                          child: ItemTextField(
                            ctrl: _rateCtrl,
                            label: 'admin.rate'.tr(),
                            keyboardType: const TextInputType.numberWithOptions(
                              decimal: true,
                            ),
                            validator: (v) {
                              final d = double.tryParse(v ?? '');
                              if (d == null) return 'admin.invalid'.tr();
                              if (d < 0 || d > 10) {
                                return 'admin.rate_range'.tr();
                              }
                              return null;
                            },
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: ItemTextField(
                            ctrl: _yearCtrl,
                            label: 'admin.year'.tr(),
                            keyboardType: TextInputType.number,
                            validator: (v) {
                              if (v == null || v.trim().isEmpty) {
                                return 'admin.year_required'.tr();
                              }
                              final year = int.tryParse(v);
                              if (year == null) {
                                return 'admin.invalid_year'.tr();
                              }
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
                          child: ItemTextField(
                            ctrl: _seasonsCtrl,
                            label: 'admin.sessions'.tr(),
                            keyboardType: TextInputType.number,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: ItemTextField(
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
                height: 70,
                child: _loading
                    ? const LoadingIcon()
                    : DecoratedBox(
                        decoration: BoxDecoration(
                          gradient: AppColors.primaryGradient,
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
