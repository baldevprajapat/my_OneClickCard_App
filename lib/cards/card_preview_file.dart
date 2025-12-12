// card_preview_popup.dart (या जहाँ भी आप इसे रखें)
import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' as ui;
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:share_plus/share_plus.dart';
import 'package:path_provider/path_provider.dart';

// --- ये 3 पैकेज मैंने जोड़े हैं ---
import 'package:permission_handler/permission_handler.dart';
import 'package:fluttertoast/fluttertoast.dart';


class CardPreviewPopup extends StatefulWidget {
  const CardPreviewPopup({super.key});

  @override
  State<CardPreviewPopup> createState() => _CardPreviewPopupState();
}

class _CardPreviewPopupState extends State<CardPreviewPopup>
    with SingleTickerProviderStateMixin {
  final GlobalKey _globalKey = GlobalKey();
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller =
    AnimationController(vsync: this, duration: const Duration(seconds: 6))
      ..repeat(reverse: true);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  // --- Toast मैसेज दिखाने के लिए हेल्पर ---
  void _showToast(String message) {
    Fluttertoast.showToast(
      msg: message,
      toastLength: Toast.LENGTH_SHORT,
      gravity: ToastGravity.BOTTOM,
      backgroundColor: Colors.black54,
      textColor: Colors.white,
    );
  }





  // --- आपका शेयर फ़ंक्शन (यह सही था, इसमें बदलाव नहीं किया) ---
  Future<void> _shareCard() async {
    try {
      RenderRepaintBoundary boundary =
      _globalKey.currentContext!.findRenderObject() as RenderRepaintBoundary;
      ui.Image image = await boundary.toImage(pixelRatio: 3.0);
      ByteData? byteData =
      await image.toByteData(format: ui.ImageByteFormat.png);
      Uint8List pngBytes = byteData!.buffer.asUint8List();

      final directory = await getTemporaryDirectory();
      final filePath = '${directory.path}/shared_liquid_card.png';
      final file = File(filePath);
      await file.writeAsBytes(pngBytes);

      await Share.shareXFiles([XFile(file.path)],
          text: 'My Digital Business Card');
    } catch (e) {
      _showToast("Share failed: $e");
    }
  }

  @override
  Widget build(BuildContext context) {
    return Center(
      child: WillPopScope(
        onWillPop: () async {
          Navigator.pop(context);
          return false;
        },
        child: Material(
          color: Colors.white,
          child: Stack(
            alignment: Alignment.center,
            children: [
              //Animated liquid background
              AnimatedBuilder(
                animation: _controller,
                builder: (context, _) {
                  return CustomPaint(
                    size: MediaQuery.of(context).size,
                    painter: _LiquidPainter(_controller.value),
                  );
                },
              ),

              // Glass Card with content
              ClipRRect(
                borderRadius: BorderRadius.circular(20),
                child: Container(
                  width: MediaQuery.of(context).size.width * 0.9,
                  margin: const EdgeInsets.symmetric(horizontal: 0),
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.12),
                    borderRadius: BorderRadius.circular(20),
                    border:
                    Border.all(color: Colors.white.withOpacity(0.15)),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.25),
                        blurRadius: 20,
                        offset: const Offset(0, 6),
                      )
                    ],
                  ),
                  child: Stack(
                    children: [
                      // Close Button (top-right corner)
                      Positioned(
                        right: -8,
                        top: -12,
                        child: IconButton(
                          icon: const Icon(Icons.close_rounded,
                              color: Colors.redAccent, size: 25),
                          onPressed: () => Navigator.pop(context),
                        ),
                      ),

                      // Main card content
                      Padding(
                        padding: const EdgeInsets.only(top: 30),
                        child: SingleChildScrollView(
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Text(
                                "Card Preview",
                                style: TextStyle(
                                    fontSize: 22,
                                    color: Colors.white,
                                    fontWeight: FontWeight.bold),
                              ),
                              const SizedBox(height: 4),
                              const Text(
                                "Your digital business card",
                                style: TextStyle(
                                  fontSize: 14,
                                  color: Colors.white70,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                              const SizedBox(height: 20),

                              // RepaintBoundary for image capture
                              RepaintBoundary(
                                key: _globalKey,
                                child: Container(
                                  decoration: BoxDecoration(
                                    gradient: const LinearGradient(
                                      colors: [
                                        Color(0xFFFFFBEA),
                                        Color(0xFFFFF2B6),
                                      ],
                                      begin: Alignment.topLeft,
                                      end: Alignment.bottomRight,
                                    ),
                                    borderRadius: BorderRadius.circular(15),
                                    border: Border.all(
                                      color: Color(0xFFFFD927),
                                      width: 1,
                                    ),
                                  ),
                                  padding: const EdgeInsets.all(18),
                                  child: Column(
                                    crossAxisAlignment:
                                    CrossAxisAlignment.start,
                                    children: [
                                      Row(
                                        mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                        children: [
                                          const Expanded(
                                            child: Column(
                                              crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                              children: [
                                                Text(
                                                  "Manish",
                                                  style: TextStyle(
                                                    fontSize: 22,
                                                    fontWeight:
                                                    FontWeight.bold,
                                                    color: Colors.black,
                                                  ),
                                                ),
                                                SizedBox(height: 4),
                                                Text(
                                                  "Senior Product Designer",
                                                  style: TextStyle(
                                                      fontSize: 15,
                                                      color: Colors.black87),
                                                ),
                                                SizedBox(height: 2),
                                                Text(
                                                  "Tech Solutions Inc.",
                                                  style: TextStyle(
                                                    color: Colors.amber,
                                                    fontSize: 14,
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ),
                                          Container(
                                            width: 60,
                                            height: 60,
                                            decoration: BoxDecoration(
                                              color: Color(0xFFFFD927),
                                              borderRadius:
                                              BorderRadius.circular(12),
                                            ),
                                            child: const Icon(
                                              Icons.qr_code_2,
                                              size: 40,
                                              color: Colors.black,
                                            ),
                                          ),
                                        ],
                                      ),
                                      const SizedBox(height: 20),
                                      const Row(
                                        children: [
                                          Icon(Icons.phone,
                                              color: Colors.black54,
                                              size: 20),
                                          SizedBox(width: 10),
                                          Text("8974561230",
                                              style:
                                              TextStyle(fontSize: 14)),
                                        ],
                                      ),
                                      const SizedBox(height: 10),
                                      const Row(
                                        children: [
                                          Icon(Icons.email_outlined,
                                              color: Colors.black54,
                                              size: 20),
                                          SizedBox(width: 10),
                                          Text("info@techsolutions.com",
                                              style:
                                              TextStyle(fontSize: 14)),
                                        ],
                                      ),
                                      const SizedBox(height: 10),
                                      const Row(
                                        children: [
                                          Icon(Icons.location_on_outlined,
                                              color: Colors.black54,
                                              size: 20),
                                          SizedBox(width: 10),
                                          Text("Jodhpur, Rajasthan",
                                              style:
                                              TextStyle(fontSize: 14)),
                                        ],
                                      ),
                                    ],
                                  ),
                                ),
                              ),

                              const SizedBox(height: 24),

                              // Buttons
                              Row(
                                children: [
                                  // Expanded(
                                  //   child: ElevatedButton.icon(
                                  //     style: ElevatedButton.styleFrom(
                                  //       backgroundColor: Color(0xFFFFD927),
                                  //       shape: RoundedRectangleBorder(
                                  //           borderRadius:
                                  //           BorderRadius.circular(12)),
                                  //       padding: const EdgeInsets.symmetric(
                                  //           vertical: 12),
                                  //     ),
                                  //     onPressed: _captureAndDownloadCard,
                                  //     icon: const Icon(Icons.download,
                                  //         color: Colors.black87),
                                  //     label: Text("Download",
                                  //         style: TextStyle(
                                  //             color: Colors.black87)),
                                  //   ),
                                  // ),
                                  const SizedBox(width: 10),
                                  Expanded(
                                    child: OutlinedButton.icon(
                                      style: OutlinedButton.styleFrom(
                                        backgroundColor: Colors.white,
                                        elevation: 2,
                                        padding: const EdgeInsets.symmetric(
                                            vertical: 12),
                                        side: const BorderSide(
                                            color: Color(0xFFFFDB1D),
                                            width: 1.5),
                                        shape: RoundedRectangleBorder(
                                            borderRadius:
                                            BorderRadius.circular(12)),
                                      ),
                                      onPressed: _shareCard,
                                      icon: const Icon(
                                        Icons.share,
                                        color: Color(0xFFFFD927),
                                      ),
                                      label: const Text(
                                        "Share",
                                        style: TextStyle(
                                            color: Color(0xFFFFD927),
                                            fontWeight: FontWeight.w600),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// animated liquid blobs
class _LiquidPainter extends CustomPainter {
  final double t;
  _LiquidPainter(this.t);

  @override
  void paint(Canvas canvas, Size size) {
    final paint1 = Paint()
      ..color = Colors.amber.withOpacity(0.5)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 50);
    final paint2 = Paint()
      ..color = Colors.deepOrange.withOpacity(0.15)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 50);

    // moving blobs
    final center1 = Offset(size.width * (0.3 + 0.1 * sin(t * 2 * pi)),
        size.height * (0.4 + 0.1 * cos(t * 2 * pi)));
    final center2 = Offset(size.width * (0.7 - 0.1 * cos(t * 2 * pi)),
        size.height * (0.6 + 0.1 * sin(t * 2 * pi)));

    canvas.drawCircle(center1, 180, paint1);
    canvas.drawCircle(center2, 200, paint2);
  }

  @override
  bool shouldRepaint(covariant _LiquidPainter oldDelegate) =>
      oldDelegate.t != t;
}