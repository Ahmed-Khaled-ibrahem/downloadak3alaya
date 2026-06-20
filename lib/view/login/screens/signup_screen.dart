import 'package:downloadak3alaya/model/profile_model.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../../app/helpers/loading_widget.dart';
import '../../../app/helpers/validators.dart';
import '../../../service/auth_service.dart';

class SignUpScreen extends StatefulWidget {
  const SignUpScreen({
    super.key,
    required this.onLoginClicked,
    required this.onSignUpClicked,
  });

  final VoidCallback onLoginClicked;
  final Function(ProfileModel) onSignUpClicked;

  @override
  State<SignUpScreen> createState() => _SignUpScreenState();
}

class _SignUpScreenState extends State<SignUpScreen> {
  final _nameCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _phoneCtrl = TextEditingController();
  final _passwordCtrl = TextEditingController();
  final _passwordConfirmCtrl = TextEditingController();
  bool _loading = false;
  String? _error;

  final _formKey = GlobalKey<FormState>();
  final _auth = AuthService();

  @override
  void dispose() {
    _emailCtrl.dispose();
    _passwordCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() {
      _loading = true;
      _error = null;
    });

    try {
      final res = await _auth.signUp(
        email: _emailCtrl.text.trim(),
        password: _passwordCtrl.text.trim(),
      );
      if (!mounted) return;

      if (res.user == null) {
        setState(() => _error = 'auth.email_already_exists'.tr());
        return;
      }

      setState(() {
        widget.onSignUpClicked(
          ProfileModel(
            id: '',
            name: _nameCtrl.text.trim(),
            email: _emailCtrl.text.trim(),
            phone: _phoneCtrl.text.trim(),
            role: UserRole.user,
          ),
        );
      });
    } catch (e) {
      if (kDebugMode) {
        print(e);
      }
      if (e is AuthException) {
        setState(() => _error = e.message);
      } else {
        setState(() => _error = 'auth.something_wrong'.tr());
      }
    } finally {
      setState(() => _loading = false);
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
                      style: TextStyle(fontSize: 26, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'auth.check_email'.tr(),
                      style: TextStyle(color: Colors.grey),
                    ),
                    const SizedBox(height: 32),
                
                    TextFormField(
                      controller: _nameCtrl,
                      keyboardType: TextInputType.name,
                      decoration: InputDecoration(
                        labelText: 'auth.name'.tr(),
                        border: OutlineInputBorder(),
                      ),
                      validator: validateName,
                    ),
                    const SizedBox(height: 16),
                
                    TextFormField(
                      controller: _emailCtrl,
                      keyboardType: TextInputType.emailAddress,
                      decoration: InputDecoration(
                        labelText: 'auth.email'.tr(),
                        border: OutlineInputBorder(),
                      ),
                      validator: validateEmail,
                    ),
                    const SizedBox(height: 16),
                
                    TextFormField(
                      controller: _phoneCtrl,
                      keyboardType: TextInputType.phone,
                      decoration: InputDecoration(
                        labelText: 'auth.phone'.tr(),
                        border: OutlineInputBorder(),
                      ),
                      validator: validateEgyptianPhone,
                    ),
                    const SizedBox(height: 16),
                
                    TextFormField(
                      controller: _passwordCtrl,
                      obscureText: true,
                      decoration: InputDecoration(
                        labelText: 'auth.password'.tr(),
                        border: OutlineInputBorder(),
                      ),
                      validator: validatePassword,
                    ),
                
                    const SizedBox(height: 16),
                
                    TextFormField(
                      controller: _passwordConfirmCtrl,
                      obscureText: true,
                      decoration: InputDecoration(
                        labelText: 'auth.confirm_password'.tr(),
                        border: OutlineInputBorder(),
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
                          ? LoadingIcon()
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
