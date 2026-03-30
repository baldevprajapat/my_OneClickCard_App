import 'package:flutter/material.dart';
import 'package:flutter/services.dart'; // Status bar styling ke liye
import 'package:shared_preferences/shared_preferences.dart';
import 'package:visiting_card/screens/splash_screen.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({Key? key}) : super(key: key);

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final PageController _pageController = PageController();
  int _currentIndex = 0;

  // 👇 YAHAN APNI IMAGES KA EXACT BACKGROUND COLOR CODE DALEIN
  // 0xFF ke baad apna 6-digit hex code likhein (e.g., 0xFFEFEFEF)
  final Color bgColor = const Color(0xFFFFFDFD);

  // 👇 Data: Sirf image paths
  final List<String> _onboardingImages = [
    "assets/app tour/business card 1.jpeg",
    "assets/app tour/customize card 2.jpeg",
    "assets/app tour/physical nfc card 3.jpeg",
    "assets/app tour/qr code scan 4.jpeg",
  ];

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  // 👇 Logic: Flag save karein aur aage badhein
  Future<void> _finishOnboarding() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('onboarding_seen', true);

    if (!mounted) return;

    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (_) => const SplashScreen()),
    );
  }

  // 👇 Logic: Next Page ya Finish
  void _nextPage() {
    if (_currentIndex < _onboardingImages.length - 1) {
      _pageController.nextPage(
        duration: const Duration(milliseconds: 500),
        curve: Curves.easeOutQuart, // Smooth animation
      );
    } else {
      _finishOnboarding();
    }
  }

  @override
  Widget build(BuildContext context) {
    // Status bar ko transparent banayein
    SystemChrome.setSystemUIOverlayStyle(SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.dark,
      systemNavigationBarColor: bgColor, // Bottom nav bar color bhi same rahe
      systemNavigationBarIconBrightness: Brightness.dark,
    ));

    return Scaffold(
      backgroundColor: bgColor, // 👈 Background color yahan apply hua hai
      body: SafeArea(
        child: Column(
          children: [
            // ---------------------------------------------
            // LAYER 1: IMAGES (Thoda zoom kiya gaya hai)
            // ---------------------------------------------
            Expanded(
              child: PageView.builder(
                controller: _pageController,
                itemCount: _onboardingImages.length,
                onPageChanged: (index) {
                  setState(() => _currentIndex = index);
                },
                itemBuilder: (context, index) {
                  return Padding(
                    // 👈 Padding 40 se 16 ki hai taaki image zoom hoke badi dikhe
                    padding: const EdgeInsets.all(1.0),
                    child: Image.asset(
                      _onboardingImages[index],
                      fit: BoxFit.contain, // 'contain' se image bina crop hue fit hogi
                      width: double.infinity,
                    ),
                  );
                },
              ),
            ),

            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 18.0),
              child: SizedBox(
                height: 60, // Bottom bar ki height fix ki hai proper alignment ke liye
                child: Stack(
                  children: [
                    // 🔹 Left Side: Skip Button
                    Align(
                      alignment: Alignment.centerLeft,
                      child: _currentIndex != _onboardingImages.length - 1
                          ? TextButton(
                        onPressed: _finishOnboarding,
                        style: TextButton.styleFrom(
                          padding: EdgeInsets.zero,
                          alignment: Alignment.centerLeft,
                        ),
                        child: const Text(
                          "Skip",
                          style: TextStyle(
                            color: Colors.black26,
                            fontWeight: FontWeight.w600,
                            fontSize: 15,
                          ),
                        ),
                      )
                          : const SizedBox.shrink(),
                    ),

                    // 🔹 Center: Page Indicators (Dots)
                    Align(
                      alignment: Alignment.center,
                      child: Row(
                        mainAxisSize: MainAxisSize.min, // Yeh Row ko center mein rakhega
                        children: List.generate(
                          _onboardingImages.length,
                              (index) => AnimatedContainer(
                            duration: const Duration(milliseconds: 300),
                            margin: const EdgeInsets.symmetric(horizontal: 4),
                            height: 6.0,
                            width: _currentIndex == index ? 18 : 8, // Active dot expand hogi
                            decoration: BoxDecoration(
                              color: _currentIndex == index
                                  ? Color(0xFFFFD701) // Active color
                                  : Colors.black26, // Inactive color
                              borderRadius: BorderRadius.circular(4),
                            ),
                          ),
                        ),
                      ),
                    ),

                    // 🔹 Right Side: Sirf Icon wala Button
                    Align(
                      alignment: Alignment.centerRight,
                      child: ElevatedButton(
                        onPressed: _nextPage,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Color(0xFFFFD701), // Industrial Black
                          foregroundColor: Colors.white,
                          shape: const CircleBorder(), // 👈 Gol shape button ke liye
                          padding: const EdgeInsets.all(16.0), // Padding for proper circle
                          elevation: 1.5, // Flat aur clean look ke liye
                          shadowColor: Colors.yellow
                        ),
                        child: Icon(
                          _currentIndex == _onboardingImages.length - 1
                              ? Icons.check
                              : Icons.arrow_forward_rounded,
                          color: Colors.black87,
                          size: 22.0, // Icon size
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
    );
  }
}