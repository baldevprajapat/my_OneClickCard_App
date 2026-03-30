import 'dart:ui';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

class LegalContentScreen extends StatelessWidget {
  final String title;
  final String content;
  final bool showBottomButtons;

  const LegalContentScreen({
    super.key,
    required this.title,
    required this.content,
    this.showBottomButtons = true,
  });

  /// 🎉 FUNCTION: Website ya Email open karne ke liye (Functionality Unchanged)
  Future<void> _launchURL(String urlString) async {
    final Uri url = Uri.parse(urlString);
    if (!await launchUrl(url, mode: LaunchMode.externalApplication)) {
      throw Exception('Could not launch $url');
    }
  }

  Widget _buildSmartText(String text) {
    const String email = 'info@oneclickcard.in';
    final List<String> parts = text.split(email);

    List<TextSpan> spans = [];
    for (int i = 0; i < parts.length; i++) {
      spans.add(TextSpan(text: parts[i]));
      if (i < parts.length - 1) {
        spans.add(
          TextSpan(
            text: email,
            style: const TextStyle(
              color: Color(0xFF2563EB), // Premium Blue color for link
              fontWeight: FontWeight.w700,
              decoration: TextDecoration.underline, // Link feel dene ke liye
            ),
            recognizer: TapGestureRecognizer()
              ..onTap = () {
                _launchURL("mailto:$email"); // Click karte hi email app open hoga
              },
          ),
        );
      }
    }

    return RichText(
      text: TextSpan(
        style: const TextStyle(
          fontSize: 14,
          height: 1.7,
          fontWeight: FontWeight.w500,
          color: Color(0xFF475569), // Slate gray for readability
        ),
        children: spans,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF1F5F9), // Soft premium background
      extendBodyBehindAppBar: true, // For glass effect
      appBar: PreferredSize(
        preferredSize: const Size.fromHeight(45.0),
        child: ClipRRect(
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
            child: AppBar(
              elevation: 0,
              centerTitle: false,
              backgroundColor: Colors.white.withOpacity(0.0),
              leading: IconButton(
                icon: const Icon(Icons.arrow_back_ios_new_rounded, color: Color(0xFF0F172A), size: 18),
                onPressed: () => Navigator.pop(context),
              ),
              title: Text(
                title,
                style: const TextStyle(
                  color: Color(0xFF0F172A),
                  fontWeight: FontWeight.w800,
                  fontSize: 17,
                  letterSpacing: -0.5,
                ),
              ),
            ),
          ),
        ),
      ),
      body: SafeArea(
        top: false,
        child: TweenAnimationBuilder<double>(
          tween: Tween(begin: 0.0, end: 1.0),
          duration: const Duration(milliseconds: 700),
          curve: Curves.easeOutCubic,
          builder: (context, value, child) {
            return Opacity(
              opacity: value,
              child: Transform.translate(
                offset: Offset(0, 30 * (1 - value)),
                child: child,
              ),
            );
          },
          child: SingleChildScrollView(
            physics: const BouncingScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(12, 100, 12, 20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                /// 🔹 ENHANCED GLASS CONTENT CARD (With Gradient & Custom Shadow)
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(18.0),
                  decoration: BoxDecoration(
                    // Added requested Gradient for a warm premium feel
                    gradient: LinearGradient(
                      colors: [
                        const Color(0xFFFFFCF4).withOpacity(0.9), // Soft Cream
                        const Color(0xFFFDE4BB).withOpacity(0.8), // Soft Peach
                      ],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      stops: const [0.2, 1.0],
                    ),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: Colors.white, width: 1.5),
                    // Added requested Shadow for depth
                    boxShadow: [
                      BoxShadow(
                        color: Colors.grey.withOpacity(0.2),
                        spreadRadius: 3,
                        blurRadius: 4,
                        offset: const Offset(1, 1),
                      ),
                    ],
                  ),
                  child: _buildSmartText(content),
                ),

                const SizedBox(height: 24),

                /// 🔹 CONTACT SECTION
              if (showBottomButtons) ...[
                const Padding(
                  padding: EdgeInsets.only(left: 8, bottom: 12),
                  child: Text(
                    "OFFICIAL CONTACT & LINKS",
                    style: TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.w800,
                      color: Color(0xFF94A3B8),
                      letterSpacing: 1.5,
                    ),
                  ),
                ),

                Row(
                  children: [
                    _glassChip(
                      icon: Icons.language_rounded,
                      label: "Website",
                      onPressed: () => _launchURL("https://oneclickcard.in/"),
                    ),
                    const SizedBox(width: 10),
                    _glassChip(
                      icon: Icons.alternate_email_rounded,
                      label: "Email Us",
                      onPressed: () => _launchURL("mailto:info@oneclickcard.in"),
                    ),
                  ],
                ),
                const SizedBox(height: 20),
              ],
      ],
            ),
          ),
        ),
      ),
    );
  }

  /// 🔹 MODERN GLASS CHIP (Updated with requested Gradient and Shadow)
  Widget _glassChip({
    required IconData icon,
    required String label,
    required VoidCallback onPressed,
  }) {
    return Expanded(
      child: GestureDetector(
        onTap: onPressed,
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 14),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [
                const Color(0xFFFFFCF4).withOpacity(0.95),
                const Color(0xFFFDE4BB).withOpacity(0.9),
              ],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              stops: const [0.2, 1.0],
            ),
            borderRadius: BorderRadius.circular(14.0),
            border: Border.all(color: Colors.white, width: 1),
            boxShadow: [
              BoxShadow(
                color: Colors.grey.withOpacity(0.2),
                spreadRadius: 2,
                blurRadius: 4,
                offset: const Offset(1, 1),
              ),
            ],
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, size: 16, color: const Color(0xFF2563EB)),
              const SizedBox(width: 8),
              Text(
                label,
                style: const TextStyle(
                  fontWeight: FontWeight.w800,
                  fontSize: 13,
                  color: Color(0xFF1E293B),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}