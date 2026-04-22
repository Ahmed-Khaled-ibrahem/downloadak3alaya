import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../../model/item_model.dart';
import '../../providers/items/filter_provider.dart';
import '../../providers/items/filtered_items_provider.dart';
import '../../providers/items/states_provider.dart';
import '../../providers/items/stream_items_provider.dart';
import '../../repo/items_repo.dart';
import 'colors.dart';

class ItemsAdminPage extends ConsumerStatefulWidget {
  const ItemsAdminPage({super.key});

  @override
  ConsumerState<ItemsAdminPage> createState() => _ItemsAdminPageState();
}

class _ItemsAdminPageState extends ConsumerState<ItemsAdminPage>
    with SingleTickerProviderStateMixin {
  late TabController _tab;
  final _searchCtrl = TextEditingController();

  @override
  void initState() {
    super.initState();
    _tab = TabController(length: 2, vsync: this);
    _searchCtrl.addListener(
      () => ref.read(itemFilterProvider.notifier).setSearch(_searchCtrl.text),
    );
  }

  @override
  void dispose() {
    _tab.dispose();
    _searchCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AdminColors.bg,
      body: SafeArea(
        child: Column(
          children: [
            _Header(onAdd: _showAddDialog),
            _buildTabBar(),
            Expanded(
              child: TabBarView(
                controller: _tab,
                physics: const NeverScrollableScrollPhysics(),
                children: [
                  _StatsTab(),
                  _ItemsTab(onEdit: _showEditDialog, onDelete: _confirmDelete),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTabBar() {
    return Container(
      color: AdminColors.surface,
      child: TabBar(
        controller: _tab,
        indicatorColor: AdminColors.primary,
        indicatorWeight: 3,
        labelColor: AdminColors.primary,
        unselectedLabelColor: AdminColors.textSecondary,
        labelStyle: const TextStyle(
          fontFamily: 'DM Sans',
          fontSize: 13,
          fontWeight: FontWeight.w600,
          letterSpacing: 0.8,
        ),
        tabs: const [
          Tab(
            icon: Icon(Icons.bar_chart_rounded, size: 18),
            text: 'STATISTICS',
          ),
          Tab(icon: Icon(Icons.inventory_2_rounded, size: 18), text: 'ITEMS'),
        ],
      ),
    );
  }

  void _showAddDialog() {
    showDialog(
      context: context,
      builder: (_) => _ItemFormDialog(
        onSave: (item) async {
          await ItemsRepository.addItem(item);
          if (mounted) Navigator.pop(context);
          _showSnack('Item added successfully', AdminColors.success);
        },
      ),
    );
  }

  void _showEditDialog(ItemModel item) {
    showDialog(
      context: context,
      builder: (_) => _ItemFormDialog(
        existingItem: item,
        onSave: (updated) async {
          await ItemsRepository.updateItem(updated);
          if (mounted) Navigator.pop(context);
          _showSnack('Item updated', AdminColors.accent);
        },
      ),
    );
  }

  void _confirmDelete(ItemModel item) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: AdminColors.surfaceRaised,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text(
          'Delete Item',
          style: TextStyle(
            color: AdminColors.textPrimary,
            fontFamily: 'DM Sans',
            fontWeight: FontWeight.w700,
          ),
        ),
        content: Text(
          'Remove "${item.title}"?\nThis cannot be undone.',
          style: const TextStyle(
            color: AdminColors.textSecondary,
            fontFamily: 'DM Sans',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text(
              'CANCEL',
              style: TextStyle(color: AdminColors.textSecondary),
            ),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: AdminColors.error,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
            onPressed: () async {
              await ItemsRepository.deleteItem(item.id);
              if (mounted) Navigator.pop(context);
              _showSnack('Item deleted', AdminColors.error);
            },
            child: const Text('DELETE'),
          ),
        ],
      ),
    );
  }

  void _showSnack(String msg, Color color) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          msg,
          style: const TextStyle(
            color: AdminColors.textPrimary,
            fontFamily: 'DM Sans',
            fontWeight: FontWeight.w600,
          ),
        ),
        backgroundColor: AdminColors.surfaceRaised,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(10),
          side: BorderSide(color: color, width: 1.5),
        ),
        duration: const Duration(seconds: 2),
      ),
    );
  }
}

