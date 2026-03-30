import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:share_plus/share_plus.dart';
import 'package:path_provider/path_provider.dart';
import 'package:gallery_saver_plus/gallery_saver.dart';
import 'package:permission_handler/permission_handler.dart';

class QrCodeDialog extends StatefulWidget {
  final String subdomain;
  final String title;

  const QrCodeDialog({
    super.key,
    required this.subdomain,
    required this.title,
  });

  @override
  State<QrCodeDialog> createState() => _QrCodeDialogState();
}

class _QrCodeDialogState extends State<QrCodeDialog> {
  final GlobalKey _globalKey = GlobalKey();

  // 🔥 Your Gold Color
  final Color _goldColor = const Color(0xFFFFD927);

  String get _cardUrl {
    return "https://${widget.subdomain}.oneclickcard.in";
  }

  // --- HELPER 1: Capture Widget ---
  Future<Uint8List?> _capturePngBytes() async {
    try {
      RenderRepaintBoundary? boundary = _globalKey.currentContext
          ?.findRenderObject() as RenderRepaintBoundary?;

      if (boundary == null) return null;

      if (boundary.debugNeedsPaint) {
        await Future.delayed(const Duration(milliseconds: 20));
        return _capturePngBytes();
      }

      ui.Image image = await boundary.toImage(pixelRatio: 3.0);
      ByteData? byteData =
      await image.toByteData(format: ui.ImageByteFormat.png);
      return byteData!.buffer.asUint8List();
    } catch (e) {
      debugPrint("Capture Error: $e");
      return null;
    }
  }

  // --- HELPER 2: Save to Temp ---
  Future<String?> _saveToTempFile() async {
    Uint8List? pngBytes = await _capturePngBytes();
    if (pngBytes == null) return null;

    final directory = await getTemporaryDirectory();
    final filePath = '${directory.path}/qr_${widget.subdomain}.png';
    final file = File(filePath);
    await file.writeAsBytes(pngBytes);
    return filePath;
  }

  // 🔥 ACTION 1: Download
  Future<void> _saveQrToGallery() async {
    if (Platform.isAndroid) {
      await Permission.storage.request();
      await Permission.photos.request();
    }

    try {
      String? filePath = await _saveToTempFile();
      if (filePath == null) return;

      bool? success = await GallerySaver.saveImage(filePath, albumName: 'OneClickCard');

      if (mounted) {
        bool isSaved = success ?? false;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(isSaved
                ? "QR Code Saved to Gallery"
                : "Failed to save to Gallery ❌"),
            backgroundColor: isSaved ? Colors.green : Colors.red,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
            duration: const Duration(seconds: 1),
          ),
        );
      }
    } catch (e) {
      debugPrint("Gallery Save Error: $e");
    }
  }

  // 🔥 ACTION 2: Share
  Future<void> _shareQrImage() async {
    try {
      String? filePath = await _saveToTempFile();
      if (filePath == null) return;

      await Share.shareXFiles(
        [XFile(filePath)],
        text: 'Scan to visit my Digital Card: ${widget.title}\n$_cardUrl',
      );
    } catch (e) {
      debugPrint("Share Error: $e");
    }
  }

  @override
  Widget build(BuildContext context) {
    // Screen calculation
    final double screenWidth = MediaQuery.of(context).size.width;
    // Mobile par thoda margin rahega, badi screen par max 400 width
    final double dialogWidth = screenWidth > 400 ? 380 : screenWidth * 0.9;

    return Dialog(
      insetPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
      elevation: 0,
      backgroundColor: Colors.transparent,
      child: SingleChildScrollView(
        child: Container(
          width: dialogWidth,
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(20),

            //  UPDATE: Full Border (All Sides)
            border: Border.all(
              color: _goldColor, // Yellow Gold Color
              width: 1,        // 1.5px for better visibility
            ),

            boxShadow: const [
              BoxShadow(color: Colors.black26, blurRadius: 20, offset: Offset(0, 10))
            ],
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(18), // Slightly less than outer to fit border
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 24, 20, 24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [

                  // --- HEADER ---
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              "QR Code",
                              style: TextStyle(
                                fontSize: 22,
                                fontWeight: FontWeight.w800,
                                color: Colors.black87,
                                height: 1.1,
                              ),
                            ),
                            SizedBox(height: 4),
                            Text(
                              "Scan to connect instantly",
                              style: TextStyle(
                                  fontSize: 13,
                                  color: Colors.grey,
                                  fontWeight: FontWeight.w500
                              ),
                            ),
                          ],
                        ),
                      ),

                      // Close Button
                      InkWell(
                        onTap: () => Navigator.pop(context),
                        borderRadius: BorderRadius.circular(30),
                        child: Container(
                          padding: const EdgeInsets.all(6),
                          decoration: BoxDecoration(
                            color: Colors.grey.shade100,
                            shape: BoxShape.circle,
                          ),
                          child: Icon(Icons.close, color: Colors.red.shade500, size: 22),
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 25),

                  // --- QR CODE AREA ---
                  Center(
                    child: RepaintBoundary(
                      key: _globalKey,
                      child: Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: Colors.grey.shade300),
                          boxShadow: [
                            BoxShadow(
                              color: _goldColor.withOpacity(0.15),
                              blurRadius: 15,
                              spreadRadius: 2,
                              offset: const Offset(0, 5),
                            )
                          ],
                        ),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            QrImageView(
                              data: _cardUrl,
                              version: QrVersions.auto,
                              size: 200.0,
                              backgroundColor: Colors.white,
                              gapless: false,
                            ),
                            const SizedBox(height: 12),
                            Text(
                              widget.title,
                              style: const TextStyle(
                                  fontWeight: FontWeight.bold, fontSize: 15, color: Colors.black87),
                              textAlign: TextAlign.center,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                            ),
                            const SizedBox(height: 6),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                              decoration: BoxDecoration(
                                  color: Colors.grey.shade100,
                                  borderRadius: BorderRadius.circular(8)
                              ),
                              child: Text(
                                "oneclickcard.in",
                                style: TextStyle(color: Colors.grey.shade600, fontSize: 11, fontWeight: FontWeight.bold),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(height: 30),

                  // --- BUTTONS ---
                  Row(
                    children: [
                      // Save Button
                      Expanded(
                        child: SizedBox(
                          height: 48,
                          child: OutlinedButton.icon(
                            onPressed: _saveQrToGallery,
                            icon: const Icon(Icons.download_rounded, color: Colors.black87, size: 20),
                            label: const Text(
                              "Save",
                              style: TextStyle(color: Colors.black87, fontWeight: FontWeight.bold, fontSize: 15),
                            ),
                            style: OutlinedButton.styleFrom(
                              side: BorderSide(color: Color(0xFFFFD927), width: 1.5),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                              padding: EdgeInsets.zero,
                            ),
                          ),
                        ),
                      ),

                      const SizedBox(width: 12),

                      // Share Button
                      Expanded(
                        child: SizedBox(
                          height: 48,
                          child: ElevatedButton.icon(
                            onPressed: _shareQrImage,
                            icon: const Icon(Icons.share, color: Colors.black, size: 20),
                            label: const Text(
                              "Share",
                              style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold, fontSize: 15),
                            ),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: _goldColor,
                              foregroundColor: Colors.black,
                              side: BorderSide(color: Color(0xFF222020), width: 1),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                              elevation: 4,
                              shadowColor: _goldColor.withOpacity(0.4),
                              padding: EdgeInsets.zero,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}