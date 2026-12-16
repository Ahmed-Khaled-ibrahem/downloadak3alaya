import 'package:downloadak3alaya/core/theme/app_colors.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:material_ui/material_ui.dart';

/// Page controls for every paged list. Shows nothing for a single page.
class PaginationBar extends StatelessWidget {
  const PaginationBar({
    super.key,
    required this.currentPage,
    required this.totalPages,
    required this.onPageSelected,
    this.showPageNumbers = false,
  });

  final int currentPage;
  final int totalPages;
  final ValueChanged<int> onPageSelected;

  /// Adds a button for each nearby page between the arrows.
  final bool showPageNumbers;

  @override
  Widget build(BuildContext context) {
    if (totalPages <= 1) return const SizedBox.shrink();

    final isWide = MediaQuery.of(context).size.width >= 700;
    final isFirst = currentPage <= 1;
    final isLast = currentPage >= totalPages;

    return Column(
      children: [
        Text(
          'find.page_info'.tr(args: ['$currentPage', '$totalPages']),
          style: const TextStyle(
            fontSize: 12,
            letterSpacing: 1,
            fontWeight: FontWeight.w500,
          ),
        ),
        const SizedBox(height: 16),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (isWide)
              _arrow(
                Icons.first_page_rounded,
                'find.first_page'.tr(),
                isFirst ? null : 1,
              ),
            _arrow(
              Icons.chevron_left_rounded,
              'find.prev_page'.tr(),
              isFirst ? null : currentPage - 1,
            ),
            const SizedBox(width: 8),
            if (showPageNumbers) ...[
              Flexible(
                child: Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  alignment: WrapAlignment.center,
                  children: [
                    for (final page in visiblePages(currentPage, totalPages))
                      if (page == null)
                        const Padding(
                          padding: EdgeInsets.all(8),
                          child: Text(
                            '...',
                            style: TextStyle(fontWeight: FontWeight.bold),
                          ),
                        )
                      else
                        _PageNumber(
                          number: page,
                          isCurrent: page == currentPage,
                          onTap: () => onPageSelected(page),
                        ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
            ],
            _arrow(
              Icons.chevron_right_rounded,
              'find.next_page'.tr(),
              isLast ? null : currentPage + 1,
            ),
            if (isWide)
              _arrow(
                Icons.last_page_rounded,
                'find.last_page'.tr(),
                isLast ? null : totalPages,
              ),
          ],
        ),
      ],
    );
  }

  Widget _arrow(IconData icon, String tooltip, int? target) => IconButton(
    onPressed: target == null ? null : () => onPageSelected(target),
    icon: Icon(icon, size: 20),
    tooltip: tooltip,
  );
}

/// The first, the last and the pages around [current]. Null is a gap.
List<int?> visiblePages(int current, int total) {
  if (total <= 5) return [for (var page = 1; page <= total; page++) page];

  final (start, end) = switch (current) {
    <= 2 => (2, 3),
    _ when current >= total - 1 => (total - 2, total - 1),
    _ => (current - 1, current + 1),
  };
  return [
    1,
    if (start > 2) null,
    for (var page = start; page <= end; page++) page,
    if (end < total - 1) null,
    total,
  ];
}

class _PageNumber extends StatelessWidget {
  const _PageNumber({
    required this.number,
    required this.isCurrent,
    required this.onTap,
  });

  final int number;
  final bool isCurrent;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: BoxDecoration(
          color: isCurrent
              ? AppColors.primary
              : Colors.white.withValues(alpha: 0.03),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isCurrent
                ? AppColors.primary
                : Colors.white.withValues(alpha: 0.1),
          ),
          boxShadow: [
            if (isCurrent)
              BoxShadow(
                color: AppColors.primary.withValues(alpha: 0.3),
                blurRadius: 10,
                offset: const Offset(0, 4),
              ),
          ],
        ),
        child: Text(
          '$number',
          style: TextStyle(
            color: isCurrent ? Colors.white : null,
            fontWeight: isCurrent ? FontWeight.bold : FontWeight.normal,
            fontSize: 14,
          ),
        ),
      ),
    );
  }
}