// ──────────────────────────────────────────────
//  HEADER
// ──────────────────────────────────────────────
class _Header extends StatelessWidget {
  final VoidCallback onAdd;

  const _Header({required this.onAdd});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 16),
      decoration: BoxDecoration(
        color: AdminColors.surface,
        border: const Border(
          bottom: BorderSide(color: AdminColors.border, width: 0.5),
        ),
      ),
      child: Row(
        children: [
          // Logo + title
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              gradient: AdminColors.primaryGrad,
              borderRadius: BorderRadius.circular(8),
            ),
            child: const Icon(
              Icons.movie_filter_rounded,
              color: Colors.white,
              size: 20,
            ),
          ),
          const SizedBox(width: 12),
          const Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'ITEMS ADMIN',
                style: TextStyle(
                  fontFamily: 'Bebas Neue',
                  fontSize: 20,
                  color: AdminColors.textPrimary,
                  letterSpacing: 2,
                ),
              ),
              Text(
                'Dashboard Panel',
                style: TextStyle(
                  fontFamily: 'DM Sans',
                  fontSize: 11,
                  color: AdminColors.textSecondary,
                  letterSpacing: 0.5,
                ),
              ),
            ],
          ),
          const Spacer(),
          _GradientButton(
            icon: Icons.add_rounded,
            label: 'ADD ITEM',
            onTap: onAdd,
          ),
        ],
      ),
    );
  }
}

