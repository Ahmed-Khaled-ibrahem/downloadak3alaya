import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../login/login_dialog.dart';
import '../profile/profile_screen.dart';

class NavBar extends ConsumerWidget {
  const NavBar({super.key, required this.onlyLogo});

  final bool onlyLogo;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final bool isMobile = MediaQuery.of(context).size.width < 700;
    final theme = Theme.of(context);

    return StreamBuilder<AuthState>(
      stream: Supabase.instance.client.auth.onAuthStateChange,
      builder: (context, snapshot) {
        final User? currentUser = Supabase.instance.client.auth.currentUser;
        return _buildNavBar(context, isMobile, theme, currentUser);
      },
    );
  }

  Widget _buildNavBar(
    BuildContext context,
    bool isMobile,
    ThemeData theme,
    User? currentUser,
  ) {
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: isMobile ? 16 : 64,
        vertical: 16,
      ),
      child: SizedBox(
        width: MediaQuery.of(context).size.width,
        child: Row(
          mainAxisSize: MainAxisSize.max,
          crossAxisAlignment: CrossAxisAlignment.center,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            // Logo & Name
            Expanded(
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: [
                    InkWell(
                      onTap: () => context.goNamed('home'),
                      child: Image.asset(
                        'assets/images/logo.png',
                        width: 50,
                        height: 50,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      isMobile ? "" : "DOWNLOADAK 3ALAYA",
                      style: TextStyle(
                        fontSize: isMobile ? 14 : 30,
                        fontWeight: FontWeight.w900,
                        overflow: TextOverflow.ellipsis,
                        color: Colors.black,
                        letterSpacing: 0.2,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            if (!onlyLogo)
              Row(
                children: [
                  // Favourites Button
                  if (currentUser != null)
                    IconButton(
                      onPressed: () {
                        context.goNamed('favourites');
                      },
                      icon: const Icon(Icons.favorite_outline),
                      tooltip: "My Favourites",
                    ),
                  const SizedBox(width: 8),
                  _buildProfileCard(context, isMobile, currentUser),
                ],
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildProfileCard(
    BuildContext context,
    bool isMobile,
    User? currentUser,
  ) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.1),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.white24),
      ),
      child: InkWell(
        onTap: () {
          showGeneralDialog(
            context: context,
            barrierDismissible: true,
            barrierLabel: '',
            pageBuilder: (_, __, ___) {
              if (currentUser != null) {
                return ProfileScreen();
              }
              return LoginDialog();
            },
          );
        },
        child: Row(
          children: [
            CircleAvatar(
              radius: 14,
              backgroundColor: currentUser != null
                  ? Colors.redAccent
                  : Colors.grey[800],
              child: Tooltip(
                message: currentUser != null
                    ? "Hi, ${currentUser.email?.split('@').first}"
                    : "Login / Sign Up",
                child: Icon(
                  currentUser != null ? Icons.person : Icons.person_outline,
                  size: 16,
                  color: Colors.white,
                ),
              ),
            ),
            if (!isMobile) ...[
              const SizedBox(width: 8),
              Text(
                currentUser != null
                    ? "Hi, ${currentUser.email?.split('@').first}"
                    : "Login / Sign Up",
                style: theme.textTheme.bodyLarge,
              ),
            ],
          ],
        ),
      ),
    );
  }
}
