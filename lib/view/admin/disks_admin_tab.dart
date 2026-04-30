import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../model/disk_model.dart';
import '../../providers/disks/disks_provider.dart';
import '../../repo/disks_repo.dart';
import 'colors.dart';

// ─────────────────────────────────────────────────────────────
//  Main Tab
// ─────────────────────────────────────────────────────────────
class DisksTab extends ConsumerWidget {
  const DisksTab({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final disksAsync = ref.watch(disksAdminProvider);

    return Scaffold(
      backgroundColor: AdminColors.bg,
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: AdminColors.primary,
        icon: const Icon(Icons.add, color: Colors.white),
        label: Text(
          'admin.add_disk'.tr(),
          style: TextStyle(
            color: Colors.white,
            fontFamily: 'Bebas Neue',
            letterSpacing: 1.2,
          ),
        ),
        onPressed: () => _showDiskForm(context, ref, null),
      ),
      body: disksAsync.when(
        data: (disks) => disks.isEmpty
            ? _buildEmpty()
            : GridView.builder(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 96),
                gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                  maxCrossAxisExtent: 280,
                  childAspectRatio: 0.72,
                  crossAxisSpacing: 12,
                  mainAxisSpacing: 12,
                ),
                itemCount: disks.length,
                itemBuilder: (ctx, i) => _DiskCard(
                  disk: disks[i],
                  onEdit: () => _showDiskForm(context, ref, disks[i]),
                  onDelete: () => _confirmDelete(context, ref, disks[i]),
                ),
              ),
        loading: () => const Center(
          child: CircularProgressIndicator(color: AdminColors.primary),
        ),
        error: (e, _) => Center(
          child: Text(
            'common.error'.tr(args: [e.toString()]),
            style: const TextStyle(color: AdminColors.error),
          ),
        ),
      ),
    );
  }

  Widget _buildEmpty() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.disc_full_rounded,
            size: 72,
            color: AdminColors.textDisabled.withOpacity(0.4),
          ),
          const SizedBox(height: 16),
          Text(
            'admin.no_disks'.tr(),
            style: TextStyle(color: AdminColors.textSecondary, fontSize: 16),
          ),
          const SizedBox(height: 8),
          Text(
            'admin.tap_to_add_disk'.tr(),
            style: TextStyle(color: AdminColors.textDisabled, fontSize: 13),
          ),
        ],
      ),
    );
  }

  void _showDiskForm(BuildContext context, WidgetRef ref, DiskModel? existing) {
    showDialog(
      context: context,
      builder: (_) => DiskFormDialog(
        existing: existing,
        onSave: (disk) async {
          if (existing == null) {
            await DisksRepository.create(disk);
          } else {
            await DisksRepository.update(disk);
          }
          ref.invalidate(disksAdminProvider);
        },
      ),
    );
  }

  void _confirmDelete(BuildContext context, WidgetRef ref, DiskModel disk) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: AdminColors.surfaceRaised,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Text(
          'admin.delete_disk'.tr(),
          style: TextStyle(
            color: AdminColors.textPrimary,
            fontFamily: 'DM Sans',
            fontWeight: FontWeight.w700,
          ),
        ),
        content: Text(
          'admin.confirm_delete_disk'.tr(args: [disk.englishName]),
          style: const TextStyle(
            color: AdminColors.textSecondary,
            fontFamily: 'DM Sans',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => context.pop(),
            child: Text(
              'admin.cancel'.tr(),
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
              await DisksRepository.delete(disk.id);
              ref.invalidate(disksAdminProvider);
              if (context.mounted) context.pop();
            },
            child: Text('admin.delete'.tr()),
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────
//  Disk Card
// ─────────────────────────────────────────────────────────────
class _DiskCard extends StatelessWidget {
  final DiskModel disk;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  const _DiskCard({
    required this.disk,
    required this.onEdit,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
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
            child: ClipRRect(
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(12),
              ),
              child: disk.image.isNotEmpty
                  ? Image.network(
                      disk.image,
                      width: double.infinity,
                      height: double.infinity,
                      fit: BoxFit.cover,
                      errorBuilder: (_, __, ___) => _placeholder(),
                    )
                  : _placeholder(),
            ),
          ),

          // Info
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 10, 12, 4),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  disk.englishName,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: AdminColors.textPrimary,
                    fontWeight: FontWeight.bold,
                    fontSize: 14,
                    fontFamily: 'DM Sans',
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  disk.arabicName,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: AdminColors.textSecondary,
                    fontSize: 12,
                    fontFamily: 'DM Sans',
                  ),
                ),
                const SizedBox(height: 6),
                Row(
                  children: [
                    _chip(_statusColor(disk.status), disk.status),
                    const SizedBox(width: 6),
                    _chip(_conditionColor(disk.condition), disk.condition),
                  ],
                ),
                const SizedBox(height: 6),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      '${disk.realSize}/${disk.maximumSize} GB',
                      style: const TextStyle(
                        color: AdminColors.textDisabled,
                        fontSize: 11,
                      ),
                    ),
                    Text(
                      '${disk.price.toStringAsFixed(0)} EGP',
                      style: const TextStyle(
                        color: AdminColors.accent,
                        fontWeight: FontWeight.bold,
                        fontSize: 13,
                        fontFamily: 'Bebas Neue',
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),

          // Actions
          Padding(
            padding: const EdgeInsets.fromLTRB(8, 0, 8, 8),
            child: Row(
              children: [
                Expanded(
                  child: TextButton.icon(
                    onPressed: onEdit,
                    icon: const Icon(Icons.edit_rounded, size: 14),
                    label: Text('admin.edit'.tr(), style: TextStyle(fontSize: 12)),
                    style: TextButton.styleFrom(
                      foregroundColor: AdminColors.info,
                      padding: const EdgeInsets.symmetric(vertical: 6),
                    ),
                  ),
                ),
                const SizedBox(width: 4),
                Expanded(
                  child: TextButton.icon(
                    onPressed: onDelete,
                    icon: const Icon(Icons.delete_outline_rounded, size: 14),
                    label: Text('admin.delete'.tr(), style: TextStyle(fontSize: 12)),
                    style: TextButton.styleFrom(
                      foregroundColor: AdminColors.error,
                      padding: const EdgeInsets.symmetric(vertical: 6),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _placeholder() {
    return Container(
      color: AdminColors.surfaceRaised,
      child: const Center(
        child: Icon(
          Icons.disc_full_rounded,
          size: 48,
          color: AdminColors.border,
        ),
      ),
    );
  }

  Widget _chip(Color color, String label) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(
        color: color.withOpacity(0.12),
        borderRadius: BorderRadius.circular(4),
        border: Border.all(color: color.withOpacity(0.4)),
      ),
      child: Text(
        label.toUpperCase(),
        style: TextStyle(
          color: color,
          fontSize: 9,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  Color _statusColor(String status) {
    switch (status.toLowerCase()) {
      case 'new':
        return AdminColors.success;
      case 'used':
        return AdminColors.warning;
      default:
        return AdminColors.textDisabled;
    }
  }

  Color _conditionColor(String condition) {
    switch (condition.toLowerCase()) {
      case 'good':
        return AdminColors.info;
      case 'fair':
        return AdminColors.warning;
      case 'poor':
        return AdminColors.error;
      default:
        return AdminColors.textDisabled;
    }
  }
}

// ─────────────────────────────────────────────────────────────
//  Add / Edit Dialog
// ─────────────────────────────────────────────────────────────
class DiskFormDialog extends StatefulWidget {
  final DiskModel? existing;
  final Future<void> Function(DiskModel) onSave;

  const DiskFormDialog({super.key, this.existing, required this.onSave});

  @override
  State<DiskFormDialog> createState() => _DiskFormDialogState();
}

class _DiskFormDialogState extends State<DiskFormDialog> {
  final _formKey = GlobalKey<FormState>();
  bool _saving = false;

  late TextEditingController _arabicName;
  late TextEditingController _englishName;
  late TextEditingController _maxSize;
  late TextEditingController _realSize;
  late TextEditingController _image;
  late TextEditingController _price;
  late TextEditingController _description;
  String _status = 'new';
  String _condition = 'good';

  static const _statuses = ['new', 'used', 'old'];
  static const _conditions = ['good', 'fair', 'poor'];

  @override
  void initState() {
    super.initState();
    final d = widget.existing;
    _arabicName = TextEditingController(text: d?.arabicName ?? '');
    _englishName = TextEditingController(text: d?.englishName ?? '');
    _maxSize = TextEditingController(text: d != null ? '${d.maximumSize}' : '');
    _realSize = TextEditingController(text: d != null ? '${d.realSize}' : '');
    _image = TextEditingController(text: d?.image ?? '');
    _price = TextEditingController(text: d != null ? '${d.price}' : '');
    _description = TextEditingController(text: d?.description ?? '');
    _status = d?.status ?? 'new';
    _condition = d?.condition ?? 'good';
  }

  @override
  void dispose() {
    _arabicName.dispose();
    _englishName.dispose();
    _maxSize.dispose();
    _realSize.dispose();
    _image.dispose();
    _price.dispose();
    _description.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _saving = true);
    try {
      final disk = DiskModel(
        id: widget.existing?.id ?? 0,
        arabicName: _arabicName.text.trim(),
        englishName: _englishName.text.trim(),
        maximumSize: double.tryParse(_maxSize.text.trim()) ?? 0,
        realSize: double.tryParse(_realSize.text.trim()) ?? 0,
        image: _image.text.trim(),
        price: double.tryParse(_price.text.trim()) ?? 0.0,
        description: _description.text.trim(),
        status: _status,
        condition: _condition,
      );
      await widget.onSave(disk);
      if (mounted) context.pop();
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('common.error'.tr(args: [e.toString()])),
            backgroundColor: AdminColors.error,
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isEdit = widget.existing != null;
    return Dialog(
      backgroundColor: AdminColors.surfaceRaised,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Container(
        constraints: const BoxConstraints(maxWidth: 520, maxHeight: 700),
        child: Column(
          children: [
            // Header
            Container(
              padding: const EdgeInsets.fromLTRB(20, 16, 12, 16),
              decoration: const BoxDecoration(
                color: AdminColors.surface,
                borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
              ),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: AdminColors.primary.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: const Icon(
                      Icons.disc_full_rounded,
                      color: AdminColors.primary,
                      size: 18,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Text(
                    isEdit ? 'admin.edit_disk'.tr() : 'admin.add_new_disk'.tr(),
                    style: const TextStyle(
                      color: AdminColors.textPrimary,
                      fontFamily: 'Bebas Neue',
                      fontSize: 20,
                      letterSpacing: 1.5,
                    ),
                  ),
                  const Spacer(),
                  IconButton(
                    onPressed: () => context.pop(),
                    icon: const Icon(
                      Icons.close,
                      color: AdminColors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),

            // Form
            Expanded(
              child: Form(
                key: _formKey,
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    children: [
                      _row([
                        _field(_englishName, 'admin.english_name'.tr(), required: true),
                        _field(_arabicName, 'admin.arabic_name'.tr(), required: true),
                      ]),
                      const SizedBox(height: 14),
                      _row([
                        _field(
                          _maxSize,
                          'admin.max_size'.tr(),
                          numeric: true,
                          required: true,
                        ),
                        _field(
                          _realSize,
                          'admin.real_size'.tr(),
                          numeric: true,
                          required: true,
                        ),
                      ]),
                      const SizedBox(height: 14),
                      _row([
                        _field(
                          _price,
                          'admin.price'.tr(),
                          numeric: true,
                          required: true,
                        ),
                        _dropdownField(
                          'admin.status'.tr(),
                          _status,
                          _statuses,
                          (v) => setState(() => _status = v!),
                        ),
                      ]),
                      const SizedBox(height: 14),
                      _dropdownField(
                        'admin.condition'.tr(),
                        _condition,
                        _conditions,
                        (v) => setState(() => _condition = v!),
                      ),
                      const SizedBox(height: 14),
                      _field(_image, 'admin.image_url'.tr()),
                      if (_image.text.isNotEmpty) ...[
                        const SizedBox(height: 10),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(8),
                          child: Image.network(
                            _image.text,
                            height: 120,
                            width: double.infinity,
                            fit: BoxFit.cover,
                            errorBuilder: (_, __, ___) => Container(
                              height: 80,
                              color: AdminColors.surface,
                              child: const Center(
                                child: Icon(
                                  Icons.broken_image,
                                  color: AdminColors.textDisabled,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                      const SizedBox(height: 14),
                      _field(_description, 'admin.description'.tr(), maxLines: 3),
                    ],
                  ),
                ),
              ),
            ),

            // Footer
            Container(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 16),
              decoration: const BoxDecoration(
                color: AdminColors.surface,
                borderRadius: BorderRadius.vertical(
                  bottom: Radius.circular(16),
                ),
              ),
              child: SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _saving ? null : _submit,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AdminColors.primary,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                    elevation: 0,
                  ),
                  child: _saving
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : Text(
                          isEdit ? 'admin.save_changes'.tr() : 'admin.add_disk'.tr(),
                          style: const TextStyle(
                            fontFamily: 'Bebas Neue',
                            fontSize: 16,
                            letterSpacing: 1.5,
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

  Widget _row(List<Widget> children) {
    return Row(
      children: children
          .map(
            (w) => Expanded(
              child: Padding(
                padding: EdgeInsets.only(left: children.indexOf(w) > 0 ? 8 : 0),
                child: w,
              ),
            ),
          )
          .toList(),
    );
  }

  Widget _field(
    TextEditingController ctrl,
    String label, {
    bool required = false,
    bool numeric = false,
    int maxLines = 1,
  }) {
    return TextFormField(
      controller: ctrl,
      maxLines: maxLines,
      keyboardType: numeric ? TextInputType.number : TextInputType.text,
      onChanged: (_) => setState(() {}),
      style: const TextStyle(color: AdminColors.textPrimary, fontSize: 13),
      decoration: InputDecoration(
        labelText: label,
        labelStyle: const TextStyle(
          color: AdminColors.textSecondary,
          fontSize: 12,
        ),
        filled: true,
        fillColor: AdminColors.surface,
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
          borderSide: const BorderSide(color: AdminColors.primary, width: 2),
        ),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 12,
          vertical: 12,
        ),
      ),
      validator: required
          ? (v) => (v == null || v.trim().isEmpty) ? 'Required' : null
          : null,
    );
  }

  Widget _dropdownField(
    String label,
    String value,
    List<String> options,
    ValueChanged<String?> onChanged,
  ) {
    return DropdownButtonFormField<String>(
      initialValue: value,
      onChanged: onChanged,
      dropdownColor: AdminColors.surfaceRaised,
      style: const TextStyle(color: AdminColors.textPrimary, fontSize: 13),
      decoration: InputDecoration(
        labelText: label,
        labelStyle: const TextStyle(
          color: AdminColors.textSecondary,
          fontSize: 12,
        ),
        filled: true,
        fillColor: AdminColors.surface,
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
          borderSide: const BorderSide(color: AdminColors.primary, width: 2),
        ),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 12,
          vertical: 12,
        ),
      ),
      items: options
          .map(
            (o) => DropdownMenuItem(
              value: o,
              child: Text(
                o,
                style: const TextStyle(color: AdminColors.textPrimary),
              ),
            ),
          )
          .toList(),
    );
  }
}
