import 'package:downloadak3alaya/view/admin/statis_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../app/helpers/app_toast.dart';
import '../../model/item_model.dart';
import '../../providers/items/filter_provider.dart';
import '../../repo/items_repo.dart';
import 'colors.dart';
import 'global_page.dart';
import 'items_page.dart';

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
    _tab = TabController(length: 3, vsync: this);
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
                  StatsTab(),
                  ItemsTab(onEdit: _showEditDialog, onDelete: _confirmDelete),
                  const GlobalTab(),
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
          Tab(icon: Icon(Icons.settings_rounded, size: 18), text: 'GLOBAL'),
        ],
      ),
    );
  }

  void _showAddDialog() {
    showDialog(
      context: context,
      builder: (_) => ItemFormDialog(
        onSave: (item) async {
          await ItemsRepository.addItem(item);
          if (mounted) context.pop();
          AppToast.success('Item added successfully');
        },
      ),
    );
  }

  void _showEditDialog(ItemModel item) {
    showDialog(
      context: context,
      builder: (_) => ItemFormDialog(
        existingItem: item,
        onSave: (updated) async {
          await ItemsRepository.updateItem(updated);
          if (mounted) context.pop();
          AppToast.info("item updated");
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
            onPressed: () => context.pop(),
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
              if (mounted) context.pop();
              AppToast.info("item deleted");
            },
            child: const Text('DELETE'),
          ),
        ],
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
          IconButton(
            onPressed: () {
              context.go('/home');
            },
            icon: Icon(Icons.home),
          ),
          SizedBox(width: 20),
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
