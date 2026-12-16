import 'package:downloadak3alaya/core/formatters/locale_extension.dart';
import 'package:downloadak3alaya/core/formatters/validators.dart';
import 'package:downloadak3alaya/core/widgets/error_icon.dart';
import 'package:downloadak3alaya/core/widgets/loading_icon.dart';
import 'package:downloadak3alaya/core/widgets/run_action.dart';
import 'package:downloadak3alaya/features/auth/data/auth_repository.dart';
import 'package:downloadak3alaya/features/profile/domain/profile_model.dart';
import 'package:downloadak3alaya/features/profile/presentation/providers/profile_provider.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

class ProfileDialog extends ConsumerStatefulWidget {
  const ProfileDialog({super.key});
  @override
  ConsumerState<ProfileDialog> createState() => _ProfileDialogState();
}

class _ProfileDialogState extends ConsumerState<ProfileDialog> {
  bool _isEditing = false;
  final _nameController = TextEditingController();
  final _phoneController = TextEditingController();
  final _formKey = GlobalKey<FormState>();

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    super.dispose();
  }

  void _initControllers(ProfileModel profile) {
    _nameController.text = profile.name ?? '';
    _phoneController.text = profile.phone ?? '';
  }

  void _toggleEdit(ProfileModel profile) {
    setState(() {
      if (!_isEditing) {
        _initControllers(profile);
      }
      _isEditing = !_isEditing;
    });
  }

  void _cancelEdit() {
    setState(() {
      _isEditing = false;
    });
  }

  Future<void> _saveProfile() async {
    if (!_formKey.currentState!.validate()) return;
    final saved = await runAction(
      () => ref
          .read(myProfileProvider.notifier)
          .save(name: _nameController.text, phone: _phoneController.text),
    );
    if (saved && mounted) setState(() => _isEditing = false);
  }

  void _signOut() {
    runAction(ref.read(authRepositoryProvider).signOut);
    context.pop();
  }

  @override
  Widget build(BuildContext context) {
    final profileAsync = ref.watch(myProfileProvider);
    final isArabic = context.isArabic;

    return Padding(
      padding: const EdgeInsets.all(30),
      child: Align(
        alignment: isArabic ? Alignment.topLeft : Alignment.topRight,
        child: ClipRRect(
          borderRadius: BorderRadius.circular(15),
          child: Material(
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 300),
              width: 320,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(15),
              ),
              child: Builder(
                builder: (context) {
                  return profileAsync.when(
                    data: (profile) {
                      if (profile == null) {
                        return Center(child: Text('nav.no_profile'.tr()));
                      }
                      return _buildContent(profile);
                    },
                    loading: () => Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const LoadingIcon(),
                          const SizedBox(height: 16),
                          TextButton(
                            onPressed: _signOut,
                            child: Text('auth.logout'.tr()),
                          ),
                        ],
                      ),
                    ),
                    error: (error, stack) => const ErrorIcon(),
                  );
                },
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildContent(ProfileModel profile) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        children: [
          _buildAvatar(profile),
          const SizedBox(height: 32),
          _buildFields(profile),
          const SizedBox(height: 32),
          _buildActionButtons(profile),
        ],
      ),
    );
  }

  Widget _buildAvatar(ProfileModel profile) {
    return CircleAvatar(
      radius: 60,
      backgroundColor: Theme.of(context).primaryColor,
      child: Image.asset('assets/images/profile.png'),
    );
  }

  Widget _buildFields(ProfileModel profile) {
    if (_isEditing) {
      return Form(
        key: _formKey,
        child: Column(
          children: [
            TextFormField(
              controller: _nameController,
              decoration: InputDecoration(
                labelText: 'auth.name'.tr(),
                prefixIcon: const Icon(Icons.person),
                border: const OutlineInputBorder(),
              ),
              validator: validateName,
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _phoneController,
              decoration: InputDecoration(
                labelText: 'auth.phone'.tr(),
                prefixIcon: const Icon(Icons.phone),
                border: const OutlineInputBorder(),
              ),
              validator: validateEgyptianPhone,
            ),
          ],
        ),
      );
    }

    return Column(
      children: [
        _buildInfoTile(Icons.person, 'auth.name'.tr(), profile.name ?? "USER"),
        const SizedBox(height: 16),
        _buildInfoTile(Icons.email, 'auth.email'.tr(), profile.email),
        const SizedBox(height: 16),
        _buildInfoTile(
          Icons.phone,
          'auth.phone'.tr(),
          profile.phone ?? "-------",
        ),
      ],
    );
  }

  Widget _buildInfoTile(IconData icon, String label, String value) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.grey.withValues(alpha: 0.2),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Icon(icon, color: Theme.of(context).primaryColor),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: TextStyle(fontSize: 12, color: Colors.grey[600]),
                ),
                Text(
                  value,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActionButtons(ProfileModel profile) {
    if (_isEditing) {
      return Row(
        children: [
          Expanded(
            child: OutlinedButton.icon(
              onPressed: _cancelEdit,
              icon: const Icon(Icons.cancel),
              label: Text('nav.cancel'.tr()),
              style: OutlinedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 16),
              ),
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: ElevatedButton.icon(
              onPressed: _saveProfile,
              icon: const Icon(Icons.save),
              label: Text('nav.save'.tr()),
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 16),
              ),
            ),
          ),
        ],
      );
    }

    return Column(
      children: [
        SizedBox(
          width: double.infinity,
          child: OutlinedButton.icon(
            onPressed: () => _toggleEdit(profile),
            icon: const Icon(Icons.edit),
            label: Text('nav.edit_profile'.tr()),
          ),
        ),
        const SizedBox(height: 16),
        SizedBox(
          width: double.infinity,
          child: OutlinedButton.icon(
            onPressed: () {
              context.pop();
              context.goNamed('orders');
            },
            icon: const Icon(Icons.history),
            label: Text('nav.orders_history'.tr()),
          ),
        ),
        const SizedBox(height: 16),
        SizedBox(
          width: double.infinity,
          child: ElevatedButton(
            onPressed: _signOut,
            child: Text('auth.logout'.tr()),
          ),
        ),
      ],
    );
  }
}
