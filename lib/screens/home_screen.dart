import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:visiting_card/cards/crad_live_preview.dart';
import 'package:visiting_card/features%20screen/card_profile_Form.dart';
import 'package:visiting_card/SnackbarPro/app_snackbar.dart' as snack;
import 'package:visiting_card/insights/insights_screen.dart'  ;
import 'package:visiting_card/profile/profile_screeen.dart';
import 'dart:ui';
import 'package:visiting_card/screens/enquiry_screen.dart';
import 'package:visiting_card/media/media_uploads_screen.dart';
import 'package:visiting_card/cards/my_cards_screen.dart';
import 'dart:io';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:visiting_card/services/api_service.dart';
import 'package:share_plus/share_plus.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key, this.initialIndex = 0});
  final int initialIndex;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  // ✅ NEW: API Service aur Image Variable
  final ApiService _apiService = ApiService();
  String? _profileImageUrl; // Yahan server ki image URL aayeg
  String? _userName; // ✅ NEW: Name ke liye

  Map<String, dynamic>? _profileData; // Will store data from form

  String TotalViews = "0";
  String TotalShares = "0";
  bool isHomeStatsLoading = true;

  String? _mainCardId;
  String? _mainCardSubdomain;
  String? _mainCardTitle;

  int _selectedIndex = 0;

  // new payment variables
  String _planName = "Loading...";
  String _planPrice = "";
  String _nextBilling = "Loading...";
  bool _isPlanActive = false;
  bool _isPlanLoading = true;

  @override
  void initState() {
    super.initState();
    _selectedIndex = widget.initialIndex;
    _fetchHeaderData(); // Function call
    _fetchHomeInsights();
    _fetchPlanDetails();
  }

  void _onItemTapped(int index) {
    setState(() {
      _selectedIndex = index;
    });
  }
 // new function for payment Status
  Future<void> _fetchPlanDetails() async {
    try {
      final response = await ApiService.fetchActivePlan();

      if (mounted) {
        setState(() {
          if (response['status'] == true && response['data'] != null) {
            // Agar Active Plan mil gaya
            final data = response['data'];
            _planName = data['plan_name']?.toString() ?? 'Premium Plan'.tr();

            // Amount format (if null, show blank)
            _planPrice = data['amount'] != null && data['amount'].toString() != "0"
                ? '₹${data['amount']}'
                : 'Free';

            _isPlanActive = data['card_status'] == 'active';

            // Expire Date Formatting (e.g., 2026-11-16 to Nov 16, 2026)
            if (data['expiry_date'] != null) {
              try {
                DateTime parsedDate = DateTime.parse(data['expiry_date'].toString());
                // DateFormat ke liye top par import hona chahiye: import 'package:intl/intl.dart';
                _nextBilling = DateFormat('MMM dd, yyyy').format(parsedDate);
              } catch (e) {
                _nextBilling = data['expiry_date'].toString().split(' ')[0]; // Fallback
              }
            } else {
              _nextBilling = 'N/A';
            }
          } else {
            // Agar koi active plan nahi hai
            _planName = 'No Active Plan'.tr();
            _planPrice = '₹0';
            _nextBilling = '--';
            _isPlanActive = false;
          }
          _isPlanLoading = false;
        });
      }
    } catch (e) {
      debugPrint("Error fetching plan details: $e");
      if (mounted) setState(() => _isPlanLoading = false);
    }
  }

  // ✅ UPDATE: Function to fetch Views and Shares
  Future<void> _fetchHomeInsights() async {
    try {
      // 1. Fetch User Cards to get ID
      final cardResponse = await ApiService.fetchUserCards();

      if (cardResponse['status'] == true && cardResponse['data'] != null) {
        List<dynamic> cards = cardResponse['data'];

        if (cards.isNotEmpty) {
          if (mounted) {
            setState(() {
              _mainCardId = cards[0]['id'].toString();
              _mainCardSubdomain = cards[0]['subdomain']?.toString() ?? "";
              _mainCardTitle =
                  cards[0]['title']?.toString() ?? "My Digital Card";
            });
          }

          // Use the first card ID
          String cardId = cards[0]['id'].toString();

          // 2. Fetch Insights for that card
          final insightResponse = await ApiService.fetchCardInsights(cardId);

          if (insightResponse['status'] == true &&
              insightResponse['data'] != null) {
            final data = insightResponse['data'];

            if (mounted) {
              setState(() {
                TotalViews = data['views']?.toString() ?? "0";
                TotalShares = data['shares']?.toString() ?? "0";
                isHomeStatsLoading = false;
              });
            }
          }
        } else {
          if (mounted) setState(() => isHomeStatsLoading = false);
        }
      } else {
        if (mounted) setState(() => isHomeStatsLoading = false);
      }
    } catch (e) {
      debugPrint("Error fetching home stats: $e");
      if (mounted) setState(() => isHomeStatsLoading = false);
    }
  }

  // ✅ NEW: Data Fetch Function (Same as ProfileScreen)
  // Is function ko replace karein
  Future<void> _fetchHeaderData() async {
    try {
      SharedPreferences prefs = await SharedPreferences.getInstance();
      String? userId = prefs.getString('user_id');
      String? token = prefs.getString('auth_token');

      if (userId != null && token != null) {
        final response = await _apiService.getUserProfile(userId, token);

        if (response['status'] == true) {
          var data = response['data'];

          setState(() {
            // 1. ✅ NAME SET KAREIN (PHP key check kar lena 'full_name' ya 'name')
            _userName = data['full_name'] ?? data['name'] ?? 'User';

            // 2. IMAGE SET KAREIN (Ye purana logic hai)
            var tempImage = data['profile_pic'];
            if (tempImage != null && tempImage.toString().isNotEmpty) {
              String imgString = tempImage.toString();
              if (!imgString.startsWith('http')) {
                _profileImageUrl =
                    "http://oneclickcard.in/api/uploads/$imgString";
              } else {
                _profileImageUrl = imgString;
              }
            }
            // 3. ✅ NEW: MAIN CARD DATA UPDATE (Taaki "Robert Downy" na dikhe)
            _profileData = {
              'fullName': data['full_name'] ?? data['name'],
              'jobTitle': data['job_title'] ?? data['designation'],
              'company': data['business_name'] ?? data['company'],
              'email': data['email'],
              'phone': data['mobile_number'] ?? data['phone'],
              // Image path ka logic alag hai, wo hum _profileImageUrl se handle kar rahe hain
            };
          });
        }
      }
    } catch (e) {
      debugPrint("Error fetching home data: $e");
    }
  }

  // Add a button anywhere in HomeScreen to open FormScreen
  void _openFormScreen() async {
    final result = await Navigator.pushNamed(context, '/form');

    if (result != null) {
      setState(() {
        _profileData = Map<String, dynamic>.from(result as Map);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    // adding a new page to the list
    List<Widget> pages = [
      _buildHomeTab(), // Home tab
      const MediaUploadsScreen(), // Uploads tab
      MyCardsScreen(), //card section
      InsightsScreen(),
      ProfileScreen(),
      _buildPlaceholderScreen('Profile'), // Profile tab
    ];
    return Scaffold(
      appBar: _selectedIndex == 0
          ? AppBar(
              automaticallyImplyLeading: false,
              flexibleSpace: SafeArea(
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 5.0, vertical: 3.0),
                  child: Row(
                    children: [
                      // Avatar with orange gradient border
                      Container(
                        width: 60,
                        height: 60,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          gradient: const LinearGradient(
                            colors: [
                              const Color(0xFFFFD927),
                              const Color(0xFFFFD927),
                            ],
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                          ),
                        ),
                        // UPDATED CODE START HERE
                        padding: const EdgeInsets.all(1.5),
                        child: CircleAvatar(
                          backgroundColor:
                              Colors.grey[200], // Loading background
                          backgroundImage: _profileImageUrl != null
                              ? NetworkImage(
                                  _profileImageUrl!) // 1. Server Image
                              : const NetworkImage('https://i.pravatar.cc/300')
                                  as ImageProvider, // 2. Default/Fallback

                          // Optional: Agar Network Image load hone mein error aaye to icon dikhaye
                          onBackgroundImageError: (_, __) {
                            // Error handling logic (chaho to rakho)
                          },
                        ),
                      ),
                      const SizedBox(width: 8.0),
                      // Greeting and name
                      Expanded(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              (() {
                                final now = DateTime.now().toLocal();
                                final hour = now.hour;
                                if (hour >= 5 && hour < 12) {
                                  return 'Good Morning'.tr();
                                } else if (hour >= 12 && hour < 17) {
                                  return 'Good Afternoon'.tr();
                                } else {
                                  return 'Good Evening'.tr();
                                }
                              })(),
                              style: const TextStyle(
                                color: Color(0xFFE57C23),
                                fontWeight: FontWeight.w900,
                                fontSize: 14,
                              ),
                            ),
                            const SizedBox(height: 0),
                            // 👇 YAHAN CHANGE KIYA HAI
                            Text(
                              // Agar _userName null hai to "User" dikhaye, nahi to API wala naam dikhaye
                              "${'hi'.tr()}, ${_userName ?? 'User'}",
                              style: const TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.w600,
                                color: Colors.black87,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              actions: [
                // 👇 LANGUAGE CHANGE BUTTON (Easy Localization)
                PopupMenuButton<String>(
                  offset: const Offset(
                      0, 45), // Menu को बटन के थोड़ा नीचे खोलने के लिए
                  elevation: 2,
                  color: Colors.amberAccent.shade100,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(
                        16), // Popup Menu के कोने गोल करने के लिए
                  ),
                  tooltip: 'change_language'.tr(),

                  // 👇 MAIN DESIGN YAHAN HAI
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 5.5, vertical: 5.0),
                    decoration: BoxDecoration(
                      color: Colors.white, // Background Color
                      borderRadius:
                          BorderRadius.circular(30), // Pill Shape (gol kone)
                      border: Border.all(
                          color: Colors.black, width: 1.2), // Black Border
                    ),
                    child: Row(
                      mainAxisSize:
                          MainAxisSize.min, // Jitni jagah chahiye utni hi lega
                      children: [
                        // 1. Globe Icon
                        const Icon(Icons.language,
                            color: Colors.black, size: 20),

                        const SizedBox(width: 3), // Gap

                        // 2. Current Language Name (Logic to show selected name)
                        Text(
                          context.locale.languageCode == 'en'
                              ? "English"
                              : context.locale.languageCode == 'hi'
                                  ? "हिंदी"
                                  : "मारवाड़ी",
                          style: const TextStyle(
                            color: Colors.black,
                            fontWeight: FontWeight.w600,
                            fontSize: 11,
                          ),
                        ),

                        const SizedBox(width: 0), // Gap

                        // 3. Down Arrow Icon
                        const Icon(Icons.keyboard_arrow_down_rounded,
                            color: Colors.black87, size: 20),
                      ],
                    ),
                  ),

                  // 👇 Selection Logic (Same as yours)
                  onSelected: (String value) {
                    if (value == 'en') context.setLocale(const Locale('en'));
                    if (value == 'hi') context.setLocale(const Locale('hi'));
                    //if (value == 'raj') context.setLocale(const Locale('raj'));
                  },

                  // 👇 Menu Items
                  itemBuilder: (BuildContext context) {
                    String currentLang = context.locale.languageCode;
                    return [
                      PopupMenuItem(
                        value: 'en',
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text("English", style: TextStyle(fontWeight: FontWeight.w600, fontSize: 14)),
                            // ✨ NEW: Agar ye language selected hai, toh Golden Checkmark dikhaye
                            if (currentLang == 'en')
                              const Icon(Icons.check_circle_rounded, color: Colors.green, size: 20),
                          ],
                        ),
                      ),
                      const PopupMenuDivider(
                        height: 1,
                        thickness: 0.4,
                        color: Colors.grey,
                        indent: 10,
                        endIndent: 10,
                      ),
                      PopupMenuItem(
                        value: 'hi',
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text("हिंदी", style: TextStyle(fontWeight: FontWeight.w600, fontSize: 14)),
                            // ✨ NEW: Agar ye language selected hai, toh Golden Checkmark dikhaye
                            if (currentLang == 'hi')
                              const Icon(Icons.check_circle_rounded, color: Colors.green, size: 20),
                          ],
                        ),
                      )
                    ];
                  },
                ),

                const SizedBox(width: 8.0),

                GestureDetector(
                  onTap: () {
                    _openFormScreen();
                  },
                  child: const Padding(
                    padding: EdgeInsets.fromLTRB(0, 0, 15, 0),
                    child: Icon(Icons.ios_share_outlined),
                  ),
                ),
              ],
              elevation: 0.1,
              shadowColor: const Color(0xFFFFD927),
              backgroundColor: Colors.white,
              foregroundColor: Colors.black,
            )
          : null,
      body: pages[_selectedIndex],
      bottomNavigationBar: _buildBottomNavBar(),
    );
  }

  // Home Tab
  Widget _buildHomeTab() {
    return RefreshIndicator(
      onRefresh: () async {
        await _fetchHeaderData();
        await _fetchHomeInsights();
        await _fetchPlanDetails();
      },
      color: const Color(0xFFFFD927),
      backgroundColor: Colors.white,
      child: SafeArea(
        child: SingleChildScrollView(
          physics:
              const AlwaysScrollableScrollPhysics(), // Important for scroll
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildMainCard(),
              const SizedBox(height: 20),
              _buildCardOptions(),
              const SizedBox(height: 20),
              buildHomeDashboardCards(context),
              const SizedBox(height: 20),
              _buildbuttonSection(),
            ],
          ),
        ),
      ),
    );
  }

  // Main Card
  Widget _buildMainCard() {
    final name = _profileData?['fullName'] ?? 'Robert Downy'.tr();
    final jobTitle = _profileData?['jobTitle'] ?? 'Ai & Ml Developer'.tr();
    final company = _profileData?['company'] ?? 'Software Company'.tr();
    final email = _profileData?['email'] ?? 'Robert@gmail.com';
    final phone = _profileData?['phone'] ?? '9890315632';
    final imagePath = _profileData?['profileImagePath'];

    return Container(
      // ✅ Change 1: Clip behavior add kiya taaki watermark card ke bahar na nikle
      clipBehavior: Clip.hardEdge,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20.0),
        border: Border.all(color: const Color(0xFFFFDB1D), width: 1.1),
        // Same purana gradient
        gradient: const LinearGradient(
          colors: [
            Color(0xFFFFFCF4),
            Color(0xFFFDE4BB),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          stops: [0.2, 1.0],
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.2),
            spreadRadius: 2,
            blurRadius: 8,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Stack(
        children: [
          // Main Content (Padding yahan shift kiya hai)
          // ---------------------------------------------------------
          Padding(
            padding: const EdgeInsets.all(20.0),
            child: Column(
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            name,
                            style: const TextStyle(
                              fontSize: 22,
                              fontWeight: FontWeight.bold,
                              color: Colors.black87,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            jobTitle,
                            style: TextStyle(
                                fontSize: 16, color: Colors.grey[800]),
                          ),
                          const SizedBox(height: 6), // Thoda gap badhaya

                          // ✅ Change 3: Company Name with Background
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 10, vertical: 4),
                            decoration: BoxDecoration(
                              color: const Color(0xFFFFF59D)
                                  .withOpacity(0.3), // Light Yellow Background
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Text(
                              company,
                              style: const TextStyle(
                                fontSize: 14.4,
                                color: Color(
                                    0xFFE6C200), // Darker Gold/Yellow Text
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),

                          const SizedBox(height: 25),
                          _buildContactInfo(Icons.phone, phone),
                          const SizedBox(height: 8),
                          _buildContactInfo(Icons.email, email),
                          //const SizedBox(height: 8),
                          //_buildContactInfo(Icons.business_center_outlined, company),
                        ],
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: const Color(0xFFFFD700),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Icon(
                        Icons.qr_code_2_rounded,
                        color: Colors.black,
                        size: 45.0,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                Row(
                  children: [
                    Expanded(
                      child: ElevatedButton.icon(
                        onPressed: () {
                          // 1. Same early-exit validation logic as Share button
                          if (_mainCardSubdomain == null ||
                              _mainCardSubdomain!.isEmpty ||
                              _mainCardSubdomain == "null" ||
                              _mainCardId == null) {
                            snack.AppSnackBar.show(
                              context,
                              message: "Please activate your card to continue",
                              type: snack.ContentType.warning,
                            );
                            return; // Pura code yahan ruk jayega agar card nahi hai
                          }
                          // 2. Real View Card Call (Agar condition pass ho gayi)
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => CardLivePreviewPopup(
                                cardId: _mainCardId!,
                                subdomain: _mainCardSubdomain!,
                                title: _mainCardTitle ?? 'My Card',
                              ),
                            ),
                          );
                        },
                        icon: const Icon(Icons.visibility_outlined,
                            color: Colors.black),
                        label: Text(
                          'View Full Card'.tr(),
                          style: const TextStyle(
                              color: Colors.black, fontWeight: FontWeight.bold),
                        ),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFFFFD700),
                          padding: const EdgeInsets.symmetric(vertical: 12),
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12)),
                          elevation: 2,
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: OutlinedButton.icon(
                        // 👇 YAHAN SE CHANGES HAIN 2: Share Button Logic added
                        onPressed: () {
                          if (_mainCardSubdomain == null ||
                              _mainCardSubdomain!.isEmpty ||
                              _mainCardSubdomain == "null") {
                            snack.AppSnackBar.show(
                              context,
                              message: "Please activate your card to continue",
                              type: snack.ContentType.warning,
                            );
                            return;
                          }
                          // Real Share Call
                          String shareUrl =
                              "https://$_mainCardSubdomain.oneclickcard.in";
                          Share.share(
                              'Check out my Digital Business Card:\n$shareUrl');
                        },
                        // ☝️ YAHAN TAK CHANGES HAIN 2
                        icon: const Icon(Icons.share_outlined,
                            color: Color(0xFFFFDB1D)),
                        label: Text(
                          'Share'.tr(),
                          style: const TextStyle(
                              color: Color(0xFFFFDB1D),
                              fontWeight: FontWeight.bold),
                        ),
                        style: OutlinedButton.styleFrom(
                          backgroundColor: Colors.white,
                          elevation: 2,
                          padding: const EdgeInsets.symmetric(vertical: 12),
                          side: const BorderSide(
                              color: Color(0xFFFFDB1D), width: 1.5),
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12)),
                        ),
                      ),
                    ),
                  ],
                )
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildContactInfo(IconData icon, String text) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(top: 2.0),
          child: Icon(icon, color: Colors.grey[700], size: 20),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Text(
            text,
            // 🔥 Yahan se maxLines aur overflow hata diya hai. Ab text kitna bhi lamba ho, next line me aayega.
            style: TextStyle(
              fontSize: 14.5,
              color: Colors.grey[800],
              fontWeight: FontWeight.w500,
              height:
                  1.3, // 🔥 Text jab 2 lines me aayega to thoda spacing rahega padhne me aasani ke liye
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildCardOptions() {
    return Row(
      children: [
        Expanded(
          child: _buildOptionItem(
            FontAwesomeIcons.layerGroup, // Using a hardcoded string now
            'Manage Cards'.tr(),
            _navigateToCardsScreen, // Pass the navigation function
          ),
        ),
      ],
    );
  }

  void _navigateToCardsScreen() {
    _onItemTapped(2); // Jump to "Cards" tab (index 2)
  }

  Widget _buildOptionItem(IconData icon, String title, VoidCallback onTap) {
    return InkWell(
      onTap: onTap, // Use the passed onTap function
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: const Color(0x42FFDB1D), width: 1.1),
          gradient: const LinearGradient(
            colors: [Color(0xFFFFFCF4), Color(0xFFFDE4BB)],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            stops: [0.5, 1.0],
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.grey.shade300,
              spreadRadius: 2,
              blurRadius: 5,
              offset: const Offset(0, 0),
            ),
          ],
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: const Color(0xFFFFFAE5),
                borderRadius: BorderRadius.circular(10),
              ),
              child: FaIcon(icon, color: const Color(0xFFFFDA14)),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Text(title,
                  style: const TextStyle(
                      fontWeight: FontWeight.w600, fontSize: 18)),
            ),
            const Icon(
              Icons.arrow_forward_ios_rounded,
              color: Colors.black54,
              size: 16,
            ),
          ],
        ),
      ),
    );
  }

  // Bottom Section
  Widget _buildbuttonSection() {
    return GestureDetector(
      onTap: () {
        Navigator.push(
            context,
            MaterialPageRoute(
                builder: (context) => const EnquiryFeedbackScreen()));
      },
      child: Container(
        margin: const EdgeInsets.all(0),
        padding: const EdgeInsets.all(15),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(15),
          boxShadow: [
            BoxShadow(
              color: Colors.orangeAccent.withOpacity(0.25),
              spreadRadius: 0.5,
              blurRadius: 5,
              offset: const Offset(0, 0),
            ),
          ],
        ),
        child: Row(
          children: [
            Container(
              width: 80,
              height: 80,
              decoration: BoxDecoration(
                color: Color(0xFFFDF9D7),
                borderRadius: BorderRadius.circular(15),
              ),
              child: Padding(
                padding: const EdgeInsets.all(8.0),
                child: Image(
                  image: const AssetImage('assets/icons/interpretation.png'),
                  fit: BoxFit.contain,
                ),
              ),
            ),
            const SizedBox(width: 20),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Enquiries & Feedback'.tr(),
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: Colors.black,
                    ),
                  ),
                  SizedBox(height: 4.0),
                  Text(
                    'Tap to more'.tr(),
                    style: TextStyle(
                      fontSize: 14,
                      color: Colors.black54,
                    ),
                  ),
                ],
              ),
            ),
            const Icon(
              Icons.arrow_forward_ios_rounded,
              color: Colors.black54,
              size: 16,
            ),
          ],
        ),
      ),
    );
  }

  // insights card
  Widget buildHomeDashboardCards(BuildContext context) {
    Widget _buildInsightsCard(BuildContext context) {
      Widget _buildMetricItem({
        required IconData icon,
        required String title,
        required String value,
        required Color iconColor,
      }) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    // ICON BACKGROUND COLOR
                    color: const Color(0xFFFFD700),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  // ICON COLOR
                  child: Icon(icon, color: Colors.black87, size: 22),
                ),
                const SizedBox(width: 8),
                // METRIC TITLE COLOR
                Text(
                  title,
                  style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w400,
                      color: Colors.black87),
                ),
              ],
            ),
            const SizedBox(height: 2.0),
            // METRIC VALUE COLOR
            Row(
              mainAxisAlignment:
                  MainAxisAlignment.end, //  number left to right(insights)
              children: [
                Text(
                  value,
                  textAlign: TextAlign.right,
                  style: TextStyle(
                      fontSize: 30,
                      fontWeight: FontWeight.w600,
                      color: Colors.grey),
                ),
              ],
            ),
          ],
        );
      }

      return InkWell(
        onTap: () {
          setState(() {
            _selectedIndex = 3; // 👈 Jump to "Cards" tab in BottomNavigationBar
          });
        },
        child: Container(
          padding: const EdgeInsets.all(15),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(15),
            border: Border.all(color: const Color(0x35FFD61A), width: 1.5),
            // GRADIENT BACKGROUND
            gradient: const LinearGradient(
              colors: [
                Color(0xFFFFFCF4),
                Color(0xCDFDE4BB),
              ],
              begin: Alignment.centerRight,
              end: Alignment.topLeft,
              stops: [0.8, 2.0],
            ),
            //borderRadius: BorderRadius.circular(16),
            boxShadow: [
              BoxShadow(
                color: Colors.grey.withOpacity(0.2),
                spreadRadius: 2,
                blurRadius: 8,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header: Insights
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          // HEADER ICON BACKGROUND
                          color: const Color(0xFFFFD700),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        // HEADER ICON COLOR
                        child: Icon(Icons.trending_up_rounded,
                            color: Colors.black87, size: 22),
                      ),
                      const SizedBox(width: 10),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // HEADER TEXT COLOR
                          Text(
                            'Insights'.tr(), // Using a hardcoded string now
                            style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w700,
                                color: Colors.black87),
                          ),
                          Text(
                            'Track your performance'.tr(),
                            style:
                                TextStyle(fontSize: 12, color: Colors.black54),
                          ),
                        ],
                      ),
                    ],
                  ),
                  const Icon(Icons.chevron_right_rounded,
                      color: Colors.black54, size: 24),
                ],
              ),
              const SizedBox(height: 20.0),
              //const Divider(height: 25, thickness: 0.5, color: const Color(0xFFFFD700),),
              // Data Grid: Total Views & Total Shares
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Total Views (Left)
                  Expanded(
                    child: Container(
                      padding: const EdgeInsets.all(10.0),
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          colors: [
                            Color(0xFFFFFCF4),
                            Color(0xFFFDE4BB),
                          ],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                          stops: [0.2, 1.0],
                        ),
                        borderRadius: BorderRadius.circular(15.0),
                        border: Border.all(
                            color: const Color(0xDDD9DFF4), width: 0.8),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.10),
                            spreadRadius: 0.1,
                            blurRadius: 1,
                            offset: const Offset(2, 0),
                          ),
                        ],
                      ),
                      child: _buildMetricItem(
                        icon: Icons.remove_red_eye_outlined,
                        title: 'Total Views'.tr(),
                        value: TotalViews,
                        iconColor: Colors.black54,
                      ),
                    ),
                  ),
                  const SizedBox(width: 5.0),
                  // Total Shares (Right)
                  Expanded(
                    child: Container(
                      padding: const EdgeInsets.all(10.0),
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          colors: [
                            Color(0xFFFFFCF4),
                            Color(0xFFFDE4BB),
                          ],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                          stops: [0.2, 1.0],
                        ),
                        borderRadius: BorderRadius.circular(15.0),
                        border: Border.all(
                            color: const Color(0xDDD9DFF4), width: 0.8),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.10),
                            spreadRadius: 0.1,
                            blurRadius: 1,
                            offset: const Offset(2, 0),
                          ),
                        ],
                      ),
                      child: _buildMetricItem(
                        icon: Icons.share_outlined,
                        title: 'Total Shares'.tr(),
                        value: TotalShares,
                        iconColor: Colors.black54,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      );
    }

    // 2. PAYMENT STATUS CARD WIDGET
    Widget _buildPaymentStatusCard() {
      Widget _buildDetailRow({
        required IconData labelIcon,
        required String label,
        required String value,
        required String price,
        required Color valueColor,
      }) {
        return Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            // Icon and Label
            Row(
              children: [
                // ROW ICON COLOR
                Icon(labelIcon, color: Color(0xFFFFDB1D), size: 18),
                const SizedBox(width: 10),
                Text(
                  label,
                  style: TextStyle(
                    fontSize: 14,
                    color: Colors.black87,
                  ),
                ),
              ],
            ),
            // Value and Price
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  value,
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w500,
                    color: Colors.black87,
                  ),
                ),
                if (price.isNotEmpty)
                  Text(
                    price,
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                      color: Colors.black87,
                    ),
                  ),
              ],
            ),
          ],
        );
      }

      return InkWell(
        // onTap: (){
        //   Navigator.of(context, rootNavigator: false).pushReplacement(
        //     MaterialPageRoute(
        //       builder: (context) => const PlanSelectionDialog(),
        //     ),
        //   );
        // },
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            // GRADIENT BACKGROUND
            gradient: const LinearGradient(
              colors: [
                Color(0xFFFFFCF4),
                Color(0xFFFDE4BB),
              ],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              stops: [0.2, 1.0],
            ),
            borderRadius: BorderRadius.circular(16),
            boxShadow: [
              BoxShadow(
                color: Colors.grey.withOpacity(0.2),
                spreadRadius: 2,
                blurRadius: 8,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header: Payment Status & Active Tag
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          // HEADER ICON BACKGROUND
                          color: Color(0xFFFFDB1D),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        // HEADER ICON COLOR
                        child: Icon(Icons.credit_card_outlined,
                            color: Colors.black87, size: 22),
                      ),
                      const SizedBox(width: 10),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // HEADER TEXT COLOR
                          Text(
                            'Payment Status'.tr(),
                            style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w600,
                                color: Colors.black87),
                          ),
                          Text(
                            'Subscription details'.tr(),
                            style:
                                TextStyle(fontSize: 12, color: Colors.black54),
                          ),
                        ],
                      ),
                    ],
                  ),
                  // Active Tag (Standard Green - recommended not to change standard status colors)
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: _isPlanActive
                          ? Colors.green.shade50
                          : Colors.red.shade50,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: _isPlanActive
                            ? Colors.green.shade200
                            : Colors.red.shade200,
                      ),
                    ),
                    child: Row(
                      children: [
                        Icon(
                          _isPlanActive ? Icons.check_circle : Icons.cancel,
                          color: _isPlanActive
                              ? Colors.green.shade600
                              : Colors.red.shade600,
                          size: 14,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          _isPlanActive ? 'Active'.tr() : 'Inactive'.tr(),
                          style: TextStyle(
                            color: _isPlanActive
                                ? Colors.green.shade700
                                : Colors.red.shade700,
                            fontWeight: FontWeight.bold,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const Divider(
                height: 25,
                thickness: 0.5,
                color: const Color(0xFFFFD700),
              ),

              // Current Plan
              _buildDetailRow(
                labelIcon: Icons.currency_rupee_rounded,
                label: 'Current Plan'.tr(),
                value: _planName, // API data
                price: _planPrice, // API data
                valueColor: Colors.black87,
              ),
              const SizedBox(height: 12),

              // Next Billing
              _buildDetailRow(
                  labelIcon: Icons.date_range_rounded,
                  label: 'Plan Expiry On'.tr(),
                  value: _nextBilling, // API data
                  price: '',
                  valueColor: Colors.black87),
            ],
          ),
        ),
      );
    }

    // --- Main Structure ---
    return Column(
      children: [
        // 1. Insights Card (Top)
        _buildInsightsCard(context),
        const SizedBox(height: 20),
        // 2. Payment Status Card (Bottom)
        _buildPaymentStatusCard(),
      ],
    );
  }

  // Bottom NavBar

  // 👇 NEW: Helper function for smooth bounce animation and soft color effect
  Widget _buildAnimatedActiveIcon(IconData icon) {
    return TweenAnimationBuilder<double>(
      tween: Tween<double>(begin: 0.5, end: 1.0),
      duration: const Duration(milliseconds: 400),
      curve: Curves.easeOutBack, // Premium soft bounce effect
      builder: (context, scale, child) {
        return Transform.scale(
          scale: scale,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 14.0, vertical: 4.0),
            decoration: BoxDecoration(
              color: const Color(0xFFFFD701).withOpacity(0.2), // Soft transparent background
              borderRadius: BorderRadius.circular(20), // Pill shape
            ),
            child: Icon(icon, size: 26, color: const Color(0xFFFFD701)),
          ),
        );
      },
    );
  }

  // 👇 UPDATED: Bottom NavBar with Animated Active Icons
  Widget _buildBottomNavBar() {
    return BottomNavigationBar(
      currentIndex: _selectedIndex,
      onTap: _onItemTapped,
      backgroundColor: Colors.white,
      items: [
        BottomNavigationBarItem(
          icon: const Icon(Icons.home_outlined),
          activeIcon: _buildAnimatedActiveIcon(Icons.home),
          label: 'nav_Home'.tr(),
        ),
        BottomNavigationBarItem(
          icon: const Icon(Icons.upload_outlined),
          activeIcon: _buildAnimatedActiveIcon(Icons.upload),
          label: 'nav_Uploads'.tr(),
        ),
        BottomNavigationBarItem(
          icon: const Icon(Icons.add_circle_outline_sharp),
          activeIcon: _buildAnimatedActiveIcon(Icons.add_circle),
          label: 'nav_Cards'.tr(),
        ),
        BottomNavigationBarItem(
          icon: const Icon(Icons.insights_outlined),
          activeIcon: _buildAnimatedActiveIcon(Icons.insights_rounded),
          label: 'nav_Insights'.tr(),
        ),
        BottomNavigationBarItem(
          icon: const Icon(Icons.person_outline),
          activeIcon: _buildAnimatedActiveIcon(Icons.person),
          label: 'nav_Profile'.tr(),
        ),
      ],
      selectedItemColor: const Color(0xFFFFD701),
      unselectedItemColor: Colors.grey[700],
      type: BottomNavigationBarType.fixed,
      showUnselectedLabels: true,
      iconSize: 25,
      elevation: 8, // Thoda shadow aur soft kiya UI enhance karne ke liye
      selectedLabelStyle: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12),
      unselectedLabelStyle: const TextStyle(fontWeight: FontWeight.w500, fontSize: 11),
      unselectedIconTheme: const IconThemeData(size: 25),
    );
  }

  // Widget _buildBottomNavBar() {
  //   return BottomNavigationBar(
  //     currentIndex: _selectedIndex,
  //     onTap: _onItemTapped,
  //     backgroundColor: Colors.white,
  //     items: [
  //       BottomNavigationBarItem(
  //         icon: Icon(Icons.home_outlined),
  //         activeIcon: Icon(Icons.home),
  //         label: 'nav_Home'.tr(),
  //       ),
  //       BottomNavigationBarItem(
  //           icon: Icon(Icons.upload_outlined),
  //           activeIcon: Icon(Icons.upload),
  //           label: 'nav_Uploads'.tr()),
  //       BottomNavigationBarItem(
  //           icon: Icon(Icons.add_circle_outline_sharp),
  //           activeIcon: Icon(Icons.add_circle),
  //           label: 'nav_Cards'.tr()),
  //       BottomNavigationBarItem(
  //           icon: Icon(Icons.insights_outlined),
  //           activeIcon: Icon(Icons.insights_rounded),
  //           label: 'nav_Insights'.tr()),
  //       BottomNavigationBarItem(
  //           icon: Icon(Icons.person_outline),
  //           activeIcon: Icon(Icons.person),
  //           label: 'nav_Profile'.tr()),
  //     ],
  //     selectedItemColor: const Color(0xFFFFD701),
  //     unselectedItemColor: Colors.grey[700],
  //     type: BottomNavigationBarType.fixed,
  //     showUnselectedLabels: true,
  //     iconSize: 27,
  //     elevation: 5,
  //     selectedLabelStyle: const TextStyle(fontWeight: FontWeight.bold),
  //     unselectedIconTheme: const IconThemeData(size: 25),
  //   );
  // }

  // Placeholder for other tabs
  Widget _buildPlaceholderScreen(String title) {
    return Center(
      child: Text(
        '$title Screen Coming Soon',
        style: const TextStyle(
            fontSize: 22, fontWeight: FontWeight.bold, color: Colors.grey),
      ),
    );
  }
}
