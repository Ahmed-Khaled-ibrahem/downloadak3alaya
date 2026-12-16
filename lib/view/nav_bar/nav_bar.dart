import 'package:easy_localization/easy_localization.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../app/theme/theme_provider.dart';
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
        return _buildNavBar(context, isMobile, theme, currentUser, ref);
      },
    );
  }

  Widget _buildNavBar(
    BuildContext context,
    bool isMobile,
    ThemeData theme,
    User? currentUser,
    WidgetRef ref,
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
              child: InkWell(
                onTap: () => context.goNamed('home'),
                child: Row(
                  children: [
                    Image.asset(
                      'assets/images/logo.png',
                      width: 50,
                      height: 50,
                    ),
                    const SizedBox(width: 8),
                    Text(
                      isMobile ? "" : 'app.title'.tr(),
                      style: GoogleFonts.zain(
                        fontSize: isMobile ? 14 : 30,
                        fontWeight: FontWeight.w800,
                        color: theme.colorScheme.onSurface,
                        letterSpacing: 0.5,
                        height: 0,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            Row(
              children: [
                // Language Toggle
                _buildLanguageToggle(context),
                const SizedBox(width: 8),
                // Theme Toggle
                _buildThemeToggle(context, ref),
                const SizedBox(width: 8),
                if (!onlyLogo) ...[
                  // Favourites Button
                  if (currentUser != null)
                    IconButton(
                      onPressed: () {
                        context.goNamed('favourites');
                      },
                      icon: const Icon(Icons.favorite_outline),
                      tooltip: 'nav.my_favourites'.tr(),
                    ),
                  const SizedBox(width: 8),
                  _buildProfileCard(context, isMobile, currentUser),
                ],
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLanguageToggle(BuildContext context) {
    final bool isArabic = context.locale.languageCode == 'ar';
    final theme = Theme.of(context);
    return TextButton(
      onPressed: () async {
        if (isArabic) {
           context.setLocale(const Locale('en'));
        } else {
           context.setLocale(const Locale('ar'));
        }
        context.go('/');
      },
      style: TextButton.styleFrom(
        foregroundColor: theme.colorScheme.onSurface,
        backgroundColor: theme.colorScheme.surface.withValues(alpha: 0.1),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: BorderSide(color: theme.colorScheme.outline.withValues(alpha: 0.3)),
        ),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      ),
      child: Text(
        isArabic ? 'English' : 'العربية',
        style: const TextStyle(
          fontWeight: FontWeight.bold,
          fontSize: 14,
        ),
      ),
    );
  }

  Widget _buildThemeToggle(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final themeMode = ref.watch(themeModeProvider);
    final isDark = themeMode == ThemeMode.dark ||
        (themeMode == ThemeMode.system &&
            MediaQuery.of(context).platformBrightness == Brightness.dark);
    
    return IconButton(
      onPressed: () {
        final newMode = isDark ? ThemeMode.light : ThemeMode.dark;
        ref.read(themeModeProvider.notifier).setThemeMode(newMode);
      },
      icon: Icon(isDark ? Icons.light_mode : Icons.dark_mode),
      tooltip: isDark ? 'Light Mode' : 'Dark Mode',
      style: IconButton.styleFrom(
        foregroundColor: theme.colorScheme.onSurface,
        backgroundColor: theme.colorScheme.surface.withValues(alpha: 0.1),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: BorderSide(color: theme.colorScheme.outline.withValues(alpha: 0.3)),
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
        color: theme.colorScheme.surface.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: theme.colorScheme.outline.withValues(alpha: 0.3)),
      ),
      child: InkWell(
        onTap: () {
          showGeneralDialog(
            context: context,
            barrierDismissible: true,
            barrierLabel: '',
            pageBuilder: (_, _, _) {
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
                    ? 'nav.hi_user'.tr(args: [currentUser.email?.split('@').first ?? ''])
                    : 'nav.login_signup'.tr(),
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
                    ? 'nav.hi_user'.tr(args: [currentUser.email?.split('@').first ?? ''])
                    : 'nav.login_signup'.tr(),
                style: theme.textTheme.bodyLarge,
              ),
            ],
          ],
        ),
      ),
    );
  }
}
