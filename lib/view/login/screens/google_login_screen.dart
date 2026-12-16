import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../../app/env.dart';
import '../../../app/helpers/app_toast.dart';
import '../../../app/helpers/loading_widget.dart';

class GoogleLoginScreen extends StatefulWidget {
  const GoogleLoginScreen({super.key, required this.onEmailLoginTab});

  final VoidCallback onEmailLoginTab;

  @override
  State<GoogleLoginScreen> createState() => _GoogleLoginScreenState();
}

class _GoogleLoginScreenState extends State<GoogleLoginScreen> {
  bool isLoading = false;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      crossAxisAlignment: CrossAxisAlignment.center,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text('auth.quick_login'.tr()),
        const SizedBox(height: 16),
        GoogleLoginButton(
          onPressed: () async {
            setState(() {
              isLoading = true;
            });
            await Supabase.instance.client.auth
                .signInWithOAuth(
                  OAuthProvider.google,
                  redirectTo: 'http://localhost:64975',
                  // In production, use your actual domain e.g. 'https://myapp.com'
                )
                .then((value) {
                  setState(() {
                    isLoading = false;
                  });
                })
                .catchError((e, s) {
                  AppToast.error('auth.failed_to_login'.tr());
                });
          },
        ),
        if (kDebugMode && Env.debugLoginEmail.isNotEmpty)
          GoogleLoginButton(
            onPressed: () async {
              Supabase.instance.client.auth.signInWithPassword(
                email: Env.debugLoginEmail,
                password: Env.debugLoginPassword,
              );
            },
          ),
        const SizedBox(height: 16),
        Text('auth.or'.tr()),
        const SizedBox(height: 16),
        TextButton(
          onPressed: () {
            widget.onEmailLoginTab.call();
          },
          child: Text('auth.login_with_email'.tr()),
        ),
      ],
    );
  }
}

class GoogleLoginButton extends StatelessWidget {
  final VoidCallback? onPressed;
  final bool isLoading;

  const GoogleLoginButton({super.key, this.onPressed, this.isLoading = false});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: 52,
      child: ElevatedButton(
        onPressed: isLoading ? null : onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.white,
          foregroundColor: Colors.grey[800],
          elevation: 1,
          shadowColor: Colors.grey.withValues(alpha: 0.3),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(4),
            side: BorderSide(color: Colors.grey[300]!),
          ),
        ),
        child: isLoading
            ? LoadingIcon()
            : Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  // Google G Logo
                  SizedBox(
                    height: 20,
                    width: 20,
                    child: Image.network(
                      'https://www.gstatic.com/firebasejs/ui/2.0.0/images/auth/google.svg',
                      errorBuilder: (context, error, stackTrace) {
                        return const Text(
                          'G',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: Colors.red,
                          ),
                        );
                      },
                    ),
                  ),
                  const SizedBox(width: 12),
                  // Text
                  Text(
                    'auth.sign_in_with_google'.tr(),
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w500,
                      letterSpacing: 0.3,
                    ),
                  ),
                ],
              ),
      ),
    );
  }
}
