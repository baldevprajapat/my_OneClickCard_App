import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:visiting_card/cards/card_preview_file.dart';
import 'package:visiting_card/cards/edit_card_form.dart';
import 'dart:ui';
import 'package:visiting_card/cards/plan_selection_dialog.dart';
import 'package:visiting_card/cards/qr_code_screen.dart';


// --- 1. डेटा मॉडल (DATA MODEL) ---

/// कार्ड में प्रदर्शित होने वाले डेटा को रखने के लिए मॉडल क्लास
class CardData {
  final String title;
  final String tag1;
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

    // कार्ड के लिए रंग
    final tag1Color = card.isPremium ? Colors.black : Colors.black;
    final tag2Color = card.isPremium ? accentColor :  Color(0x2F3546FD);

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
                          card.title,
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
                            _buildTag(
                              card.tag1,
                              backgroundColor: tag1Color,
                              textColor: Colors.white,
                            ),
                            _buildTag(
                              card.tag2,
                              backgroundColor: tag2Color,
                              textColor: card.isPremium ? Colors.black : Colors.black87,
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
                        icon: const Icon(Icons.edit, size: 20, color: Colors.grey), // Edit action removed as per request
                        onPressed: () {
                          showDialog(
                            context: context,
                            builder: (context) => EditCardDialog(),
                          );

                        },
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

              // --- मध्य भाग (Stats Section) ---
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 8.0),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    // व्यूज
                    _buildState(FontAwesomeIcons.eye, card.views.toString(), 'Views'),
                    // शेयर्स
                    _buildState(FontAwesomeIcons.shareNodes, card.shares.toString(), 'Shares'),
                    // क्यूआर कोड
                    _buildQrCodeState(context),
                  ],
                ),
              ),

              const SizedBox(height: 12),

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
                        Navigator.push(
                          context,
                          MaterialPageRoute(builder: (context) => const CardPreviewPopup()),
                        );
                        WidgetsBinding.instance.addPostFrameCallback((_) {
                          showGeneralDialog(
                            context: context,
                            barrierColor: Colors.black.withOpacity(0.2),
                            barrierDismissible: true,
                            transitionDuration: const Duration(milliseconds: 300),
                            pageBuilder: (context, anim1, anim2) {
                              return const CardPreviewPopup();
                            },
                            transitionBuilder: (context, anim1, anim2, child) {
                              return FadeTransition(
                                opacity: anim1,
                                child: ScaleTransition(
                                  scale: CurvedAnimation(parent: anim1, curve: Curves.easeOutBack),
                                  child: child,
                                ),
                              );
                            },
                          );
                        });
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
    CardData(
      title: 'John Doe - Business',
      tag1: 'Modern',
      tag2: 'Premium',
      views: 245,
      shares: 18,
      lastViewed: '2 hours ago',
      isPremium: true,
    ),
    CardData(
      title: 'John Doe - Personal',
      tag1: 'Minimal',
      tag2: 'Basic',
      views: 89,
      shares: 5,
      lastViewed: '1 day ago',
      isPremium: false,
    ),
  ];

  // --- 1. नया कार्ड लिस्ट में जोड़ने के लिए फ़ंक्शन
  void _addNewCard({
    required String title,
    required String tag1,
    required String tag2,
    required bool isPremium,
  }) {
    final newCard = CardData(
      title: title,
      tag1: tag1,
      tag2: tag2,
      views: 0,
      shares: 0,
      lastViewed: 'Just now',
      isPremium: isPremium,
    );
    setState(() {
      cards.insert(0, newCard); // <<-- लिस्ट में सबसे ऊपर नया कार्ड जोड़ें
    });
    _showActionSnackbar('New Card Created', title);
  }
  // _MyCardsScreenState के अंदर
  void _showCreateNewCardDialog() {
    // showDialog() Flutter का एक फंक्शन है जो स्क्रीन पर एक मॉडल डायलॉग दिखाता है।
    showDialog(
      context: context,
      builder: (BuildContext context) {
        // PlanSelectionDialog को यहाँ पर कॉल किया गया है।
        return PlanSelectionDialog(
          onCardCreated: _addNewCard, // <<-- मुख्य बदलाव
        );
      },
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
        //backgroundColor: Colors.white,
        //elevation: 1,
        automaticallyImplyLeading: false, // बैक बटन हटाएँ अगर जरूरत न हो
        // actions: [
        //   // टॉप राइट में एडिट आइकन (पेंसिल)
        //   IconButton(
        //     icon: const Icon(Icons.edit, color: Colors.black54),
        //     onPressed: () {
        //       // AppBar Edit Action
        //       _showActionSnackbar('AppBar Edit', 'List');
        //     },
        //   ),
        //   const SizedBox(width: 8),
        // ],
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

            // List of Cards
            ...cards.map((card) {
              return CardItemWidget(
                card: card,
                // Delete & edit Logic
                onEdit: () =>
                    _showActionSnackbar('Edit Button', card.title),
                onDelete: () => _deleteCard(card),
                // other actions
                onPreview: () => _showActionSnackbar('Preview Button', card.title),
                onShare: () => _showActionSnackbar('Share Button', card.title),
              );
            }),
          ],
        ),
      ),
    );
  }
}
