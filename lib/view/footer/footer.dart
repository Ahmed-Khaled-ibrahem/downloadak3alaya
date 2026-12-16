import 'package:easy_localization/easy_localization.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/svg.dart';
import 'package:go_router/go_router.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../const/items_categories.dart';
import '../../const/items_subcategories.dart';
import '../../model/profile_model.dart';
import '../../providers/items/filter_provider.dart';
import '../../providers/profile/profile_provider.dart';

class WebsiteFooter extends ConsumerWidget {
  const WebsiteFooter({super.key});

  void _navigateToFind(
    WidgetRef ref,
    BuildContext context, {
    String? category,
    String? subCategory,
  }) {
    ref.read(itemFilterProvider.notifier).reset();
    if (category != null) {
      ref.read(itemFilterProvider.notifier).setCategory(category);
    }
    if (subCategory != null) {
      ref.read(itemFilterProvider.notifier).setSubCategory(subCategory);
    }
    final filter = ref.read(itemFilterProvider);
    final queryParams = filter.toQueryParams();
    context.goNamed('find', queryParameters: queryParams);
  }

  // Data definitions - extracted to avoid duplication
  List<_FooterLink> _getContactLinks() => [
    _FooterLink(
      label: 'footer.phone'.tr(args: ['+201200969010']),
      icon: Icons.chat_bubble_outline,
    ),
    _FooterLink(
      label: 'footer.email'.tr(args: ['info@downloadak3alaya.com']),
      icon: Icons.email_outlined,
    ),
    _FooterLink(
      label: 'footer.address'.tr(args: ['Bab-Sharqy Alexandria - Egypt']),
      icon: Icons.location_on_outlined,
    ),
  ];

  List<_FooterLink> _getInfoLinks(BuildContext context, ProfileModel? profile) {
    final links = [
      _FooterLink(
        label: 'footer.privacy_policy'.tr(),
        onTap: () => context.go('/privacy'),
      ),
      _FooterLink(
        label: 'footer.terms_of_service'.tr(),
        onTap: () => context.go('/terms'),
      ),
      _FooterLink(label: 'footer.faq'.tr(), onTap: () => context.go('/faq')),
    ];
    return links;
  }

  Widget _buildSocialMediaIcons() {
    return Wrap(
      spacing: 12,
      runSpacing: 12,
      children: [
        IconButton(
          onPressed: () {
            launchUrl(Uri.parse('https://www.facebook.com/share/1DgtDP1vx7'));
          },
          icon: SvgPicture.asset('assets/svg/facebook.svg', width: 30),
        ),
        IconButton(
          onPressed: () {
            launchUrl(Uri.parse('https://wa.me/201200969010'));
          },
          icon: SvgPicture.asset('assets/svg/whatsapp.svg', width: 30),
        ),
      ],
    );
  }

