import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:lottie/lottie.dart';
import 'dart:ui';
// Make sure this import path matches your project structure
import 'package:visiting_card/cards/card_preview_file.dart';
import 'package:visiting_card/cards/crad_live_preview.dart';
import 'package:visiting_card/cards/qr_code_popup.dart';
import 'package:visiting_card/features%20screen/card_profile_Form.dart';
import 'dart:convert'; // ✨ NEW: Data convert karne ke liye zaroori hai
import 'package:shared_preferences/shared_preferences.dart';
import 'package:visiting_card/services/api_service.dart'; // ✨ NEW: Data save karne ke liye
// 🔥 UPDATED: Share Plus Import karein
import 'package:share_plus/share_plus.dart';
import 'package:visiting_card/SnackbarPro/app_snackbar.dart' as snack;

// --- 1. डेटा मॉडल (DATA MODEL) ---

/// कार्ड में प्रदर्शित होने वाले डेटा को रखने के लिए मॉडल क्लास
class CardData {
  final String id; // PHP: card_id
  final String subdomain; // PHP: subdomain (New) 🔥
  final String title;
  final String tag1; // Isko hum empty chhod denge taaki "Modern" na dikhe
  final String tag2;
  final int views;
  final int shares;
  final bool isPremium;
  final bool isActive;

  CardData({
    required this.id,
    required this.subdomain,
    required this.title,
    required this.tag1,
    required this.tag2,
    required this.views,
    required this.shares,
    required this.isPremium,
    required this.isActive,
  });

  // ✨ NEW: Data ko Save karne ke liye JSON format main badalna
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'subdomain': subdomain, // Save Logic
      'title': title,
      'tag1': tag1,
      'tag2': tag2,
      'views': views,
      'shares': shares,
      'isPremium': isPremium,
      'isActive': isActive,
    };
  }

  // ✨ NEW: Save kiye huye JSON data se wapas CardData banana
  factory CardData.fromJson(Map<String, dynamic> json) {
    // PHP Response Keys: card_id, business_name, plan_name, status, subdomain
    String planName = json['plan_name'] ?? 'Basic';
    String status = json['status'] ?? 'Deactivated';

    return CardData(
      id: json['card_id'].toString(), // 🔥 PHP: 'card_id'
      subdomain: json['subdomain'] ?? '',
      // 🔥 PHP: 'business_name'
      title: json['business_name'] ?? '',

      tag1: '',

      // 🔥 PHP: 'plan_name' (Badge text)
      tag2: planName,

      views: int.tryParse(json['views'].toString()) ?? 0,
      shares: int.tryParse(json['shares'].toString()) ?? 0,
      isPremium: !planName.toLowerCase().contains('basic') && !planName.toLowerCase().contains('free'),

      // Logic: Agar Status "Active" hai to true
      isActive: status == 'Active',
    );
  }
  // कार्ड की पहचान के लिए hashCode और operator== ओवरराइड करें
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is CardData &&
          runtimeType == other.runtimeType &&
          title == other.title;

  @override
  int get hashCode => title.hashCode;
}

// --- 2. कार्ड विजेट (CARD WIDGET) ---

class CardItemWidget extends StatelessWidget {
  final CardData card;
  final VoidCallback onEdit;
  final VoidCallback onDelete;
  final VoidCallback onPreview;
  final VoidCallback onShare;

  const CardItemWidget({
    super.key,
    required this.card,
    required this.onEdit,
    required this.onDelete,
    required this.onPreview,
    required this.onShare,
  });

