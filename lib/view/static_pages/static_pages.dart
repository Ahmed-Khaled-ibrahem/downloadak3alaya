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
                            onPressed: () => context.pop(),
                            icon: const Icon(Icons.arrow_back_ios_new_rounded, color: Colors.red),
                          ),
                          const SizedBox(width: 8),
                          Text(
                            title,
                            style: Theme.of(context).textTheme.displaySmall?.copyWith(
                                  fontWeight: FontWeight.bold,
                                  color: Colors.white,
                                ),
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
    return const BaseStaticPage(
      title: "Privacy Policy",
      content: [
        _Section(
          title: "Introduction",
          text: "At downloadak3alaya, we take your privacy seriously. This policy describes how we collect, use, and protect your personal information.",
        ),
        _Section(
          title: "Data Collection",
          text: "We collect information you provide directly to us, such as when you create an account, place an order, or contact us for support. This may include your name, email address, phone number, and order history.",
        ),
        _Section(
          title: "Use of Information",
          text: "We use your information to provide our services, process orders, communicate with you, and improve our website experience.",
        ),
      ],
    );
  }
}

class TermsScreen extends StatelessWidget {
  const TermsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const BaseStaticPage(
      title: "Terms of Service",
      content: [
        _Section(
          title: "Acceptance of Terms",
          text: "By accessing or using our website, you agree to be bound by these Terms of Service. If you do not agree to all of these terms, do not use our services.",
        ),
        _Section(
          title: "Service Description",
          text: "downloadak3alaya provides a platform for browsing and ordering digital content. We do not host any content ourselves; we facilitate the delivery and management of your requests.",
        ),
        _Section(
          title: "User Conduct",
          text: "You are responsible for maintaining the confidentiality of your account and for all activities that occur under your account.",
        ),
      ],
    );
  }
}

class FAQScreen extends StatelessWidget {
  const FAQScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const BaseStaticPage(
      title: "Frequently Asked Questions",
      content: [
        _Section(
          title: "How do I place an order?",
          text: "Simply browse our collection, add items to your cart, and click 'Confirm Order'. We will contact you via WhatsApp to finalize the delivery.",
        ),
        _Section(
          title: "What is the delivery time?",
          text: "Delivery typically takes 24-48 hours depending on the size of your order and your location.",
        ),
        _Section(
          title: "Do you offer refunds?",
          text: "Due to the nature of digital content, we generally do not offer refunds once the delivery has been initiated. Please contact support for specific issues.",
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
              color: Colors.white.withOpacity(0.7),
              height: 1.6,
            ),
          ),
        ],
      ),
    );
  }
}
