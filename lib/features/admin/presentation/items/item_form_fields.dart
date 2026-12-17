import 'package:downloadak3alaya/core/formatters/locale_extension.dart';
import 'package:downloadak3alaya/core/theme/app_colors.dart';
import 'package:downloadak3alaya/features/catalog/domain/item_sub_category.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:material_ui/material_ui.dart';

const _fieldStyle = TextStyle(color: AppColors.darkTextPrimary, fontSize: 13);

InputDecoration _decoration(String label) => InputDecoration(
  labelText: label,
  labelStyle: const TextStyle(color: AppColors.darkTextSecondary, fontSize: 12),
  filled: true,
  fillColor: AppColors.darkSurface,
  contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
  border: OutlineInputBorder(
    borderRadius: BorderRadius.circular(8),
    borderSide: const BorderSide(color: AppColors.darkBorder),
  ),
  enabledBorder: OutlineInputBorder(
    borderRadius: BorderRadius.circular(8),
    borderSide: const BorderSide(color: AppColors.darkBorder),
  ),
  focusedBorder: OutlineInputBorder(
    borderRadius: BorderRadius.circular(8),
    borderSide: const BorderSide(color: AppColors.primary, width: 1.5),
  ),
  errorBorder: OutlineInputBorder(
    borderRadius: BorderRadius.circular(8),
    borderSide: const BorderSide(color: AppColors.error),
  ),
);

class ItemTextField extends StatelessWidget {
  final TextEditingController ctrl;
  final String label;
  final int maxLines;
  final TextInputType? keyboardType;
  final String? Function(String?)? validator;
  final bool required;
  final void Function(String)? onChanged;

  const ItemTextField({
    super.key,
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
      style: _fieldStyle,
      decoration: _decoration(label),
      validator:
          validator ??
          (required
              ? (v) => (v == null || v.trim().isEmpty)
                    ? 'admin.field_required'.tr()
                    : null
              : null),
    );
  }
}

/// A dropdown over the values of an enum, stored by name.
class ItemDropdown extends StatelessWidget {
  const ItemDropdown({
    super.key,
    required this.label,
    required this.value,
    required this.options,
    required this.onChanged,
  });

  final String label;
  final String value;

  /// The label of each value.
  final Map<String, String> options;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    return DropdownButtonFormField<String>(
      // A value this version of the app does not know cannot be selected.
      initialValue: options.containsKey(value) ? value : null,
      onChanged: (value) {
        if (value != null) onChanged(value);
      },
      dropdownColor: AppColors.darkSurfaceRaised,
      isExpanded: true,
      style: GoogleFonts.alexandria(textStyle: _fieldStyle),
      decoration: _decoration(label),
      items: [
        for (final MapEntry(:key, :value) in options.entries)
          DropdownMenuItem(
            value: key,
            child: Text(value, overflow: TextOverflow.ellipsis),
          ),
      ],
    );
  }
}

class SubCategorySelector extends StatelessWidget {
  final List<String> selected;
  final void Function(List<String>) onChanged;

  const SubCategorySelector({
    super.key,
    required this.selected,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'admin.sub_categories'.tr(),
          style: const TextStyle(
            color: AppColors.darkTextSecondary,
            fontSize: 12,
          ),
        ),
        const SizedBox(height: 8),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: AppColors.darkSurface,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: AppColors.darkBorder),
          ),
          child: Wrap(
            spacing: 8,
            runSpacing: 8,
            children: ItemSubCategory.values.map((cat) {
              final isSelected = selected.contains(cat.name);
              return FilterChip(
                label: Text(
                  cat.localizedName(isArabic: context.isArabic),
                  style: TextStyle(
                    fontSize: 11,
                    color: isSelected
                        ? Colors.white
                        : AppColors.darkTextSecondary,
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
                selectedColor: AppColors.primary,
                backgroundColor: AppColors.darkSurfaceRaised,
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