  // टैग (Badge/Tag) विजेट बनाने के लिए एक सहायक फ़ंक्शन
  Widget _buildTag(String text,
      {required Color backgroundColor, required Color textColor}) {
    // ✨ Logic: Agar text empty hai, toh tag mat dikhao ("Modern" remove karne ke liye)
    if (text.isEmpty) return const SizedBox.shrink();

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8.5, vertical: 2.5),
      margin: const EdgeInsets.only(right: 8),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(10.0),
      ),
      child: Text(
        text,
        style: TextStyle(
          color: textColor,
          fontSize: 11,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  // आँकड़े (Stats) विजेट बनाने के लिए एक सहायक फ़ंक्शन

  Widget _buildState(IconData icon, String value, String label,
      {VoidCallback? onTap}) {
    return Column(
      children: [
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 16, color: Colors.grey.shade600),
            const SizedBox(width: 4),
            Text(
              value,
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 15,
                color: Colors.black87,
              ),
            ),
          ],
        ),
        Text(
          label,
          style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
        ),
      ],
    );
  }

  // Qr Code State button
  Widget _buildStates(BuildContext context) {
    return GestureDetector(
      onTap: () {
        // 🔥 1. Subdomain Check
        if (card.subdomain.isEmpty || card.subdomain == "null") {
          snack.AppSnackBar.show(
            context,
            message: "Card is not active yet (No QR available)",
            type: snack.ContentType.warning,
          );
          return;
        }

        // 🔥 2. Show QR Dialog
        // Make sure to import 'package:visiting_card/cards/qr_code_dialog.dart';
        showDialog(
          context: context,
          builder: (context) => QrCodeDialog(
            subdomain: card.subdomain,
            title: card.title,
          ),
        );
      },
      child: _buildState(FontAwesomeIcons.qrcode, '', 'QR Code'),
    );
  }

  @override
  Widget build(BuildContext context) {
    // मुख्य एक्सेंट रंग (Gold/Yellow)
    const accentColor = Color(0xFFFDD835); // थोड़ा गहरा पीला

    // 🔥 COLOR LOGIC FOR BADGES
    // 1. Plan Badge Color (Gold for Premium, Grey for Basic)
    Color planBadgeColor = card.isPremium ? accentColor : Colors.grey.shade300;
    Color planTextColor = card.isPremium ? Colors.black : Colors.black87;

    // 2. Active Status Badge Color (Green/Red)
    Color statusColor = card.isActive ? Colors.green.shade600 : Colors.red.shade600;

    return Padding(
      padding: const EdgeInsets.only(bottom: 20.0),
      child: Container(
        margin: EdgeInsets.zero,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(20.0),
          border: Border.all(color: const Color(0xFFFFDB1D), width: 1.1),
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
              color: Colors.grey.withOpacity(0.20),
              spreadRadius: 2,
              blurRadius: 5,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Title and Action Icons
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // card title
                        Text(
                          card.title, // Yahan Ab Real Name aur Job aayega
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: Colors.black87,
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 6),
                        // टैग्स/बैज
                        Row(
                          children: [
                            // ✨ Tag 1 (Modern) ko hum empty pass karenge niche logic mein
                            // _buildTag(card.tag1,
                            //     backgroundColor: Colors.black,
                            //     textColor: Colors.white),
                            // _buildTag(card.tag2,
                            //     backgroundColor: accentColor,
                            //     textColor: Colors.black),
                            // _buildTag(
                            //   card.isActive
                            //       ? "Active"
                            //       : "Inactive", // Text Condition
                            //   backgroundColor: card.isActive
                            //       ? Colors.green.shade600 // Green if Active
                            //       : Colors.red.shade600, // Red if Inactive
                            //   textColor: Colors.white,
                            // ),
                            // 1. Plan Name Badge (e.g., Basic / Pro Plan)
                            _buildTag(
                                card.tag2,
                                backgroundColor: planBadgeColor,
                                textColor: planTextColor
                            ),

                            // 2. Status Badge (Active / Deactivated)
                            _buildTag(
                                card.isActive ? "Active" : "Deactivated",
                                backgroundColor: statusColor,
                                textColor: Colors.white
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  // संपादन (Edit) और हटाने (Delete) के आइकन
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(
                        icon: const Icon(Icons.edit,
                            size: 20, color: Colors.grey),
                        // ✨ UPDATE 1: Logic ko parent (MyCardsScreen) main move kiya hai.
                        // Yahan sirf callback call karenge.
                        onPressed: onEdit,
                        tooltip: 'Edit Card',
                      ),
                      IconButton(
                        icon: const Icon(Icons.delete_outline,
                            size: 20, color: Colors.red),
                        onPressed: onDelete, // Delete action added here
                        tooltip: 'Delete Card',
                      ),
                    ],
                  ),
                ],
              ),

              const Divider(height: 24, thickness: 1, color: Color(0xFFF5F5F5)),

              // --- Center (Stats Section) ---...........................
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  _buildState(
                      FontAwesomeIcons.eye, card.views.toString(), 'Views'),
                  _buildState(FontAwesomeIcons.shareNodes,
                      card.shares.toString(), 'Shares'),
                  _buildStates(context),
                ],
              ),

              const SizedBox(height: 12),
              //...............................

              const SizedBox(
                  height:
                      15), //  .......................................................................

              // Action Buttons
              Row(
                children: [
                  // प्रीव्यू बटन (Filled Yellow)
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: () {
                        // ✨ CHANGE 2: Pehle Parent function call kiya (Taaki views update hon)
                        onPreview();
                      },
                      icon: const Icon(FontAwesomeIcons.arrowsToEye,
                          size: 20, color: Colors.black87),
                      label: const Text('Preview',
                          style: TextStyle(
                              color: Colors.black87,
                              fontWeight: FontWeight.bold)),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: accentColor,
                        minimumSize: const Size(double.infinity, 40),
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10)),
                        elevation: 2,
                        shadowColor: accentColor.withOpacity(0.2),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  // शेयर बटन (Outlined White)
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: onShare,
                      icon: Icon(FontAwesomeIcons.shareFromSquare,
                          size: 20, color: accentColor),
                      label: Text('Share',
                          style: TextStyle(
                              color: Colors.black,
                              fontWeight: FontWeight.bold)),
                      style: OutlinedButton.styleFrom(
                        minimumSize: const Size(double.infinity, 40),
                        side: BorderSide(color: accentColor, width: 2),
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10)),
                        backgroundColor: Colors.white,
                        elevation: 3,
                        shadowColor: accentColor.withOpacity(0.2),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// --- 3. मुख्य स्क्रीन (MAIN SCREEN) ---

