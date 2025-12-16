import 'dart:io';

import 'package:flutter/material.dart';

class ContentPreviewScreen extends StatelessWidget {
  final String businessName;
  final String address;
  final String mobile;
  final String email;
  final List<Map<String, dynamic>> aboutGroups;
  final List<Map<String, dynamic>> serviceGroups;

  // ✨ NEW: Colors accept karega
  final Color websiteBackgroundColor;
  final Color websiteAccentColor;

  // ✨ NEW: Owner Image Parameter
  final File? ownerImage;

  const ContentPreviewScreen({
    super.key,
    required this.businessName,
    required this.address,
    required this.mobile,
    required this.email,
    required this.aboutGroups,
    required this.serviceGroups,
    // ✨ NEW Parameters
    this.websiteBackgroundColor = const Color(0xFF3E1C0A), // Default Maroon
    this.websiteAccentColor = const Color(0xFFFFD700),     // Default Gold
    // ✨ NEW
    this.ownerImage,

  });

  @override
  Widget build(BuildContext context) {
    // Colors from your previous request
    // ✨ UPDATED: Use passed colors
    final backgroundColor = websiteBackgroundColor;
    final goldColor = websiteAccentColor;
    final whiteColor = Colors.white; // Text hamesha white rakhenge contrast ke liye
    final displayName = businessName.isNotEmpty ? businessName : "Your Business";

    return Scaffold(
      appBar: AppBar(
        title: const Text("Website Preview"),
        backgroundColor: backgroundColor,
        foregroundColor: goldColor,
      ),
      body: SingleChildScrollView(
          child: Container(
        color: backgroundColor,
        padding: const EdgeInsets.all(16.0),
        constraints: BoxConstraints(
            minHeight: MediaQuery.of(context)
                .size
                .height), // Ensure full height background
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          // --- HEADER: ABOUT US ---
          if (aboutGroups.isNotEmpty) ...[
            Center(
              child: Column(
                children: [
                  Text(
                    "ABOUT US",
                    style: TextStyle(
                      color: whiteColor,
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                      decoration: TextDecoration.underline,
                    ),
                  ),
                  const SizedBox(height: 5),
                  Container(height: 3, width: 60, color: goldColor),
                ],
              ),
            ),
            const SizedBox(height: 20),

            // ✨ NEW: Display Owner Image in Web Preview
            if (ownerImage != null)
              Center(
                child: Container(
                  margin: const EdgeInsets.only(bottom: 20),
                  height: 120,
                  width: 120,
                  decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(color: goldColor, width: 3),
                      image: DecorationImage(
                        image: FileImage(ownerImage!),
                        fit: BoxFit.cover,
                      ),
                      boxShadow: [
                        BoxShadow(color: Colors.black.withOpacity(0.3), blurRadius: 10, spreadRadius: 2)
                      ]
                  ),
                ),
              ),

            // Dynamic About Sections
            ...aboutGroups.map((group) => Padding(
                  padding: const EdgeInsets.only(bottom: 16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // ✨ FIX: (group["heading"] as String)
                      if ((group["heading"] as String).isNotEmpty)
                        Text(
                          group["heading"] as String, // Cast here too
                          style: TextStyle(
                              color: whiteColor,
                              fontSize: 18,
                              fontWeight: FontWeight.bold),
                        ),
                      const SizedBox(height: 8),
                      // Content as bullet point
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text("• ",
                              style:
                                  TextStyle(color: whiteColor, fontSize: 16)),
                          Expanded(
                            child: Text(
                              // ✨ FIX: (group["content"] as String)
                              (group["content"] as String)
                                  .replaceAll('{name}', displayName),
                              style: TextStyle(
                                  color: whiteColor, fontSize: 15, height: 1.4),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                )),
          ],

          const SizedBox(height: 20),
          const Divider(color: Colors.white24),
          const SizedBox(height: 20),

          // --- CONTACT INFO ---
          // if (address.isNotEmpty)
          //   _buildContactRow(
          //       Icons.location_on, "Location:", address, goldColor),
          // if (mobile.isNotEmpty)
          //   _buildContactRow(Icons.call, "Call:", mobile, goldColor),
          // if (email.isNotEmpty)
          //   _buildContactRow(Icons.email, "Email:", email, goldColor),

          const SizedBox(height: 40),
          const Divider(color: Colors.white24),
          const SizedBox(height: 20),

          // --- HEADER: SERVICES ---
          if (serviceGroups.isNotEmpty) ...[
            Center(
              child: Column(
                children: [
                  Text(
                    "SERVICES",
                    style: TextStyle(
                        color: whiteColor,
                        fontSize: 22,
                        fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 5),
                  Container(height: 3, width: 60, color: goldColor),
                ],
              ),
            ),
            const SizedBox(height: 20),

            // Dynamic Services
            ...serviceGroups.map((group) => Padding(
                  padding: const EdgeInsets.only(bottom: 20.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          const Text("💎 ", style: TextStyle(fontSize: 18)),
                          Expanded(
                            child: Text(
                              // ✨ FIX: (group["heading"] as String)
                              (group["heading"] as String)
                                  .replaceAll('{name}', displayName),
                              style: TextStyle(
                                  color: whiteColor,
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      // Service Items
                      // ✨ FIX: (group["items"] as List<String>) - List casting jaruri hai
                      ...(group["items"] as List<String>).map((item) => Padding(
                            padding:
                                const EdgeInsets.only(bottom: 6.0, left: 10),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text("• ",
                                    style: TextStyle(
                                        color: whiteColor, fontSize: 16)),
                                Expanded(
                                  child: Text(
                                    item,
                                    style: TextStyle(
                                        color: whiteColor, fontSize: 15),
                                  ),
                                ),
                              ],
                            ),
                          )),
                    ],
                  ),
                )),
          ],
        ]),
      )),
    );
  }

  Widget _buildContactRow(
      IconData icon, String label, String value, Color color) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: Colors.pinkAccent, size: 20),
          const SizedBox(width: 8),
          Expanded(
            child: RichText(
              text: TextSpan(
                style: const TextStyle(fontSize: 15, height: 1.4),
                children: [
                  TextSpan(
                      text: "$label ",
                      style:
                          TextStyle(color: color, fontWeight: FontWeight.bold)),
                  TextSpan(
                      text: value,
                      style: TextStyle(color: color.withOpacity(0.8))),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
