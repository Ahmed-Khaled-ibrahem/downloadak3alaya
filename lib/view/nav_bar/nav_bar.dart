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
      child: Row(
        children: [
          // Logo & Name
          Row(
            children: [
              const Icon(Icons.movie_filter, color: Colors.red, size: 32),
              const SizedBox(width: 8),
              Text("downlodak3alaya", style: theme.textTheme.displayLarge),
            ],
          ),
          if (!onlyLogo) Expanded(
            child: Row(
              children: [
                const Spacer(),
                ElevatedButton(
                  onPressed: () {
                    // AppToast.success("Successfully Account Created");
                    context.goNamed('admin');
                  },
                  child: Text("Admin"),
                ),
                // Favourites Button
                if (currentUser != null)
                  IconButton(
                    onPressed: () {
                      context.goNamed('favourites');
                    },
                    icon: const Icon(Icons.favorite_outline, color: Colors.white),
                    tooltip: "My Favourites",
                  ),
                const SizedBox(width: 8),
                _buildProfileCard(context, isMobile, currentUser),
              ],
            ),
          ),
        ],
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
              child: Icon(
                currentUser != null ? Icons.person : Icons.person_outline,
                size: 16,
                color: Colors.white,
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