/// Stateful Widget जो कार्ड्स की सूची और उसके स्टेट को प्रबंधित करता है।
class MyCardsScreen extends StatefulWidget {
  const MyCardsScreen({super.key});

  @override
  State<MyCardsScreen> createState() => _MyCardsScreenState();
}

class _MyCardsScreenState extends State<MyCardsScreen> {
  @override
  bool get wantKeepAlive => true;

  // ✨ CHANGE: Initial list empty rakhi hai, data load hone ka wait karenge
  List<CardData> cards = [];

  bool _isLoading = true; // 🔥 Loading State
  final ApiService _apiService = ApiService();

  @override
  void initState() {
    super.initState();
    _loadCards(); // ✨ NEW: App start hote hi data load karo
  }

  // ✨ NEW FUNCTION: Mobile Storage se data load karne ke liye
  Future<void> _loadCards() async {
    setState(() => _isLoading = true);

    try {
      // 1. API Call using Service
      List<CardData> serverCards = await _apiService.getUserCards(context);

      if (mounted) {
        if (serverCards.isNotEmpty) {
          setState(() {
            cards = serverCards;
            _isLoading = false;
          });
          _saveCards(); // Save to Local Storage for offline
        } else {
          // Fallback to local storage if API returns empty (or handle as 0 cards)
          _loadFromLocal();
        }
      }
    } catch (e) {
      debugPrint("API Error: $e");
      _loadFromLocal(); // Error aayi to local load karo
    }
  }

