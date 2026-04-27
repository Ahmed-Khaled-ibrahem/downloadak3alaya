import 'package:flutter/material.dart';
import '../../const/items_categories.dart';
import '../../const/items_subcategories.dart';

class WebsiteFooter extends StatelessWidget {
  const WebsiteFooter({super.key});

  @override
  Widget build(BuildContext context) {
    final isMobile = MediaQuery.of(context).size.width < 700;

    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: isMobile ? 24 : 64,
        vertical: 48,
      ),
      color: Colors.black,
      child: Column(
        children: [
          if (!isMobile)
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildFooterColumn("Categories"),
                // _buildFooterColumn("Sub Categories"),
                // _buildFooterColumn("Contact & Social", [
                //   "WhatsApp",
                //   "Facebook",
                //   "Email",
                //   "Address",
                // ]),
                // _buildFooterColumn("Information", [
                //   "FAQ",
                //   "Terms",
                //   "Privacy Policy",
                // ]),
              ],
            )
          else
            const Text(
              "downlodak3alaya © 2024",
              style: TextStyle(color: Colors.grey),
            ),
          const SizedBox(height: 20),

          const Text(
            "Made with ❤️ for movie lovers",
            style: TextStyle(color: Colors.grey, fontSize: 12),
          ),
        ],
      ),
    );
  }

  Widget _buildFooterColumn(String title) {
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
        const SizedBox(height: 16),
        ...ItemsCategories.values.map(
          (link) => Padding(
            padding: const EdgeInsets.only(bottom: 8.0),
            child: Text(
              link.nameEn,
              style: const TextStyle(color: Colors.grey, fontSize: 14),
            ),
          ),
        ),
      ],
    );
  }
}
