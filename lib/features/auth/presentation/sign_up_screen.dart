import 'package:downloadak3alaya/core/errors/app_exception.dart';
import 'package:downloadak3alaya/core/formatters/validators.dart';
import 'package:downloadak3alaya/core/widgets/loading_icon.dart';
import 'package:downloadak3alaya/core/widgets/run_action.dart';
import 'package:downloadak3alaya/features/auth/data/auth_repository.dart';
import 'package:downloadak3alaya/features/profile/domain/profile_model.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

class SignUpScreen extends ConsumerStatefulWidget {
  const SignUpScreen({
    super.key,
    required this.onLoginClicked,
    required this.onSignUpClicked,
  });

  final VoidCallback onLoginClicked;
  final Function(ProfileModel) onSignUpClicked;

  @override
  ConsumerState<SignUpScreen> createState() => _SignUpScreenState();
}

class _SignUpScreenState extends ConsumerState<SignUpScreen> {
  final _nameCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _phoneCtrl = TextEditingController();
  final _passwordCtrl = TextEditingController();
  final _passwordConfirmCtrl = TextEditingController();
  bool _loading = false;
  String? _error;

  final _formKey = GlobalKey<FormState>();
  @override
  void dispose() {
    _nameCtrl.dispose();
    _emailCtrl.dispose();
    _phoneCtrl.dispose();
    _passwordCtrl.dispose();
    _passwordConfirmCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() {
      _loading = true;
      _error = null;
    });

    try {
      await ref
          .read(authRepositoryProvider)
          .signUp(
            email: _emailCtrl.text.trim(),
            password: _passwordCtrl.text.trim(),
          );
      if (!mounted) return;

      widget.onSignUpClicked(
        ProfileModel(
          id: '',
          name: _nameCtrl.text.trim(),
          email: _emailCtrl.text.trim(),
          phone: _phoneCtrl.text.trim(),
          role: UserRole.user,
        ),
      );
    } on AppException catch (e) {
      if (mounted) setState(() => _error = errorMessage(e));
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 400),
          child: Padding(
            padding: const EdgeInsets.all(32),
            child: Form(
              key: _formKey,
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      'auth.create_account'.tr(),
                      style: const TextStyle(
                        fontSize: 26,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'auth.check_email'.tr(),
                      style: const TextStyle(color: Colors.grey),
                    ),
                    const SizedBox(height: 32),

                    TextFormField(
                      controller: _nameCtrl,
                      keyboardType: TextInputType.name,
                      decoration: InputDecoration(
                        labelText: 'auth.name'.tr(),
                        border: const OutlineInputBorder(),
                      ),
                      validator: validateName,
                    ),
                    const SizedBox(height: 16),

                    TextFormField(
                      controller: _emailCtrl,
                      keyboardType: TextInputType.emailAddress,
                      decoration: InputDecoration(
                        labelText: 'auth.email'.tr(),
                        border: const OutlineInputBorder(),
                      ),
                      validator: validateEmail,
                    ),
                    const SizedBox(height: 16),

                    TextFormField(
                      controller: _phoneCtrl,
                      keyboardType: TextInputType.phone,
                      decoration: InputDecoration(
                        labelText: 'auth.phone'.tr(),
                        border: const OutlineInputBorder(),
                      ),
                      validator: validateEgyptianPhone,
                    ),
                    const SizedBox(height: 16),

                    TextFormField(
                      controller: _passwordCtrl,
                      obscureText: true,
                      decoration: InputDecoration(
                        labelText: 'auth.password'.tr(),
                        border: const OutlineInputBorder(),
                      ),
                      validator: validatePassword,
                    ),

                    const SizedBox(height: 16),

                    TextFormField(
                      controller: _passwordConfirmCtrl,
                      obscureText: true,
                      decoration: InputDecoration(
                        labelText: 'auth.confirm_password'.tr(),
                        border: const OutlineInputBorder(),
                      ),
                      validator: (val) =>
                          validateConfirmPassword(val, _passwordCtrl.text),
                    ),
                    const SizedBox(height: 8),

                    if (_error != null)
                      Text(_error!, style: const TextStyle(color: Colors.red)),

                    const SizedBox(height: 16),

                    ElevatedButton(
                      onPressed: _loading ? null : _submit,
                      child: _loading
                          ? const LoadingIcon()
                          : Text('auth.create_account'.tr()),
                    ),

                    const SizedBox(height: 25),
                    Text('auth.have_account'.tr()),
                    TextButton(
                      onPressed: () {
                        widget.onLoginClicked();
                      },
                      child: Text('auth.login'.tr()),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
