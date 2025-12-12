// main.dart (या qr_popup.dart)
import 'dart:typed_data';
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:qr_flutter/qr_flutter.dart'; // QR Code बनाने के लिए
import 'package:permission_handler/permission_handler.dart'; // परमिशन मांगने के लिए
import 'package:fluttertoast/fluttertoast.dart'; // मैसेज दिखाने के लिए (Toast)

// --- मुख्य QR पॉपअप विजेट ---

class QrPopupWidget extends StatefulWidget {
  final String userName;
  final String userTitle;
  final String userCompany;
  final String cardUrl;

  const QrPopupWidget({
    Key? key,
    required this.userName,
    required this.userTitle,
    required this.userCompany,
    required this.cardUrl,
  }) : super(key: key);

  @override
  State<QrPopupWidget> createState() => _QrPopupWidgetState();
}

class _QrPopupWidgetState extends State<QrPopupWidget> {
  final GlobalKey _qrKey = GlobalKey();

  // QR कोड डाउनलोड करने का फ़ंक्शन
  Future<void> _downloadQRCode() async {
    try {
      var status = await Permission.storage.request();
      if (status.isGranted) {
        RenderRepaintBoundary boundary =
        _qrKey.currentContext!.findRenderObject() as RenderRepaintBoundary;
        ui.Image image = await boundary.toImage(pixelRatio: 3.0);
        ByteData? byteData =
        await image.toByteData(format: ui.ImageByteFormat.png);
        Uint8List pngBytes = byteData!.buffer.asUint8List();

      } else if (status.isDenied) {
        _showToast("Storage permission is required to download.");
      } else if (status.isPermanentlyDenied) {
        openAppSettings();
      }
    } catch (e) {
      _showToast("An error occurred: $e");
    }
  }

  void _showToast(String message) {
    Fluttertoast.showToast(
      msg: message,
      toastLength: Toast.LENGTH_SHORT,
      gravity: ToastGravity.BOTTOM,
      backgroundColor: Colors.black54,
      textColor: Colors.white,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20.0),
      ),
      elevation: 0,
      backgroundColor: Colors.transparent,
      child: Container(
        padding: const EdgeInsets.all(20.0),
        decoration: BoxDecoration(
          color: Colors.white,
          shape: BoxShape.rectangle,
          borderRadius: BorderRadius.circular(20.0),
          boxShadow: const [
            BoxShadow(
              color: Colors.black26,
              blurRadius: 10.0,
              offset: Offset(0.0, 10.0),
            ),
          ],
        ),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    "QR Code",
                    style: TextStyle(
                      fontSize: 20.0,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.close),
                    onPressed: () {
                      Navigator.of(context).pop();
                    },
                  ),
                ],
              ),
              const Text(
                "Scan to view digital card",
                style: TextStyle(color: Colors.grey),
              ),
              const SizedBox(height: 15),
              Container(
                padding: const EdgeInsets.all(24.0),
                decoration: BoxDecoration(
                  color: const Color(0xFFFFFBEF),
                  borderRadius: BorderRadius.circular(16.0),
                  border: Border.all(color: Colors.grey.shade300, width: 1),
                ),
                child: Column(
                  children: [
                    Text(
                      widget.userName,
                      style: const TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                        color: Colors.black,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      widget.userTitle,
                      style: const TextStyle(
                        fontSize: 16,
                        color: Colors.black54,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      widget.userCompany,
                      style: const TextStyle(
                        fontSize: 16,
                        color: Colors.orange,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    const SizedBox(height: 20),
                    RepaintBoundary(
                      key: _qrKey,
                      child: Container(
                        color: Colors.white,
                        child: QrImageView(
                          data: widget.cardUrl,
                          version: QrVersions.auto,
                          size: 200.0,
                          gapless: false,
                        ),
                      ),
                    ),
                    const SizedBox(height: 20),
                    const Text(
                      "Card Link:",
                      style: TextStyle(color: Colors.black54),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      widget.cardUrl,
                      style: const TextStyle(
                        color: Colors.blue,
                        decoration: TextDecoration.underline,
                        fontSize: 12,
                      ),
                    ),
                    const SizedBox(height: 24),
                    ElevatedButton.icon(
                      icon: const Icon(Icons.download, color: Colors.black),
                      label: const Text(
                        "Download QR Code",
                        style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold),
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFFFFD100),
                        minimumSize: const Size(double.infinity, 50),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(30.0),
                        ),
                        elevation: 2,
                      ),
                      onPressed: _downloadQRCode,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              const Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  "How to use:",
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                ),
              ),
              const SizedBox(height: 10),
              _buildHowToUseItem("Share QR code on social media"),
              _buildHowToUseItem("Print on business cards"),
              _buildHowToUseItem("Use in email signatures"),
              _buildHowToUseItem("Display at events or conferences"),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHowToUseItem(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8.0),
      child: Row(
        children: [
          const Icon(
            Icons.circle,
            size: 6,
            color: Colors.grey,
          ),
          const SizedBox(width: 10),
          Text(
            text,
            style: const TextStyle(color: Colors.black54, fontSize: 14),
          ),
        ],
      ),
    );
  }
}