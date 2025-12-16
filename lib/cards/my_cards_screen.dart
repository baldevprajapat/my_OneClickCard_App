import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'dart:ui';
// Make sure this import path matches your project structure
import 'package:visiting_card/cards/card_preview_file.dart';
import 'package:visiting_card/cards/plan_selection_dialog.dart';
import 'package:visiting_card/cards/qr_code_screen.dart';
import 'package:visiting_card/features%20screen/card_profile_Form.dart';


// --- 1. डेटा मॉडल (DATA MODEL) ---

/// कार्ड में प्रदर्शित होने वाले डेटा को रखने के लिए मॉडल क्लास
class CardData {
  final String title;
  final String tag1; // Isko hum empty chhod denge taaki "Modern" na dikhe
  final String tag2;
  final int views;
  final int shares;
  final String lastViewed;
  final bool isPremium;

  CardData({
    required this.title,
    required this.tag1,
    required this.tag2,
    required this.views,
    required this.shares,
    required this.lastViewed,
    required this.isPremium,
  });

  // कार्ड की पहचान के लिए hashCode और operator== ओवरराइड करें
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
          other is CardData && runtimeType == other.runtimeType && title == other.title && lastViewed == other.lastViewed;

  @override
  int get hashCode => title.hashCode ^ lastViewed.hashCode;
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
  Widget _buildTag(String text, {required Color backgroundColor, required Color textColor}) {
    // ✨ Logic: Agar text empty hai, toh tag mat dikhao ("Modern" remove karne ke liye)
    if (text.isEmpty) return const SizedBox.shrink();

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      margin: const EdgeInsets.only(right: 8),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(4),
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

  Widget _buildState(IconData icon, String value, String label, {VoidCallback? onTap}) {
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
  Widget _buildQrCodeState(BuildContext context) {
    return GestureDetector(
      onTap: () {

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('QR Code for ${card.title} tapped!')),
        );
        // भविष्य में यहां QR कोड दिखाने वाला डायलॉग/पॉपअप दिखाया जा सकता है
        // showDialog(context: context, builder: (_) => QrPopupWidget());
      },
      child: _buildState(FontAwesomeIcons.qrcode, '', 'QR Code'),
    );
  }

