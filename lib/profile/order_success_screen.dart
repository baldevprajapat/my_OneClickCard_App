import 'package:flutter/material.dart';
import 'package:lottie/lottie.dart';
import 'package:visiting_card/profile/profile_screeen.dart';

class OrderSuccessScreen extends StatelessWidget {
  const OrderSuccessScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Stack(
          children: [
            // 🎉 MAIN CONTENT CENTERED
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24.0),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  // 1. Success Animation
                  Center(
                    child: Lottie.network(
                      'https://lottie.host/2405fc91-14fe-48e7-943a-8044547976f8/r2Zvu8e8tN.json',
                      width: 200,
                      height: 200,
                      repeat: false,
                      errorBuilder: (context, error, stackTrace) {
                        return const Icon(
                          Icons.check_circle,
                          color: Colors.green,
                          size: 100,
                        );
                      },
                    ),
                  ),

                  const SizedBox(height: 25.0),

                  // 2. Success Title
                  const Text(
                    "Payment Successful!",
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: Colors.black87,
                    ),
                  ),
                  const SizedBox(height: 12),

                  // 3. Subtitle / Message
                  Text(
                    "Your NFC Card order has been placed successfully. We will ship it soon.",
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 16,
                      color: Colors.grey[600],
                      height: 1.4,
                    ),
                  ),

                  const SizedBox(height: 20),

                  // 4. Order ID / Reference (Optional visual touch)
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    decoration: BoxDecoration(
                      color: Colors.green.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: const Text(
                      "Status: Confirmed",
                      style: TextStyle(
                          color: Colors.green, fontWeight: FontWeight.bold),
                    ),
                  ),

                  const SizedBox(height: 50),

                  // 5. Bottom Button (Go Back)
                  SizedBox(
                    width: double.infinity,
                    height: 50,
                    child: ElevatedButton(
                      onPressed: () {
                        // Close this screen and go back to Profile/Home
                        Navigator.pop(
                          context,
                          const ProfileScreen(),
                        );
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor:
                            const Color(0xFFFFD701), // Theme Yellow
                        foregroundColor: Colors.black,
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12)),
                        elevation: 0,
                      ),
                      child: const Text("Back to Profile",
                          style: TextStyle(
                              fontSize: 16, fontWeight: FontWeight.bold)),
                    ),
                  ),
                ],
              ),
            ),

            // // ❌ TOP CROSS BUTTON (To Close Screen)
            // Positioned(
            //   top: 20,
            //   right: 20,
            //   child: IconButton(
            //     onPressed: () {
            //       Navigator.pop(context,
            //         const ProfileScreen(),
            //       );
            //     },
            //     icon: Container(
            //       padding: const EdgeInsets.all(8),
            //       decoration: BoxDecoration(
            //         color: Colors.grey[100],
            //         shape: BoxShape.circle,
            //       ),
            //       child: const Icon(Icons.close, color: Colors.black87, size: 24),
            //     ),
            //   ),
            // ),
          ],
        ),
      ),
    );
  }
}