  Widget _buildLogoSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Image.asset('assets/images/logo.png', width: 100, height: 100),
        const SizedBox(height: 16),
        Text(
          'app.title'.tr(),
          style: TextStyle(fontSize: 32, color: Colors.red, letterSpacing: 1.5),
        ),
        const SizedBox(height: 16),
        Text(
          'app.tagline'.tr(),
          textAlign: TextAlign.center,
          style: TextStyle(
            color: Colors.white.withValues(alpha: 0.5),
            fontSize: 14,
            height: 1.6,
          ),
        ),
        const SizedBox(height: 16),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text('app.made_with_love_part1'.tr()),
            const SizedBox(width: 4),
            Icon(Icons.favorite, color: Colors.red, size: 16),
            const SizedBox(width: 4),
            Text('app.made_with_love_part2'.tr()),
          ],
        ),
      ],
    );
  }

  Widget _buildCategoriesSection(WidgetRef ref, BuildContext context) {
    final isArabic = context.locale.languageCode == 'ar';
    return _buildFooterColumn(
      'footer.categories'.tr(),
      ItemsCategories.values
          .map(
            (e) => _FooterLink(
              label: isArabic ? e.nameAr : e.nameEn,
              onTap: () => _navigateToFind(ref, context, category: e.name),
            ),
          )
          .toList(),
    );
  }

  Widget _buildGenresSection(WidgetRef ref, BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'footer.genres'.tr(),
          style: TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 16,
            color: Colors.white,
          ),
        ),
        const SizedBox(height: 24),
        Wrap(
          spacing: 12,
          runSpacing: 12,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: ItemsSubCategories.values
              .map(
                (e) => InkWell(
                  onTap: () =>
                      _navigateToFind(ref, context, subCategory: e.name),
                  child: Text(
                    context.locale.languageCode == 'ar' ? e.nameAr : e.nameEn,
                    style: const TextStyle(color: Colors.grey, fontSize: 14),
                  ),
                ),
              )
              .toList(),
        ),
      ],
    );
  }

  Widget _buildContactSection(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildFooterColumn('footer.contact_us'.tr(), _getContactLinks()),
        const SizedBox(height: 16),
        Text(
          'footer.social_media'.tr(),
          style: TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 16,
            color: Colors.white,
          ),
        ),
        _buildSocialMediaIcons(),
      ],
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isMobile = MediaQuery.of(context).size.width < 900;
    final profile = ref.watch(myProfileProvider).value;

    return Container(
      width: double.infinity,
      padding: EdgeInsets.symmetric(
        horizontal: isMobile ? 24 : 50,
        vertical: 40,
      ),
      color: const Color(0xFF0A0A0A),
      child: SelectionArea(
        child: Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Logo and Tagline
                Expanded(flex: 2, child: _buildLogoSection()),
                if (!isMobile) ...[
                  const SizedBox(width: 48),
                  // Categories
                  Expanded(child: _buildCategoriesSection(ref, context)),
                  const SizedBox(width: 20),
                  // Genres
                  Expanded(flex: 2, child: _buildGenresSection(ref, context)),
                  const SizedBox(width: 20),
                  // Contact
                  Expanded(flex: 2, child: _buildContactSection(context)),
                  // Links
                  Expanded(
                    child: _buildFooterColumn(
                      'footer.information'.tr(),
                      _getInfoLinks(context, profile),
                    ),
                  ),
                ],
              ],
            ),
            if (isMobile) ...[
              SizedBox(
                width: MediaQuery.of(context).size.width,
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.start,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const SizedBox(height: 48),
                      // Mobile contact info - using reusable widget
                      _buildFooterColumn(
                        'footer.contact_us'.tr(),
                        _getContactLinks(),
                      ),
                      const SizedBox(height: 16),
                      Text(
                        'footer.social_media'.tr(),
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                          color: Colors.white,
                        ),
                      ),
                      _buildSocialMediaIcons(),
                      const SizedBox(height: 25),
                      _buildFooterColumn(
                        'footer.information'.tr(),
                        _getInfoLinks(context, profile),
                      ),
                    ],
                  ),
                ),
              ),
            ],
            const SizedBox(height: 20),
            const Divider(color: Colors.white10),
            const SizedBox(height: 10),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'app.copyright'.tr(),
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.3),
                    fontSize: 12,
                  ),
                ),
                FutureBuilder<PackageInfo>(
                  future: PackageInfo.fromPlatform(),
                  builder: (context, snapshot) {
                    final version = snapshot.data?.version ?? '16.0.0';
                    return Text(
                      'app.version'.tr(args: [version]),
                      style: TextStyle(
                        color: Colors.white.withValues(alpha: 0.3),
                        fontSize: 12,
                      ),
                    );
                  },
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFooterColumn(String title, List<_FooterLink> links) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SelectableText(
          title,
          style: const TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 16,
            color: Colors.white,
          ),
        ),
        const SizedBox(height: 24),
        ...links.map(
          (link) => Padding(
            padding: const EdgeInsets.only(bottom: 12.0),
            child: InkWell(
              onTap: link.onTap,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (link.icon != null) ...[
                    Icon(link.icon, size: 14, color: Colors.grey),
                    const SizedBox(width: 8),
                  ],
                  Flexible(
                    child: Text(
                      link.label,
                      style: const TextStyle(color: Colors.grey, fontSize: 14),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _FooterLink {
  final String label;
  final VoidCallback? onTap;
  final IconData? icon;

  _FooterLink({required this.label, this.onTap, this.icon});
}
