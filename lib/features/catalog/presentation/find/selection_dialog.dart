import 'package:downloadak3alaya/core/theme/app_colors.dart';
import 'package:downloadak3alaya/core/theme/app_palette.dart';
import 'package:downloadak3alaya/core/theme/app_text_styles.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

/// Lets the user pick one of [items]. Null stands for "all".
void showSelectionDialog<T>({
  required BuildContext context,
  required String title,
  required List<T> items,
  required T selectedValue,
  required void Function(T?) onChanged,
  String Function(T)? itemLabel,
}) {
  showDialog(
    context: context,
    builder: (context) => AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      titlePadding: const EdgeInsets.fromLTRB(24, 24, 24, 8),
      title: Row(
        children: [
          Expanded(
            child: Text(
              'find.select'.tr(args: [title]),
              style: AppTextStyles.headlineSmall.copyWith(
                color: context.palette.textPrimary,
              ),
            ),
          ),
          IconButton(
            onPressed: () => context.pop(),
            tooltip: 'item.close'.tr(),
            icon: const Icon(Icons.close_rounded, size: 20),
          ),
        ],
      ),
      contentPadding: const EdgeInsets.symmetric(vertical: 8),
      content: SizedBox(
        width: 400,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Divider(height: 1),
            ConstrainedBox(
              constraints: BoxConstraints(
                maxHeight: MediaQuery.of(context).size.height * 0.6,
              ),
              child: ListView.builder(
                shrinkWrap: true,
                itemCount: items.length,
                itemBuilder: (context, index) {
                  final item = items[index];
                  final isSelected = item == selectedValue;
                  final label = item == null
                      ? 'find.filter_all'.tr()
                      : (itemLabel != null ? itemLabel(item) : item.toString());

                  return ListTile(
                    selected: isSelected,
                    onTap: () {
                      onChanged(item);
                      context.pop();
                    },
                    contentPadding: const EdgeInsets.symmetric(horizontal: 24),
                    leading: Icon(
                      isSelected
                          ? Icons.radio_button_checked_rounded
                          : Icons.radio_button_off_rounded,
                      color: isSelected
                          ? AppColors.primary
                          : context.palette.textSecondary,
                      size: 20,
                    ),
                    title: Text(
                      label,
                      style: TextStyle(
                        color: isSelected
                            ? context.palette.textPrimary
                            : context.palette.textSecondary,
                        fontWeight: isSelected
                            ? FontWeight.bold
                            : FontWeight.normal,
                      ),
                    ),
                    trailing: isSelected
                        ? const Icon(
                            Icons.check_rounded,
                            color: AppColors.primary,
                            size: 20,
                          )
                        : null,
                  );
                },
              ),
            ),
          ],
        ),
      ),
    ),
  );
}