// ──────────────────────────────────────────────
//  STATS TAB
// ──────────────────────────────────────────────
class _StatsTab extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final statsAsync = ref.watch(statsProvider);
    final itemsAsync = ref.watch(itemsStreamProvider);

    return statsAsync.when(
      loading: () => const Center(
        child: CircularProgressIndicator(color: AdminColors.primary),
      ),
      error: (e, _) => Center(
        child: Text(
          'Error: $e',
          style: const TextStyle(color: AdminColors.error),
        ),
      ),
      data: (stats) => ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // KPI row 1
          Row(
            children: [
              Expanded(
                child: _KpiCard(
                  label: 'TOTAL ITEMS',
                  value: stats.total.toString(),
                  icon: Icons.inventory_2_rounded,
                  color: AdminColors.primary,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _KpiCard(
                  label: 'AVG RATE',
                  value: stats.avgRate.toStringAsFixed(1),
                  icon: Icons.star_rounded,
                  color: AdminColors.ratingStar,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _KpiCard(
                  label: 'ADDED THIS MONTH',
                  value: stats.addedThisMonth.toString(),
                  icon: Icons.calendar_month_rounded,
                  color: AdminColors.info,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          // KPI row 2
          Row(
            children: [
              Expanded(
                child: _KpiCard(
                  label: 'TOP RATE',
                  value: stats.maxRate.toStringAsFixed(1),
                  icon: Icons.military_tech_rounded,
                  color: AdminColors.success,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _KpiCard(
                  label: 'TOTAL SIZE',
                  value: _fmtSize(stats.totalSize),
                  icon: Icons.straighten_rounded,
                  color: AdminColors.warning,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _KpiCard(
                  label: 'CATEGORIES',
                  value: stats.byCategory.length.toString(),
                  icon: Icons.category_rounded,
                  color: AdminColors.accentSoft,
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          // Charts row
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: _BarChartCard(
                  title: 'BY CATEGORY',
                  data: stats.byCategory,
                  color: AdminColors.primary,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _BarChartCard(
                  title: 'BY QUALITY',
                  data: stats.byQuality,
                  color: AdminColors.accent,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          // Rate distribution
          itemsAsync.when(
            loading: () => const SizedBox.shrink(),
            error: (_, __) => const SizedBox.shrink(),
            data: (items) => _RateDistributionCard(items: items),
          ),
        ],
      ),
    );
  }

  String _fmtSize(int s) {
    if (s >= 1000000) return '${(s / 1000000).toStringAsFixed(1)}M';
    if (s >= 1000) return '${(s / 1000).toStringAsFixed(1)}K';
    return s.toString();
  }
}

// ──────────────────────────────────────────────
//  KPI CARD
// ──────────────────────────────────────────────
class _KpiCard extends StatelessWidget {
  final String label, value;
  final IconData icon;
  final Color color;

  const _KpiCard({
    required this.label,
    required this.value,
    required this.icon,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AdminColors.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AdminColors.border, width: 0.5),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Icon(icon, color: color, size: 16),
              ),
              Text(
                label,
                style: TextStyle(
                  fontFamily: 'DM Sans',
                  fontSize: 9,
                  fontWeight: FontWeight.w600,
                  color: AdminColors.textDisabled,
                  letterSpacing: 0.8,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            value,
            style: TextStyle(
              fontFamily: 'Bebas Neue',
              fontSize: 28,
              color: color,
              letterSpacing: 1,
            ),
          ),
        ],
      ),
    );
  }
}

// ──────────────────────────────────────────────
//  BAR CHART CARD
// ──────────────────────────────────────────────
class _BarChartCard extends StatelessWidget {
  final String title;
  final Map<String, int> data;
  final Color color;

  const _BarChartCard({
    required this.title,
    required this.data,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    if (data.isEmpty) {
      return Container(
        height: 180,
        decoration: BoxDecoration(
          color: AdminColors.surface,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: AdminColors.border, width: 0.5),
        ),
        child: const Center(
          child: Text(
            'No data',
            style: TextStyle(
              color: AdminColors.textDisabled,
              fontFamily: 'DM Sans',
            ),
          ),
        ),
      );
    }
    final maxVal = data.values.reduce(math.max).toDouble();
    final sorted = data.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AdminColors.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AdminColors.border, width: 0.5),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              fontFamily: 'Bebas Neue',
              fontSize: 15,
              color: AdminColors.textSecondary,
              letterSpacing: 1.5,
            ),
          ),
          const SizedBox(height: 12),
          ...sorted
              .take(6)
              .map(
                (e) => _BarRow(
                  label: e.key,
                  value: e.value,
                  max: maxVal,
                  color: color,
                ),
              ),
        ],
      ),
    );
  }
}

class _BarRow extends StatelessWidget {
  final String label;
  final int value;
  final double max;
  final Color color;

  const _BarRow({
    required this.label,
    required this.value,
    required this.max,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    final pct = max > 0 ? value / max : 0.0;
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                label,
                style: const TextStyle(
                  fontFamily: 'DM Sans',
                  fontSize: 11,
                  color: AdminColors.textSecondary,
                ),
              ),
              Text(
                value.toString(),
                style: TextStyle(
                  fontFamily: 'DM Sans',
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                  color: color,
                ),
              ),
            ],
          ),
          const SizedBox(height: 3),
          Stack(
            children: [
              Container(
                height: 5,
                decoration: BoxDecoration(
                  color: AdminColors.border,
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
              FractionallySizedBox(
                widthFactor: pct,
                child: Container(
                  height: 5,
                  decoration: BoxDecoration(
                    color: color,
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

// ──────────────────────────────────────────────
//  RATE DISTRIBUTION CARD
// ──────────────────────────────────────────────
class _RateDistributionCard extends StatelessWidget {
  final List<ItemModel> items;

  const _RateDistributionCard({required this.items});

  @override
  Widget build(BuildContext context) {
    // Bucket rates into 0-1, 1-2, 2-3, 3-4, 4-5
    final buckets = List<int>.filled(5, 0);
    for (final i in items) {
      final b = (i.rate.clamp(0, 4.99)).floor();
      buckets[b]++;
    }
    final maxB = buckets.reduce(math.max).toDouble();

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AdminColors.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AdminColors.border, width: 0.5),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'RATE DISTRIBUTION',
            style: TextStyle(
              fontFamily: 'Bebas Neue',
              fontSize: 15,
              color: AdminColors.textSecondary,
              letterSpacing: 1.5,
            ),
          ),
          const SizedBox(height: 16),
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: List.generate(5, (i) {
              final pct = maxB > 0 ? buckets[i] / maxB : 0.0;
              final colors = [
                AdminColors.error,
                AdminColors.warning,
                AdminColors.accent,
                AdminColors.info,
                AdminColors.success,
              ];
              return Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  child: Column(
                    children: [
                      Text(
                        buckets[i].toString(),
                        style: TextStyle(
                          fontFamily: 'DM Sans',
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          color: colors[i],
                        ),
                      ),
                      const SizedBox(height: 4),
                      Container(
                        height: 80 * pct + 4,
                        decoration: BoxDecoration(
                          color: colors[i].withValues(alpha: 0.7),
                          borderRadius: const BorderRadius.vertical(
                            top: Radius.circular(4),
                          ),
                        ),
                      ),
                      const SizedBox(height: 6),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.star_rounded, color: colors[i], size: 11),
                          Text(
                            '${i + 1}',
                            style: const TextStyle(
                              fontFamily: 'DM Sans',
                              fontSize: 10,
                              color: AdminColors.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              );
            }),
          ),
        ],
      ),
    );
  }
}

// ──────────────────────────────────────────────
//  ITEMS TAB
// ──────────────────────────────────────────────
class _ItemsTab extends ConsumerWidget {
  final void Function(ItemModel) onEdit;
  final void Function(ItemModel) onDelete;

  const _ItemsTab({required this.onEdit, required this.onDelete});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Column(
      children: [
        _FilterBar(),
        Expanded(
          child: _ItemsList(onEdit: onEdit, onDelete: onDelete),
        ),
      ],
    );
  }
}

// ──────────────────────────────────────────────
//  FILTER BAR
// ──────────────────────────────────────────────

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
    final filtered = ref.watch(filteredItemsProvider);
    final count = filtered.whenOrNull(data: (l) => l.length) ?? 0;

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
                    onChanged: notifier.setSearch,
                    style: const TextStyle(
                      color: AdminColors.textPrimary,
                      fontFamily: 'DM Sans',
                      fontSize: 13,
                    ),
                    decoration: const InputDecoration(
                      hintText: 'Search title, description, category…',
                      hintStyle: TextStyle(
                        color: AdminColors.textDisabled,
                        fontFamily: 'DM Sans',
                        fontSize: 13,
                      ),
                      prefixIcon: Icon(
                        Icons.search_rounded,
                        color: AdminColors.textDisabled,
                        size: 18,
                      ),
                      border: InputBorder.none,
                      contentPadding: EdgeInsets.symmetric(vertical: 10),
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
                  tooltip: 'Reset filters',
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
                const Padding(
                  padding: EdgeInsets.only(right: 6, top: 5),
                  child: Text(
                    'CAT:',
                    style: TextStyle(
                      fontFamily: 'DM Sans',
                      fontSize: 10,
                      color: AdminColors.textDisabled,
                      letterSpacing: 0.5,
                    ),
                  ),
                ),
                ...itemsCategories.map(
                  (cat) => Padding(
                    padding: const EdgeInsets.only(right: 6),
                    child: _FilterChip(
                      label: cat,
                      selected: filter.category == cat,
                      onTap: () => notifier.setCategory(
                        filter.category == cat ? null : cat,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 6),
                const Padding(
                  padding: EdgeInsets.only(right: 6, top: 5),
                  child: Text(
                    'Q:',
                    style: TextStyle(
                      fontFamily: 'DM Sans',
                      fontSize: 10,
                      color: AdminColors.textDisabled,
                      letterSpacing: 0.5,
                    ),
                  ),
                ),
                ...itemsQualities.map(
                  (q) => Padding(
                    padding: const EdgeInsets.only(right: 6),
                    child: _FilterChip(
                      label: q,
                      selected: filter.quality == q,
                      onTap: () =>
                          notifier.setQuality(filter.quality == q ? null : q),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 6),
          // Result count
          Row(
            children: [
              Text(
                '$count results',
                style: const TextStyle(
                  fontFamily: 'DM Sans',
                  fontSize: 11,
                  color: AdminColors.textDisabled,
                ),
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

// ──────────────────────────────────────────────
//  ITEMS LIST
// ──────────────────────────────────────────────
class _ItemsList extends ConsumerWidget {
  final void Function(ItemModel) onEdit;
  final void Function(ItemModel) onDelete;

  const _ItemsList({required this.onEdit, required this.onDelete});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final async = ref.watch(filteredItemsProvider);

    return async.when(
      loading: () => const Center(
        child: CircularProgressIndicator(color: AdminColors.primary),
      ),
      error: (e, _) => Center(
        child: Text(
          'Error: $e',
          style: const TextStyle(color: AdminColors.error),
        ),
      ),
      data: (items) {
        if (items.isEmpty) {
          return const Center(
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
                  'No items found',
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
        return ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: items.length,
          itemBuilder: (_, i) => Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: _ItemCard(
              item: items[i],
              onEdit: onEdit,
              onDelete: onDelete,
            ),
          ),
        );
      },
    );
  }
}

// ──────────────────────────────────────────────
//  ITEM CARD
// ──────────────────────────────────────────────
class _ItemCard extends StatelessWidget {
  final ItemModel item;
  final void Function(ItemModel) onEdit;
  final void Function(ItemModel) onDelete;

  const _ItemCard({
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
      child: IntrinsicHeight(
        child: Row(
          children: [
            // Thumbnail / image count
            Container(
              width: 72,
              decoration: BoxDecoration(
                color: AdminColors.surfaceRaised,
                borderRadius: const BorderRadius.horizontal(
                  left: Radius.circular(12),
                ),
              ),
              child: item.images.isNotEmpty
                  ? ClipRRect(
                      borderRadius: const BorderRadius.horizontal(
                        left: Radius.circular(12),
                      ),
                      child: Image.network(
                        item.images.first,
                        fit: BoxFit.cover,
                        errorBuilder: (_, __, ___) => const Icon(
                          Icons.broken_image_rounded,
                          color: AdminColors.textDisabled,
                        ),
                      ),
                    )
                  : const Icon(
                      Icons.movie_creation_outlined,
                      color: AdminColors.textDisabled,
                      size: 28,
                    ),
            ),
            // Content
            Expanded(
              child: Padding(
                padding: const EdgeInsets.all(12),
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
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                              color: AdminColors.textPrimary,
                            ),
                          ),
                        ),
                        _StarRating(rate: item.rate),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      item.description,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontFamily: 'DM Sans',
                        fontSize: 11,
                        color: AdminColors.textSecondary,
                        height: 1.4,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 6,
                      runSpacing: 4,
                      children: [
                        _Tag(item.category, AdminColors.primary),
                        _Tag(item.subCategory, AdminColors.info),
                        _Tag(item.quality, qualityColor),
                        _Tag('${item.size} MB', AdminColors.textSecondary),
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
            Column(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                IconButton(
                  onPressed: () => onEdit(item),
                  icon: const Icon(
                    Icons.edit_rounded,
                    color: AdminColors.accent,
                    size: 18,
                  ),
                  tooltip: 'Edit',
                ),
                IconButton(
                  onPressed: () => onDelete(item),
                  icon: const Icon(
                    Icons.delete_outline_rounded,
                    color: AdminColors.error,
                    size: 18,
                  ),
                  tooltip: 'Delete',
                ),
              ],
            ),
            const SizedBox(width: 4),
          ],
        ),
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
class _ItemFormDialog extends StatefulWidget {
  final ItemModel? existingItem;
  final Future<void> Function(ItemModel) onSave;

  const _ItemFormDialog({this.existingItem, required this.onSave});

  @override
  State<_ItemFormDialog> createState() => _ItemFormDialogState();
}

class _ItemFormDialogState extends State<_ItemFormDialog> {
  final _formKey = GlobalKey<FormState>();

  late final TextEditingController _titleCtrl;
  late final TextEditingController _descCtrl;
  late final TextEditingController _imagesCtrl; // comma-separated URLs
  late final TextEditingController _sizeCtrl;
  late final TextEditingController _rateCtrl;
  late final TextEditingController _yearCtrl;

  String _category = itemsCategories.first;
  String _subCategory = itemsSubCategories.first;
  String _quality = itemsQualities.first;
  bool _loading = false;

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
    if (e != null) {
      _category = e.category.isNotEmpty ? e.category : itemsCategories.first;
      _subCategory = e.subCategory.isNotEmpty ? e.subCategory : itemsSubCategories.first;
      _quality = e.quality.isNotEmpty ? e.quality : itemsQualities.first;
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
        subCategory: _subCategory,
        size: int.tryParse(_sizeCtrl.text) ?? 0,
        quality: _quality,
        rate: double.tryParse(_rateCtrl.text) ?? 0.0,
        addedAt: widget.existingItem?.addedAt ?? DateTime.now(),
        year: _yearCtrl.text.trim(),
      );

      await widget.onSave(item);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Error: $e',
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
                    isEdit ? 'EDIT ITEM' : 'ADD ITEM',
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
                  padding: const EdgeInsets.all(20),
                  children: [
                    _DField(ctrl: _titleCtrl, label: 'Title', required: true),
                    const SizedBox(height: 12),
                    _DField(ctrl: _descCtrl, label: 'Description', maxLines: 3),
                    const SizedBox(height: 12),
                    _DField(
                      ctrl: _imagesCtrl,
                      label: 'Image URLs (comma-separated)',
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: _DDropdown(
                            label: 'Category',
                            value: _category,
                            items: itemsCategories,
                            onChanged: (v) => setState(() => _category = v!),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: _DDropdown(
                            label: 'Sub-category',
                            value: _subCategory,
                            items: itemsSubCategories,
                            onChanged: (v) => setState(() => _subCategory = v!),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: _DDropdown(
                            label: 'Quality',
                            value: _quality,
                            items: itemsQualities,
                            onChanged: (v) => setState(() => _quality = v!),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: _DField(
                            ctrl: _sizeCtrl,
                            label: 'Size (MB)',
                            keyboardType: TextInputType.number,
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
                            label: 'Rate (0-5)',
                            keyboardType: const TextInputType.numberWithOptions(
                              decimal: true,
                            ),
                            validator: (v) {
                              final d = double.tryParse(v ?? '');
                              if (d == null) return 'Invalid';
                              if (d < 0 || d > 5) return '0-5 only';
                              return null;
                            },
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: _DField(
                            ctrl: _yearCtrl,
                            label: 'Year',
                            keyboardType: TextInputType.number,
                            validator: (v) {
                              if (v == null || v.trim().isEmpty) return 'Year is required';
                              final year = int.tryParse(v);
                              if (year == null) return 'Invalid year';
                              if (year < 1900 || year > 2100) return '1900-2100';
                              return null;
                            },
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
                            isEdit ? 'SAVE CHANGES' : 'ADD ITEM',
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

class _DDropdown extends StatelessWidget {
  final String label, value;
  final List<String> items;
  final void Function(String?) onChanged;

  const _DDropdown({
    required this.label,
    required this.value,
    required this.items,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return DropdownButtonFormField<String>(
      value: value,
      onChanged: onChanged,
      dropdownColor: AdminColors.surfaceRaised,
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
      ),
      items: items
          .map((i) => DropdownMenuItem(value: i, child: Text(i)))
          .toList(),
    );
  }
}

class _DateField extends StatelessWidget {
  final String label;
  final DateTime value;
  final void Function(DateTime) onChanged;

  const _DateField({
    required this.label,
    required this.value,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () async {
        final picked = await showDatePicker(
          context: context,
          initialDate: value,
          firstDate: DateTime(2000),
          lastDate: DateTime(2100),
          builder: (ctx, child) => Theme(
            data: ThemeData.dark().copyWith(
              colorScheme: const ColorScheme.dark(
                primary: AdminColors.primary,
                surface: AdminColors.surfaceRaised,
              ),
            ),
            child: child!,
          ),
        );
        if (picked != null) onChanged(picked);
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
        decoration: BoxDecoration(
          color: AdminColors.surface,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: AdminColors.border),
        ),
        child: Row(
          children: [
            const Icon(
              Icons.calendar_today_rounded,
              color: AdminColors.textSecondary,
              size: 14,
            ),
            const SizedBox(width: 8),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: const TextStyle(
                    fontFamily: 'DM Sans',
                    fontSize: 11,
                    color: AdminColors.textSecondary,
                  ),
                ),
                Text(
                  DateFormat('dd MMM yyyy').format(value),
                  style: const TextStyle(
                    fontFamily: 'DM Sans',
                    fontSize: 12,
                    color: AdminColors.textPrimary,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

// ──────────────────────────────────────────────
//  GRADIENT BUTTON
// ──────────────────────────────────────────────
class _GradientButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  const _GradientButton({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
        decoration: BoxDecoration(
          gradient: AdminColors.primaryGrad,
          borderRadius: BorderRadius.circular(8),
        ),
        child: Row(
          children: [
            Icon(icon, color: Colors.white, size: 16),
            const SizedBox(width: 6),
            Text(
              label,
              style: const TextStyle(
                fontFamily: 'Bebas Neue',
                fontSize: 14,
                color: Colors.white,
                letterSpacing: 1,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
