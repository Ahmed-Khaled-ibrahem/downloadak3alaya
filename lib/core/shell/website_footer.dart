import 'package:downloadak3alaya/core/config/contact.dart';
import 'package:downloadak3alaya/core/formatters/formatters.dart';
import 'package:downloadak3alaya/core/formatters/locale_extension.dart';
import 'package:downloadak3alaya/core/formatters/phone.dart';
import 'package:downloadak3alaya/features/catalog/domain/item_category.dart';
import 'package:downloadak3alaya/features/catalog/domain/item_sub_category.dart';
import 'package:downloadak3alaya/features/catalog/presentation/open_search.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/svg.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:url_launcher/url_launcher.dart';

class WebsiteFooter extends ConsumerWidget {
  const WebsiteFooter({super.key});

  // Data definitions - extracted to avoid duplication
  List<_FooterLink> _getContactLinks() => [
    _FooterLink(
      label: 'footer.phone'.tr(args: [isolateDirection(shopPhone)]),
      icon: Icons.phone_outlined,
      onTap: () => launchUrl(Uri(scheme: 'tel', path: shopPhone)),
    ),
    _FooterLink(
      label: 'footer.email'.tr(args: ['info@downloadak3alaya.com']),
      icon: Icons.email_outlined,
      onTap: () =>
          launchUrl(Uri(scheme: 'mailto', path: 'info@downloadak3alaya.com')),
    ),
    _FooterLink(
      label: 'footer.address'.tr(args: ['Bab-Sharqy Alexandria - Egypt']),
      icon: Icons.location_on_outlined,
      onTap: () => launchUrl(
        Uri.https('www.google.com', '/maps/search/', {
          'api': '1',
          'query': 'Bab Sharqi, Alexandria, Egypt',
        }),
      ),
    ),
  ];

  List<_FooterLink> _getInfoLinks(BuildContext context) {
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
          tooltip: 'Facebook',
          onPressed: () {
            launchUrl(Uri.parse('https://www.facebook.com/share/1DgtDP1vx7'));
          },
          icon: SvgPicture.asset('assets/svg/facebook.svg', width: 30),
        ),
        IconButton(
          tooltip: 'WhatsApp',
          onPressed: () {
            launchUrl(Uri.https('wa.me', '/${whatsAppNumber(shopPhone)}'));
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
        Image.asset('assets/images/logo.webp', width: 100, height: 100),
        const SizedBox(height: 16),
        Text(
          'app.title'.tr(),
          style: const TextStyle(
            fontSize: 32,
            color: Colors.red,
            letterSpacing: 1.5,
          ),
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
            const Icon(Icons.favorite, color: Colors.red, size: 16),
            const SizedBox(width: 4),
            Text('app.made_with_love_part2'.tr()),
          ],
        ),
      ],
    );
  }

  Widget _buildCategoriesSection(WidgetRef ref, BuildContext context) {
    return _buildFooterColumn(
      'footer.categories'.tr(),
      ItemCategory.values
          .map(
            (e) => _FooterLink(
              label: e.localizedName(isArabic: context.isArabic),
              onTap: () => openSearch(context, ref, category: e.name),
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
          style: const TextStyle(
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
          children: ItemSubCategory.values
              .map(
                (e) => InkWell(
                  onTap: () => openSearch(context, ref, subCategory: e.name),
                  child: Text(
                    e.localizedName(isArabic: context.isArabic),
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
          style: const TextStyle(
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
                      _getInfoLinks(context),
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
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                          color: Colors.white,
                        ),
                      ),
                      _buildSocialMediaIcons(),
                      const SizedBox(height: 25),
                      _buildFooterColumn(
                        'footer.information'.tr(),
                        _getInfoLinks(context),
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
