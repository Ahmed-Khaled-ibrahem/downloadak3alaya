import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../nav_bar/nav_bar.dart';
import '../footer/footer.dart';
import '../cart/floating_cart_button.dart';

class BaseStaticPage extends StatelessWidget {
  final String title;
  final List<Widget> content;

  const BaseStaticPage({
    super.key,
    required this.title,
    required this.content,
  });

  @override
  Widget build(BuildContext context) {
    final isMobile = MediaQuery.of(context).size.width < 700;

    return Scaffold(
      body: Stack(
        children: [
          SingleChildScrollView(
            child: Column(
              children: [
                const NavBar(onlyLogo: true),
                Container(
                  padding: EdgeInsets.symmetric(
                    horizontal: isMobile ? 24 : 64,
                    vertical: 48,
                  ),
                  constraints: const BoxConstraints(maxWidth: 1000),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          IconButton(
                            onPressed: () => context.goNamed('home'),
                            icon: const Icon(Icons.arrow_back_ios_new_rounded, color: Colors.red),
                          ),
                          const SizedBox(width: 8),
                          Text(
                            title,
                          ),
                        ],
                      ),
                      const SizedBox(height: 48),
                      ...content,
                    ],
                  ),
                ),
                const WebsiteFooter(),
              ],
            ),
          ),
          const FloatingCartButton(),
        ],
      ),
    );
  }
}

class PrivacyScreen extends StatelessWidget {
  const PrivacyScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BaseStaticPage(
      title: 'static.privacy_title'.tr(),
      content: [
        _Section(
          title: 'static.privacy_intro_title'.tr(),
          text: 'static.privacy_intro_text'.tr(),
        ),
        _Section(
          title: 'static.privacy_data_title'.tr(),
          text: 'static.privacy_data_text'.tr(),
        ),
        _Section(
          title: 'static.privacy_use_title'.tr(),
          text: 'static.privacy_use_text'.tr(),
        ),
      ],
    );
  }
}

class TermsScreen extends StatelessWidget {
  const TermsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BaseStaticPage(
      title: 'static.terms_title'.tr(),
      content: [
        _Section(
          title: 'static.terms_acceptance_title'.tr(),
          text: 'static.terms_acceptance_text'.tr(),
        ),
        _Section(
          title: 'static.terms_service_title'.tr(),
          text: 'static.terms_service_text'.tr(),
        ),
        _Section(
          title: 'static.terms_conduct_title'.tr(),
          text: 'static.terms_conduct_text'.tr(),
        ),
      ],
    );
  }
}

class FAQScreen extends StatelessWidget {
  const FAQScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BaseStaticPage(
      title: 'static.faq_title'.tr(),
      content: [
        _Section(
          title: 'static.faq_order_title'.tr(),
          text: 'static.faq_order_text'.tr(),
        ),
        _Section(
          title: 'static.faq_delivery_title'.tr(),
          text: 'static.faq_delivery_text'.tr(),
        ),
        _Section(
          title: 'static.faq_refund_title'.tr(),
          text: 'static.faq_refund_text'.tr(),
        ),
      ],
    );
  }
}

class _Section extends StatelessWidget {
  final String title;
  final String text;

  const _Section({required this.title, required this.text});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 32.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: Colors.red,
            ),
          ),
          const SizedBox(height: 12),
          Text(
            text,
            style: TextStyle(
              fontSize: 16,
              height: 1.6,
            ),
          ),
        ],
      ),
    );
  }
}