  @override
  Widget build(BuildContext context) {
    // मुख्य एक्सेंट रंग (Gold/Yellow)
    const accentColor = Color(0xFFFDD835); // थोड़ा गहरा पीला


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
                            _buildTag(card.tag1, backgroundColor: Colors.black, textColor: Colors.white),
                            _buildTag(card.tag2, backgroundColor: accentColor, textColor: Colors.black),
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
                        icon: const Icon(Icons.edit, size: 20, color: Colors.grey),
                        // ✨ UPDATE 1: Logic ko parent (MyCardsScreen) main move kiya hai.
                        // Yahan sirf callback call karenge.
                        onPressed: onEdit,
                        tooltip: 'Edit Card',
                      ),
                      IconButton(
                        icon: const Icon(Icons.delete_outline, size: 20, color: Colors.red),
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
                  _buildState(FontAwesomeIcons.eye, card.views.toString(), 'Views'),
                  _buildState(FontAwesomeIcons.shareNodes, card.shares.toString(), 'Shares'),
                  const Icon(FontAwesomeIcons.qrcode, size: 16),
                ],
              ),

              const SizedBox(height: 12),
              //......................................

              // Last Viewed
              Text(
                'Last viewed: ${card.lastViewed}',
                style: TextStyle(fontSize: 12, color: Colors.grey.shade700),
              ),

              const SizedBox(height: 15),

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
                      icon: const Icon(FontAwesomeIcons.arrowsToEye, size: 20, color: Colors.black87),
                      label: const Text('Preview', style: TextStyle(color: Colors.black87, fontWeight: FontWeight.bold)),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: accentColor,
                        minimumSize: const Size(double.infinity, 40),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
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
                      icon: Icon(FontAwesomeIcons.shareFromSquare, size: 20, color: accentColor),
                      label: Text('Share', style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold)),
                      style: OutlinedButton.styleFrom(
                        minimumSize: const Size(double.infinity, 40),
                        side: BorderSide(color: accentColor, width: 2),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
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
  // demo cards, Stateful Class में mutable बनाया गया है
  List<CardData> cards = [
    CardData(title: 'Demo User - Developer', tag1: '', tag2: 'Premium', views: 50, shares: 2, lastViewed: 'Today', isPremium: true),
  ];

  // --- 1. नया कार्ड लिस्ट में जोड़ने के लिए फ़ंक्शन
  // ✨ FUNCTION 1: Naya Card Add karne ka logic (Form se Map aayega)
  void _addNewCard(Map<String, dynamic> formData) {
    setState(() {
      // Form ke data se CardData object banao
      final newCard = CardData(
        // Title format: "Name - Job Title"
        title: '${formData['fullName']} - ${formData['jobTitle']}',
        tag1: '', // ✨ "Modern" hatane ke liye empty string
        tag2: formData['isPremium'] == true ? 'Premium' : 'Basic',
        views: 0,
        shares: 0,
        lastViewed: 'Just now',
        isPremium: formData['isPremium'] ?? false,
      );

      // List ke top par add karo
      cards.insert(0, newCard); // insert call here
    });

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
    setState(() {
      cards.removeWhere((card) => card == cardToDelete);
    });
    _showActionSnackbar('Delete', cardToDelete.title);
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
          style: TextStyle(fontSize: 24,fontWeight: FontWeight.bold, color: Colors.black87),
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
      body: SingleChildScrollView(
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
                    style: TextStyle(color: Colors.black87, fontWeight: FontWeight.bold),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: accentColor,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                    elevation: 3,
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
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
                    setState(() {
                      // Hum card ko replace kar rahe hain updated shares ke saath
                      cards[index] = CardData(
                        title: card.title,
                        tag1: card.tag1,
                        tag2: card.tag2,
                        views: card.views,

                        // ✨ MAGIC LINE: Shares count +1 kar diya
                        shares: card.shares + 1,

                        lastViewed: card.lastViewed,
                        isPremium: card.isPremium,
                      );
                    });
                    // Optional: User ko dikhane ke liye ki share hua hai
                    _showActionSnackbar('Shared', card.title);
                  },

                  onPreview: () {
                    setState(() {
                      // 1. Hum Card list ko update kar rahe hain
                      cards[index] = CardData(
                        title: card.title,
                        tag1: card.tag1,
                        tag2: card.tag2,

                        // ✨ VIEW COUNT UPDATE:
                        // Jo number abhi dikh raha hai (e.g. 50), usme +1 kar diya (e.g. 51)
                        // Ye number automatically Eye Icon ke pass update ho jayega
                        views: card.views + 1,

                        shares: card.shares,
                        lastViewed: 'Just now', // Time bhi update
                        isPremium: card.isPremium,
                      );
                    });
                    // 2. Ab Preview Screen open hogi
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (context) => const CardPreviewPopup()),
                    );
                    // Animation logic (Optional)
                    WidgetsBinding.instance.addPostFrameCallback((_) {
                      showGeneralDialog(
                        context: context,
                        barrierColor: Colors.black.withOpacity(0.2),
                        barrierDismissible: true,
                        transitionDuration: const Duration(milliseconds: 300),
                        pageBuilder: (context, anim1, anim2) { return const CardPreviewPopup(); },
                        transitionBuilder: (context, anim1, anim2, child) {
                          return FadeTransition(opacity: anim1, child: ScaleTransition(scale: CurvedAnimation(parent: anim1, curve: Curves.easeOutBack), child: child));
                        },
                      );
                    });
                  },

                  // ✨ EDIT LOGIC: Yahan hum Navigation aur Update handle karenge
                  onEdit: () {
                    // 1. Purana Data Prepare karein (For pre-filling form)
                    String currentName = card.title.split(' - ')[0];
                    String currentJob = card.title.split(' - ').length > 1 ? card.title.split(' - ')[1] : '';

                    final Map<String, dynamic> dataToEdit = {
                      'fullName': currentName,
                      'jobTitle': currentJob,
                      'business': 'My Business',
                      'email': 'email@example.com',
                      'mobile': '9876543210',
                      // 'primaryColor': ... (Add other fields if available in CardData)
                    };

                    // 2. Form Open karein with Existing Data
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => CompleteProfileScreen(
                          isFullAccess: true,

                          // Param 1: Old Data bheja
                          existingData: dataToEdit,

                          // Param 2: Jab wapas aaye to List update karo
                          onCardCreated: (updatedData) {
                            setState(() {
                              // Specific Index par card replace kar diya
                              cards[index] = CardData(
                                title: '${updatedData['fullName']} - ${updatedData['jobTitle']}',
                                tag1: card.tag1,
                                tag2: card.tag2,
                                views: card.views,
                                shares: card.shares,
                                lastViewed: 'Just now',
                                isPremium: card.isPremium,
                              );
                            });
                            _showActionSnackbar('Updated', updatedData['fullName']);
                          },
                        ),
                      ),
                    );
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