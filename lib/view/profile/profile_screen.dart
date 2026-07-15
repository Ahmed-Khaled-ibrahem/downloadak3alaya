import 'package:downloadak3alaya/app/helpers/validators.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../app/helpers/error_widget.dart';
import '../../app/helpers/loading_widget.dart';
import '../../providers/profile/profile_provider.dart';
import '../../model/profile_model.dart';
import '../../service/profile_Service.dart';

class ProfileScreen extends ConsumerStatefulWidget {
  const ProfileScreen({super.key});
  @override
  ConsumerState<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends ConsumerState<ProfileScreen> {
  bool _isEditing = false;
  TextEditingController _nameController = TextEditingController();
  TextEditingController _phoneController = TextEditingController();
  final _formKey = GlobalKey<FormState>();

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    super.dispose();
  }

  void _initControllers(ProfileModel profile) {
    _nameController = TextEditingController(text: profile.name);
    _phoneController = TextEditingController(text: profile.phone);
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

  void _saveProfile() async {
    if (!_formKey.currentState!.validate()) return;

    await ProfileService().updateProfile(
      name: _nameController.text,
      phone: _phoneController.text,
      id: Supabase.instance.client.auth.currentUser!.id,
    );

    ref.refresh(myProfileProvider);

    setState(() {
      _isEditing = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final profileAsync = ref.watch(myProfileProvider);
    final isArabic = context.locale.languageCode == 'ar';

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
                color: Colors.white,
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
                          LoadingIcon(),
                          const SizedBox(height: 16),
                          TextButton(
                            onPressed: () {
                              Supabase.instance.client.auth.signOut();
                              context.pop();
                            },
                            child: Text('auth.logout'.tr()),
                          ),
                        ],
                      ),
                    ),
                    error: (error, stack) =>
                        ErrorIcon(),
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
                prefixIcon: Icon(Icons.person),
                border: OutlineInputBorder(),
              ),
              validator: validateName,
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _phoneController,
              decoration: InputDecoration(
                labelText: 'auth.phone'.tr(),
                prefixIcon: Icon(Icons.phone),
                border: OutlineInputBorder(),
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
        _buildInfoTile(Icons.phone, 'auth.phone'.tr(), profile.phone ?? "-------"),
      ],
    );
  }

  Widget _buildInfoTile(IconData icon, String label, String value) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.grey[100],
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
            onPressed: () {
              Supabase.instance.client.auth.signOut();
              context.pop();
            },
            child: Text('auth.logout'.tr()),
          ),
        ),
      ],
    );
  }
}
