import 'dart:async';
import 'dart:math';
import 'dart:ui'; // Required for ImageFilter (Glass Blur)

import 'package:flutter/material.dart';
import 'package:visiting_card/services/api_service.dart';
import 'package:webview_flutter/webview_flutter.dart';
import 'package:share_plus/share_plus.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:url_launcher/url_launcher.dart';

class CardLivePreviewPopup extends StatefulWidget {
  final String cardId;
  final String subdomain;
  final String title;

  const CardLivePreviewPopup({
    super.key,
    required this.cardId,
    required this.subdomain,
    required this.title,
  });

  @override
  State<CardLivePreviewPopup> createState() => _CardLivePreviewPopupState();
}

class _CardLivePreviewPopupState extends State<CardLivePreviewPopup>
    with SingleTickerProviderStateMixin {

  late AnimationController _animController;
  WebViewController? _webViewController;
  bool _isLoading = true;
  String? _finalUrl;


  @override
  void initState() {
    super.initState();
    _animController = AnimationController(
        vsync: this, duration: const Duration(seconds: 6))
      ..repeat(reverse: true);

    _initializeWebView();
  }

  @override
  void dispose() {
    _animController.dispose();
    super.dispose();
  }

  Future<void> _initializeWebView() async {
    try {
      // Step A: URL Construct karo (Service se)
      String constructedUrl = ApiService.getPreviewUrl(
          subdomain: widget.subdomain,
          cardId: widget.cardId
      );

      // Step B: Token Headers lo (Taki PHP me user verify ho sake)
      Map<String, String> headers = await ApiService.getAuthHeaders();

      // State update for Sharing URL later
      setState(() => _finalUrl = constructedUrl);

      // Step C: Controller Config
      final controller = WebViewController()
        ..setJavaScriptMode(JavaScriptMode.unrestricted) // PHP needs JS for reload button
        ..setBackgroundColor(Colors.transparent)
        ..setNavigationDelegate(
          NavigationDelegate(
            onPageStarted: (_) { if (mounted) setState(() => _isLoading = true); },
            onPageFinished: (_) { if (mounted) setState(() => _isLoading = false); },
            onWebResourceError: (e) => debugPrint("Web Error: ${e.description}"),
          ),
        );

      // Step D: Load the PHP URL with Headers
      await controller.loadRequest(
        Uri.parse(constructedUrl),
        headers: headers, // ✅ Authorization Header Passed here
      );

      if (mounted) setState(() => _webViewController = controller);

    } catch (e) {
      debugPrint("Error initializing webview: $e");
      if (mounted) setState(() => _isLoading = false);
    }
  }

  void _shareCardLink() {
    // Hum actual subdomain share karenge, PHP preview URL nahi
    if (widget.subdomain.isNotEmpty) {
      // Example: https://myshop.oneclickcard.in
      String publicUrl = "https://${widget.subdomain}.oneclickcard.in";
      Share.share('Check out my Digital Business Card:\n$publicUrl');
    }
  }

  Future<void> _openInBrowser() async {
    if (widget.subdomain.isNotEmpty) {
      String publicUrl = "https://${widget.subdomain}.oneclickcard.in";
      final Uri uri = Uri.parse(publicUrl);
      if (!await launchUrl(uri, mode: LaunchMode.externalApplication)) {
        debugPrint('Could not launch $publicUrl');
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;

    return Scaffold(
      // 1. Background Image/Color behind liquid
      backgroundColor: Colors.white,
      body: Stack(
        alignment: Alignment.center,
        children: [

          // --- LAYER 1: Animated Liquid Background ---
          Positioned.fill(
            child: AnimatedBuilder(
              animation: _animController,
              builder: (context, _) {
                return CustomPaint(
                  painter: _LiquidPainter(_animController.value),
                );
              },
            ),
          ),

          // --- LAYER 2: The Glass Card ---
          SafeArea(
            child: Center(
              child: Container(
                // Card Dimensions
                width: size.width * 0.90,
                height: size.height * 0.85,

                // 2. SHADOW FIX: Shadow ko ClipRRect se bahar Container par lagaya
                decoration: BoxDecoration(
                  color: Colors.transparent,
                  borderRadius: BorderRadius.circular(24),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.2), // Thoda dark shadow
                      blurRadius: 40,      // Soft spread
                      spreadRadius: -5,    // Tightness
                      offset: const Offset(0, 15), // Neeche ki taraf shadow
                    ),
                  ],
                ),

                // 3. REAL GLASS EFFECT: ClipRRect + BackdropFilter
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(24),
                  child: BackdropFilter(
                    // Isse asli blur aayega peeche ke liquid par
                    filter: ImageFilter.blur(sigmaX: 15.0, sigmaY: 15.0),
                    child: Container(
                      decoration: BoxDecoration(
                        // Glass Tint (White with opacity)
                        color: Colors.white.withOpacity(0.3),
                        borderRadius: BorderRadius.circular(24),
                        border: Border.all(
                            color: Colors.white.withOpacity(0.4),
                            width: 1.5
                        ),
                      ),
                      child: Column(
                        children: [

                          // --- A. HEADER (Fixed) ---
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                            decoration: BoxDecoration(
                              border: Border(
                                bottom: BorderSide(color: Colors.white.withOpacity(0.3)),
                              ),
                            ),
                            child: Row(
                              children: [
                                InkWell(
                                  onTap: () => Navigator.pop(context),
                                  borderRadius: BorderRadius.circular(20),
                                  child: Container(
                                    padding: const EdgeInsets.all(8),
                                    decoration: BoxDecoration(
                                      color: Colors.white.withOpacity(0.4),
                                      shape: BoxShape.circle,
                                    ),
                                    child: const Icon(Icons.arrow_back_ios_new, size: 18, color: Colors.black87),
                                  ),
                                ),
                                const SizedBox(width: 15),
                                // Title & Subtitle Area
                                Expanded(
                                  // 🔥 Column use kiya taki Title aur Live Preview upar-neeche aaye
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Text(
                                        widget.title,
                                        style: const TextStyle(
                                          fontSize: 18,
                                          fontWeight: FontWeight.bold,
                                          color: Colors.black87,
                                        ),
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                      const SizedBox(height: 2), // Thoda gap
                                      const Text(
                                        "Live Preview",
                                        style: TextStyle(
                                          fontSize: 12,
                                          color: Color(0xFF41CC05), // Amber/Gold Color
                                          fontWeight: FontWeight.w700,
                                        ),
                                      ),

                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),

                          // --- B. WEBVIEW (Scrollable) ---
                          // Expanded use kiya taki ye bachi hui jagah le aur scroll ho
                          Expanded(
                            child: Stack(
                              children: [
                                if (_webViewController != null)
                                  WebViewWidget(controller: _webViewController!),

                                if (_isLoading)
                                  Container(
                                    color: Colors.white.withOpacity(0.5),
                                    child: const Center(
                                      child: CircularProgressIndicator(color: Color(0xFFFFDB1D)),
                                    ),
                                  ),
                              ],
                            ),
                          ),

                          // --- C. FOOTER (Fixed) ---
                          Container(
                            padding: const EdgeInsets.all(16),
                            decoration: BoxDecoration(
                              color: Colors.white.withOpacity(0.2),
                              border: Border(
                                top: BorderSide(color: Colors.white.withOpacity(0.3)),
                              ),
                            ),
                            child: Row(
                              children: [
                                Expanded(
                                  child: TextButton.icon(
                                    onPressed: _openInBrowser,
                                    icon: const Icon(Icons.public, size: 20, color: Colors.black87),
                                    label: const Text("Browser", style: TextStyle(color: Colors.black87)),
                                    style: TextButton.styleFrom(
                                      backgroundColor: Colors.white.withOpacity(0.4),
                                      padding: const EdgeInsets.symmetric(vertical: 12),
                                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: ElevatedButton.icon(
                                    onPressed: _shareCardLink,
                                    icon: const Icon(Icons.share, size: 20),
                                    label: const Text("Share"),
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: const Color(0xFFFFDB1D),
                                      foregroundColor: Colors.black,
                                      elevation: 0,
                                      padding: const EdgeInsets.symmetric(vertical: 12),
                                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),

                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// --- Liquid Painter (Slightly adjusted colors for better glass contrast) ---
class _LiquidPainter extends CustomPainter {
  final double t;
  _LiquidPainter(this.t);

  @override
  void paint(Canvas canvas, Size size) {
    // Colors thode dark kiye taki glass effect clear dikhe
    final paint1 = Paint()
      ..color = const Color(0xFFFFD927).withOpacity(0.6)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 50);

    final paint2 = Paint()
      ..color = Colors.orangeAccent.withOpacity(0.4)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 60);

    final center1 = Offset(size.width * (0.3 + 0.1 * sin(t * 2 * pi)),
        size.height * (0.4 + 0.1 * cos(t * 2 * pi)));
    final center2 = Offset(size.width * (0.7 - 0.1 * cos(t * 2 * pi)),
        size.height * (0.6 + 0.1 * sin(t * 2 * pi)));

    canvas.drawCircle(center1, 180, paint1);
    canvas.drawCircle(center2, 220, paint2);
  }

  @override
  bool shouldRepaint(covariant _LiquidPainter oldDelegate) => oldDelegate.t != t;
}