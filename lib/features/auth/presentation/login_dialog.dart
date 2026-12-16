import 'package:downloadak3alaya/core/formatters/locale_extension.dart';
import 'package:downloadak3alaya/features/auth/presentation/google_login_screen.dart';
import 'package:downloadak3alaya/features/auth/presentation/otp_screen.dart';
import 'package:downloadak3alaya/features/auth/presentation/sign_in_screen.dart';
import 'package:downloadak3alaya/features/auth/presentation/sign_up_screen.dart';
import 'package:downloadak3alaya/features/profile/domain/profile_model.dart';
import 'package:material_ui/material_ui.dart';

class LoginDialog extends StatefulWidget {
  const LoginDialog({super.key});

  @override
  State<LoginDialog> createState() => _LoginDialogState();
}

class _LoginDialogState extends State<LoginDialog> {
  int selectedTab = 0;
  ProfileModel? profile;

  @override
  Widget build(BuildContext context) {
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
                  if (selectedTab == 0) {
                    return GoogleLoginScreen(
                      onEmailLoginTab: () {
                        setState(() {
                          selectedTab = 1;
                        });
                      },
                    );
                  } else if (selectedTab == 1) {
                    return SignInScreen(
                      onSignUpClicked: () {
                        setState(() {
                          selectedTab = 2;
                        });
                      },
                    );
                  } else if (selectedTab == 2) {
                    return SignUpScreen(
                      onLoginClicked: () {
                        setState(() {
                          selectedTab = 1;
                        });
                      },
                      onSignUpClicked: (val) {
                        profile = val;
                        if (profile == null) {
                          return;
                        }
                        setState(() {
                          selectedTab = 3;
                        });
                      },
                    );
                  } else if (selectedTab == 3) {
                    return OtpScreen(profile: profile!);
                  }
                  return const Text('');
                },
              ),
            ),
          ),
        ),
      ),
    );
  }
}
