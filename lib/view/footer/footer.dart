import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../const/items_categories.dart';
import '../../const/items_subcategories.dart';
import '../../providers/items/filter_provider.dart';

class WebsiteFooter extends ConsumerWidget {
  const WebsiteFooter({super.key});

  void _navigateToFind(WidgetRef ref, BuildContext context, {String? category, String? subCategory}) {
    ref.read(itemFilterProvider.notifier).reset();
    if (category != null) ref.read(itemFilterProvider.notifier).setCategory(category);
    if (subCategory != null) ref.read(itemFilterProvider.notifier).setSubCategory(subCategory);
    context.go('/find');
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isMobile = MediaQuery.of(context).size.width < 900;

    return Container(
      width: double.infinity,
      padding: EdgeInsets.symmetric(
        horizontal: isMobile ? 24 : 64,
        vertical: 64,
      ),
      color: const Color(0xFF0A0A0A),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Logo and Tagline
              Expanded(
                flex: 2,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      "downloadak3alaya",
                      style: TextStyle(
                        fontFamily: 'Bebas Neue',
                        fontSize: 32,
                        color: Colors.red,
                        letterSpacing: 1.5,
                      ),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      "The ultimate destination for movie lovers. High quality content at your fingertips.",
                      style: TextStyle(
                        color: Colors.white.withOpacity(0.5),
                        fontSize: 14,
                        height: 1.6,
                      ),
                    ),
                  ],
                ),
              ),
              if (!isMobile) ...[
                const SizedBox(width: 48),
                // Categories
                Expanded(
                  child: _buildFooterColumn(
                    "Categories",
                    ItemsCategories.values.map((e) => _FooterLink(
                          label: e.nameEn,
                          onTap: () => _navigateToFind(ref, context, category: e.name),
                        )).toList(),
                  ),
                ),
                // Genres - Using Wrap to prevent it from being too high
                Expanded(
                  flex: 2,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        "Genres",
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
                        children: ItemsSubCategories.values
                            .map((e) => InkWell(
                                  onTap: () => _navigateToFind(ref, context,
                                      subCategory: e.name),
                                  child: Text(
                                    e.nameEn,
                                    style: const TextStyle(
                                        color: Colors.grey, fontSize: 14),
                                  ),
                                ))
                            .toList(),
                      ),
                    ],
                  ),
                ),
                // Contact
                Expanded(
                  flex: 2,
                  child: _buildFooterColumn(
                    "Contact Us",
                    [
                      _FooterLink(
                        label: "WhatsApp: +201288534459",
                        icon: Icons.chat_bubble_outline,
                      ),
                      _FooterLink(
                        label: "ahmedkhaledibrahem@gmail.com",
                        icon: Icons.email_outlined,
                      ),
                      _FooterLink(
                        label: "bab sharq alexandria - egypt",
                        icon: Icons.location_on_outlined,
                      ),
                    ],
                  ),
                ),
                // Links
                Expanded(
                  child: _buildFooterColumn(
                    "Information",
                    [
                      _FooterLink(label: "Privacy Policy", onTap: () => context.go('/privacy')),
                      _FooterLink(label: "Terms of Service", onTap: () => context.go('/terms')),
                      _FooterLink(label: "FAQ", onTap: () => context.go('/faq')),
                    ],
                  ),
                ),
              ],
            ],
          ),
          if (isMobile) ...[
            const SizedBox(height: 48),
            // Mobile contact info
            _buildFooterColumn(
              "Contact Us",
              [
                _FooterLink(label: "WhatsApp: +201288534459", icon: Icons.chat_bubble_outline),
                _FooterLink(label: "ahmedkhaledibrahem@gmail.com", icon: Icons.email_outlined),
                _FooterLink(label: "bab sharq alexandria - egypt", icon: Icons.location_on_outlined),
              ],
            ),
            const SizedBox(height: 24),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                _buildFooterColumn(
                  "Information",
                  [
                    _FooterLink(label: "Privacy", onTap: () => context.go('/privacy')),
                    _FooterLink(label: "Terms", onTap: () => context.go('/terms')),
                    _FooterLink(label: "FAQ", onTap: () => context.go('/faq')),
                  ],
                )

              ],
            ),
          ],
          const SizedBox(height: 64),
          const Divider(color: Colors.white10),
          const SizedBox(height: 32),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                "© 2024 downloadak3alaya. All rights reserved.",
                style: TextStyle(color: Colors.white.withOpacity(0.3), fontSize: 12),
              ),
              Text(
                "V 1.0.1",
                style: TextStyle(color: Colors.white.withOpacity(0.3), fontSize: 12),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildFooterColumn(String title, List<_FooterLink> links) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 16,
            color: Colors.white,
          ),
        ),
        const SizedBox(height: 24),
        ...links.map((link) => Padding(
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
            )),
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