  Future<void> _loadFromLocal() async {
    final prefs = await SharedPreferences.getInstance();
    final String? cardsString = prefs.getString('saved_cards_list');

    if (mounted) {
      if (cardsString != null) {
        List<dynamic> decodedList = jsonDecode(cardsString);
        setState(() {
          cards = decodedList.map((item) => CardData.fromJson(item)).toList();
          _isLoading = false;
        });
      } else {
        setState(() {
          //ye default cards hain inko remove ker sakte hain ........
          cards = [];
          _isLoading = false;
        });
      }
    }
  }

  Future<void> _saveCards() async {
    final prefs = await SharedPreferences.getInstance();
    String encodedList = jsonEncode(cards.map((card) => card.toJson()).toList());
    await prefs.setString('saved_cards_list', encodedList);
  }

  // --- 1. नया कार्ड लिस्ट में जोड़ने के लिए फ़ंक्शन
  // ✨ FUNCTION 1: Naya Card Add karne ka logic (Form se Map aayega)
  void _addNewCard(Map<String, dynamic> formData) {
    setState(() {
      // Form ke data se CardData object banao
      final newCard = CardData(
        id: DateTime.now()
            .millisecondsSinceEpoch
            .toString(), // Temporary Unique ID
        subdomain: '', // Abhi khali rakhenge jab tak server se na aaye
        // Title format: "Name - Job Title"
        title: '${formData['fullName']} - ${formData['jobTitle']}',
        tag1: '', // ✨ "Modern" hatane ke liye empty string
        tag2: formData['isPremium'] == true ? 'Premium' : 'Basic',
        views: 0,
        shares: 0,

        isPremium: formData['isPremium'] ?? false,
        isActive: true,
      );

      // List ke top par add karo
      cards.insert(0, newCard); // insert call here
    });

    _saveCards(); // ✨ CHANGE: Card add hone ke baad turant save karo

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Card Created for ${formData['fullName']}')),
    );
  }

  // ✨ FUNCTION 2: Create Dialog ab Direct Screen kholega
  void _showCreateNewCardDialog() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => CompleteProfileScreen(
          isFullAccess: true, // Maan lo user premium hai
          // ✨ Yahan hum function pass kar rahe hain jo data wapas layega
          onCardCreated: (Map<String, dynamic> data) {
            _addNewCard(data);
            _loadCards();
          },
        ),
      ),
    );
  }

  // किसी भी बटन/आइकन क्लिक पर एक्शन दिखाने के लिए सहायक फ़ंक्शन
  void _showActionSnackbar(String action, String cardTitle) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('$cardTitle is $action performed')),
    );
  }

  // DELETE LOGIC
  void _deleteCard(CardData cardToDelete) {
    // 1. Show Confirmation Dialog first
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text("Delete Card", style: TextStyle(fontWeight: FontWeight.w500, fontSize: 22)),
        content: Text("Are you sure you want to delete '${cardToDelete.title}'? This action cannot be undone."),
        actions: [
          // Cancel Button
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text("Cancel", style: TextStyle(color: Colors.black54)),
          ),

          // Delete Button
          TextButton(
            onPressed: () async {
              Navigator.pop(ctx); // Dialog band karein

              // Loading Indicator dikhayen (Optional, ya seedha process karein)
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text("Deleting card..."), duration: Duration(seconds: 1)),
              );

              // 2. Call API
              bool success = await _apiService.deleteCard(cardToDelete.id);

              if (success) {
                // 3. Update UI (Remove from list locally)
                setState(() {
                  cards.removeWhere((card) => card.id == cardToDelete.id);
                });

                // Save updated list to local storage
                _saveCards();

                // Success Message
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text('${cardToDelete.title} deleted successfully'),
                    backgroundColor: Colors.green,
                    duration: Duration(seconds: 1),
                  ),
                );
              } else {
                // Error Message
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Failed to delete card. Please try again.'),
                    backgroundColor: Colors.red,
                    duration: Duration(seconds: 1),
                  ),
                );
              }
            },
            child: const Text("Delete", style: TextStyle(color: Colors.red, fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    // मुख्य एक्सेंट रंग
    const accentColor = Color(0xFFFDD835);
    final theme = Theme.of(context);

    return Scaffold(
      backgroundColor: const Color(0xFFFFFFFF), // हल्का बैकग्राउंड
      appBar: AppBar(
        title: const Text(
          'Cards',
          style: TextStyle(
              fontSize: 24, fontWeight: FontWeight.bold, color: Colors.black87),
        ),
        flexibleSpace: ClipRRect(
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 10, sigmaY: 20),
            child: Container(color: Colors.white.withOpacity(0.1)),
          ),
        ),
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
        elevation: 0.1,
        automaticallyImplyLeading: false, // बैक बटन हटाएँ अगर जरूरत न हो
      ),
      body: _isLoading
          ? Center(
        child: Lottie.asset(
          'assets/icons/Loading.json',
          width: 120,
          height: 120,
          repeat: true,
        ),
      )
          : cards.isEmpty
          ? Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Text("No cards found."),
            const SizedBox(height: 10),
            ElevatedButton(
              onPressed: _showCreateNewCardDialog,
              style: ElevatedButton.styleFrom(backgroundColor: accentColor),
              child: const Text("Create First Card", style: TextStyle(color: Colors.black)),
            )
          ],
        ),
      )
      :SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // --- कार्ड्स की संख्या और "Create New" बटन ---
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Text(
                  'My Cards (${cards.length})',
                  style: theme.textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: Colors.black87,
                  ),
                ),
                // "Create New" button
                ElevatedButton.icon(
                  onPressed: () {
                    _showCreateNewCardDialog(); // This now handles everything.
                  },
                  icon: const Icon(Icons.add, size: 20, color: Colors.black87),
                  label: const Text(
                    'Create Card',
                    style: TextStyle(
                        color: Colors.black87, fontWeight: FontWeight.bold),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: accentColor,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                    elevation: 3,
                    padding: const EdgeInsets.symmetric(
                        horizontal: 16, vertical: 10),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 20),

            // --- ✨ UPDATE 2: List Rendering Logic ---
            // List of Cards (Updated to use asMap().entries to get Index)
            Column(
              children: cards.asMap().entries.map((entry) {
                int index = entry.key; // Card ka Index
                CardData card = entry.value; // Card ka Data

                return CardItemWidget(
                  card: card,

                  // Delete Logic
                  onDelete: () => _deleteCard(card),

                  // Other actions
                  onShare: () {
                    // 1. Check Validation
                    if (card.subdomain.isEmpty || card.subdomain == "null") {
                      snack.AppSnackBar.show(
                        context,
                        message: "Please activate your card to continue",
                        type: snack.ContentType.warning,
                      );
                      return;
                    }

                    // 2. Real Share Call
                    String shareUrl = "https://${card.subdomain}.oneclickcard.in";
                    Share.share('Check out my Digital Business Card:\n$shareUrl');

                    setState(() {
                      // Hum card ko replace kar rahe hain updated shares ke saath
                      cards[index] = CardData(
                        id: card.id, // ID same rahegi
                        subdomain: card.subdomain, // Subdomain same rahega
                        title: card.title,
                        tag1: card.tag1,
                        tag2: card.tag2,
                        views: card.views,

                        // ✨ MAGIC LINE: Shares count +1 kar diya
                        shares: card.shares,

                        isPremium: card.isPremium,
                        isActive: card.isActive,

                      );
                    });
                    // Optional: User ko dikhane ke liye ki share hua hai
                   // _showActionSnackbar('Shared', card.title); // share button press hoga tab
                  },

                  onPreview: () {
                    setState(() {
                      // 1. Hum Card list ko update kar rahe hain
                      cards[index] = CardData(
                        id: card.id, // ID same rahegi
                        subdomain: card.subdomain, // Subdomain same rahega
                        title: card.title,
                        tag1: card.tag1,
                        tag2: card.tag2,
                        views: card.views,

                        shares: card.shares,
                        isPremium: card.isPremium,
                        isActive: card.isActive,
                      );
                    });

                    // 2. Check agar Subdomain missing hai
                    if (card.subdomain.isEmpty || card.subdomain == "null") {
                      snack.AppSnackBar.show(
                        context,
                        message: "Please activate your card to continue",
                        type: snack.ContentType.warning,
                      );
                      return;
                    }

                    // 2. Ab Preview Screen open hogi
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                          builder: (context) => CardLivePreviewPopup(
                                cardId: card.id,
                                subdomain: card.subdomain,
                                title: card.title,
                              )),
                    );
                  },
                  // 💕 [UPDATED] Edit Logic with Loader (No extra variable needed)
                  onEdit: () async {
                    // 1. Show Loader Dialog
                    showDialog(
                      context: context,
                      barrierDismissible: false,
                      builder: (ctx) => const Center(child: CircularProgressIndicator(color: Color(0xFFFFDB1D))),
                    );

                    // 2. Fetch Data from API
                    Map<String, dynamic>? fullData = await _apiService.getCardDetails(card.id);

                    // 3. Hide Loader (Check mounted to prevent errors)
                    if (context.mounted) {
                      Navigator.pop(context);
                    }

                    if (fullData != null) {

                      // 4. Social Links Logic
                      String fb = '', insta = '', wa = '';
                      if (fullData['social_links'] != null) {
                        for (var item in fullData['social_links']) {
                          if (item['platform'] == 'Facebook') fb = item['url'];
                          if (item['platform'] == 'Instagram') insta = item['url'];
                          if (item['platform'] == 'WhatsApp') {
                            wa = item['url'].toString().replaceAll("https://wa.me/", "");
                          }
                        }
                      }

                      // 5. Color Logic
                      String? pColor = fullData['primary_color'];
                      String? sColor = fullData['secondary_color'];

                      if (pColor != null) pColor = pColor.replaceAll('#', '0xFF');
                      if (sColor != null) sColor = sColor.replaceAll('#', '0xFF');

                      // 6. Map API Data
                      final Map<String, dynamic> dataToEdit = {
                        'id': fullData['id'], // Crucial for Update
                        'fullName': fullData['owner_name'],
                        // 👇 BAAKI DETAILS KE SATH YEH 2 LINE ZAROOR ADD KAREIN 👇
                        'status': fullData['status'],
                        'isPremium': fullData['is_premium'],
                        'jobTitle': fullData['job_title'],
                        'business': fullData['business_name'] ?? '',
                        'tagline': fullData['business_tagline'] ?? '',
                        'email': fullData['email'] ?? '',
                        'mobile': fullData['phone'],
                        'address': fullData['address'] ?? '',

                        // Images (Pass full URL)
                        'businessLogoPath': fullData['logo'],
                        'ownerImagePath': fullData['owner_image'],

                        // Theme
                        'primaryColor': pColor,
                        'secondaryColor': sColor,

                        'galleryData': fullData['gallery'],
                        'videoData': fullData['videos'],

                        // Social
                        'facebook': fb,
                        'instagram': insta,
                        'whatsapp': wa,

                        // 💕 [NEW] Passing About & Services Raw List from API
                        'aboutData': fullData['about'],     // API returns List of objects
                        'servicesData': fullData['services'], // API returns List of object

                      };
                      debugPrint("💕 Passing Data with About & Services: $dataToEdit");

                      // 7. Navigate
                      if (context.mounted) {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => CompleteProfileScreen(
                              isFullAccess: true,
                              existingData: dataToEdit, // 💕 Passing Real Data
                              onCardCreated: (updatedData) {
                                _loadCards(); // Refresh list after edit
                              //  _showActionSnackbar('Updated', updatedData['fullName'] ?? 'Card');
                              },
                            ),
                          ),
                        );
                      }
                    } else {
                      if (context.mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text("Failed to fetch card details.")),
                        );
                      }
                    }
                  },
                );
              }).toList(),
            ),
          ],
        ),
      ),
    );
  }
}
