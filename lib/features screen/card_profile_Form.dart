import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:lottie/lottie.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_colorpicker/flutter_colorpicker.dart';
import 'package:image_picker/image_picker.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:visiting_card/About%20&%20Services/about_group.dart';
import 'package:visiting_card/About%20&%20Services/service_group.dart';
import 'package:visiting_card/services/api_service.dart';
import 'package:flutter_cashfree_pg_sdk/api/cferrorresponse/cferrorresponse.dart';
import 'package:flutter_cashfree_pg_sdk/api/cfpayment/cfwebcheckoutpayment.dart';
import 'package:flutter_cashfree_pg_sdk/api/cfpaymentgateway/cfpaymentgatewayservice.dart';
import 'package:flutter_cashfree_pg_sdk/api/cfsession/cfsession.dart';
import 'package:flutter_cashfree_pg_sdk/utils/cfenums.dart';
import 'package:visiting_card/widgets/video_thumbnail_widget.dart';
import 'package:flutter_cashfree_pg_sdk/utils/cfexceptions.dart';
import 'package:visiting_card/SnackbarPro/app_snackbar.dart' as snack;

// --- 1. DATA MODEL FOR PLANS ---
class PlanModel {
  final String id;
  final String title;
  final String price;
  final String subPrice;
  final List<String> features;
  final Color primaryColor;
  final IconData icon;
  final Gradient? backgroundGradient;
  final bool isPopular;
  final String? badgeText;

  PlanModel({
    required this.id,
    required this.title,
    required this.price,
    this.subPrice = "",
    required this.features,
    required this.primaryColor,
    required this.icon,
    this.backgroundGradient,
    this.isPopular = false,
    this.badgeText,
  });
}

enum ContentType { success, failure, warning, info }

class CompleteProfileScreen extends StatefulWidget {
  final bool isFullAccess;
  final Function(Map<String, dynamic>)? onCardCreated;
  final Map<String, dynamic>? existingData;

  const CompleteProfileScreen({
    super.key,
    this.isFullAccess = true,
    this.onCardCreated,
    this.existingData,
  });

  @override
  State<CompleteProfileScreen> createState() => _CompleteProfileScreenState();
}

class _CompleteProfileScreenState extends State<CompleteProfileScreen>
    with SingleTickerProviderStateMixin {
  // --- WIZARD STATE ---
  int _currentStep = 0;
  bool _isLoading = false;
  // 🔥 UPDATE 1: Loading state alag variable mein rakhein
  bool _arePlansLoading = true;

  final ApiService _apiService = ApiService();

  // 💎 Card ID (To link steps)
  String? _tempCardId;

  // Form Keys
  final _step1FormKey = GlobalKey<FormState>();
  final _step2FormKey = GlobalKey<FormState>();
  final _step3FormKey = GlobalKey<FormState>();

  final GlobalKey _socialToggleKey = GlobalKey();
  final GlobalKey _socialLinksKey = GlobalKey();

  // --- CONTENT FORM STATE (For Step 4) ---
  final List<AboutGroup> aboutGroups = [AboutGroup()];
  final List<ServiceGroup> serviceGroups = [ServiceGroup()];

  late AnimationController _lottieController;

  List<PlanModel> _apiPlans = [];

  // Helper to split text into list
  List<String> _toList(String input) {
    return input
        .split('\n')
        .map((e) => e.trim())
        .where((e) => e.isNotEmpty)
        .toList();
  }

  // --- VARIABLES ---
  final ImagePicker _picker = ImagePicker();
  File? _businessLogo;
  File? _ownerImage;

  List<XFile> _galleryPhotos = [];
  List<File> _galleryVideos = []; // ✅ NEW (Add this)

  String? _serverBusinessLogoUrl;
  String? _serverOwnerImageUrl;

  List<String> _serverGalleryUrls = [];
  List<String> _serverVideoUrls = [];

  List<Map<String, dynamic>> _preservedOtherLinks = [];

  // Controllers
  final TextEditingController _fullNameController = TextEditingController();
  final TextEditingController _jobTitleController = TextEditingController();
  final TextEditingController _companyController = TextEditingController();
  final TextEditingController _taglineController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _mobileController = TextEditingController();
  final TextEditingController _addressController = TextEditingController();
  final TextEditingController _facebookController = TextEditingController();
  final TextEditingController _instagramController = TextEditingController();
  final TextEditingController _whatsappController = TextEditingController();

  Color _primaryColor = Colors.black;
  Color _secondaryColor = const Color(0xFFFFD700);
  bool _showSocialLinks = false;

  bool _useGradientBackground =
      false; // यह बताएगा कि API में ग्रेडिएंट भेजना है या सॉलिड कलर
  Color _gradientColor1 = const Color(0xFF1A2980); // ग्रेडिएंट का पहला कलर
  Color _gradientColor2 = const Color(0xFF26D0CE); // ग्रेडिएंट का दूसरा कलर

  // 💕 [NEW] Helper to check if we are in Edit Mode
  bool get _isEditMode => widget.existingData != null;

  bool _isCardPaid = false;

  // --- CHANGE 2: Function to Toggle and Auto-Scroll ---
  void _handleSocialToggle() {
    setState(() {
      _showSocialLinks = !_showSocialLinks;
    });

    // Wait for the UI frame to update
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_showSocialLinks) {
        // OPENING: Wait slightly for animation to start, then scroll to Links
        Future.delayed(const Duration(milliseconds: 100), () {
          if (_socialLinksKey.currentContext != null) {
            Scrollable.ensureVisible(
              _socialLinksKey.currentContext!,
              duration: const Duration(milliseconds: 600),
              curve: Curves.easeInOut,
              alignment: 0.0,
            );
          }
        });
      } else {
        // CLOSING: Scroll back up to the Button/Header
        if (_socialToggleKey.currentContext != null) {
          Scrollable.ensureVisible(
            _socialToggleKey.currentContext!,
            duration: const Duration(milliseconds: 500),
            curve: Curves.easeInOut,
          );
        }
      }
    });
  }

  // 🔥 MARK: NEW HELPER WIDGET FOR THEME TOGGLE
  Widget _buildThemeToggle({
    required String title,
    required IconData icon,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
          color: isSelected ? const Color(0xFFFFF4D6) : Colors.white,
          border: Border.all(
              color:
                  isSelected ? const Color(0xFFB88A00) : Colors.grey.shade300,
              width: isSelected ? 2 : 1),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Column(
          children: [
            Icon(icon,
                color: isSelected
                    ? const Color(0xFFB88A00)
                    : Colors.grey.shade600),
            const SizedBox(height: 5),
            Text(title,
                style: TextStyle(
                    color: isSelected
                        ? const Color(0xFFB88A00)
                        : Colors.grey.shade700,
                    fontWeight: FontWeight.bold,
                    fontSize: 13)),
          ],
        ),
      ),
    );
  }

  // 🎉 CHANGE 1: Function to Handle Direct Update (Skip Payment)
  void _handleDirectUpdate() async {
    if (_tempCardId == null) return;

    setState(() => _isLoading = true);

    try {
      SharedPreferences prefs = await SharedPreferences.getInstance();
      String? token = prefs.getString('auth_token');

      // 🔥 [MAJOR CHANGE] SYNC LOGIC STARTED
      // 1. Save karne se pehle Latest Links Fetch karein
      // Taki jo links 'social_links_page' se add kiye hain wo delete na ho jayein
      String finalSocialJson = await _fetchAndMergeLatestLinks();
      // 🔥 [MAJOR CHANGE] END

      List<File>? galleryFiles;
      if (_galleryPhotos != null)
        galleryFiles = _galleryPhotos!.map((e) => File(e.path)).toList();
      String toHex(Color c) => '#${c.value.toRadixString(16).substring(2)}';

      await _apiService.submitStep3(
        token: token!,
        cardId: _tempCardId!,
        primaryColor: toHex(_primaryColor),
        secondaryColor: toHex(_secondaryColor),
        // 🔥 MARK: Ab hum Latest Merged JSON bhejenge
        socialLinksJson: finalSocialJson,
        videoFiles: _galleryVideos,
        galleryImages: galleryFiles,
      );

      setState(() {
        _galleryPhotos.clear();
        _galleryVideos.clear();
      });

      // 🔶 2. Save Content Changes (Step 4 Logic)
      final aboutData = jsonEncode(aboutGroups
          .map((g) => {
                "heading": g.headingController.text.trim(),
                "content": g.contentController.text.trim(),
              })
          .toList());

      final servicesData = jsonEncode(serviceGroups
          .map((g) => {
                "heading": g.headingController.text.trim(),
                "items": _toList(g.itemsController.text),
              })
          .toList());

      await _apiService.submitStep4(
        token: token,
        cardId: _tempCardId!,
        aboutJson: aboutData,
        servicesJson: servicesData,
      );

      _lottieController.forward(from: 0);

      // Simulate a network delay for better UX (Optional)
      await Future.delayed(const Duration(seconds: 1));
      await Future.delayed(const Duration(seconds: 2));

      // Determine the ID to return (Prefer existing ID)
      String finalCardId = _tempCardId!;

      setState(() => _isLoading = false);

      showProSnackBar(
        context,
        message: "Card Updated Successfully!",
        type: ContentType.success,
      );

      // 🎉 Trigger Callback & Exit
      widget.onCardCreated?.call({
        'status': true,
        'card_id': finalCardId,
        'fullName': _fullNameController.text,
        'action': 'update', // Optional flag for your home screen
      });

      Navigator.pop(context);
    } catch (e) {
      // ✅ CATCH IMMEDIATELY AFTER TRY CLOSES
      setState(() => _isLoading = false);
      debugPrint("Update Error: $e");
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text("Error updating: $e")));
    }
  }

  // Cashfree Service Instance
  var cfPaymentGatewayService = CFPaymentGatewayService();

  @override
  void initState() {
    super.initState();
    _lottieController =
        AnimationController(vsync: this, duration: const Duration(seconds: 3));
    _fetchPackages();
    // Initialize Cashfree Callback
    cfPaymentGatewayService.setCallback(verifyPayment, onError);

    if (widget.existingData != null) {
      final data = widget.existingData!;

      // 👇 YAHAN SE CHANGES HAIN 2: Check Payment Status & Frictionless Jump
      // Backend se aane wali key yahan check karo (e.g., payment_status, is_paid, status)
      var pStatus = data['payment_status']?.toString().toLowerCase();
      var isPremium = data['is_premium'] ?? data['isPremium'];
      var isPaid = data['is_paid'] ?? data['isPaid'];
      var status = data['status']?.toString().toLowerCase();
      var isActiveFlag = data['isActive'] ?? data['is_active'];

      // Check if card is already paid/live
      if (pStatus == 'completed' ||
          pStatus == 'paid' ||
          pStatus == 'success' ||
          isPremium == true ||
          isPaid == 1 ||
          data['status'] == 'active') {
        _isCardPaid = true;
      } else {
        _isCardPaid = false; // Yani Card abhi DRAFT mein hai
      }

      // INDUSTRIAL MINDSET:
      if (!_isCardPaid) {
        // 1. Agar Draft hai toh sidha Step 4 pe jaake Payment Plan dikhao
        _currentStep = 4;
      } else {
        // 2. Agar Paid hai, toh Step 0 se start karo, taaki user sab kuch edit kar sake.
        // Jab wo Step 4 par pahuchega toh use 'Update & Save' dikhega.
        _currentStep = 0;
      }

      _fullNameController.text = data['fullName'] ?? '';
      _jobTitleController.text = data['jobTitle'] ?? '';
      _mobileController.text = data['mobile'] ?? '';
      _companyController.text = data['business'] ?? '';
      _taglineController.text = data['tagline'] ?? '';
      _emailController.text = data['email'] ?? '';
      _addressController.text = data['address'] ?? '';
      _facebookController.text = data['facebook'] ?? '';
      _instagramController.text = data['instagram'] ?? '';
      _whatsappController.text = data['whatsapp'] ?? '';

      var rawLinks =
          data['social_links'] ?? data['socialLinks'] ?? data['links'];

      // डीबग के लिए प्रिंट करें (Console में देखें)
      debugPrint("🔥 ORIGINAL SERVER LINKS: $rawLinks");

      if (rawLinks != null) {
        List<dynamic> parsedLinks = [];

        // अगर डेटा स्ट्रिंग में है तो उसे लिस्ट में बदलें
        if (rawLinks is String) {
          try {
            parsedLinks = jsonDecode(rawLinks);
          } catch (e) {}
        } else if (rawLinks is List) {
          parsedLinks = rawLinks;
        }

        // लूप चलाकर चेक करें
        for (var item in parsedLinks) {
          String platform =
              (item['platform'] ?? item['label'] ?? '').toString();
          String url = (item['url'] ?? item['link'] ?? '').toString();

          // प्लेटफार्म का नाम छोटा करें चेक करने के लिए
          String pLower = platform.toLowerCase().trim();

          // 1. अगर यह Facebook, Insta या Whatsapp है, तो फॉर्म में दिखाएं
          if (pLower == 'facebook') {
            if (_facebookController.text.isEmpty)
              _facebookController.text = url;
          } else if (pLower == 'instagram') {
            if (_instagramController.text.isEmpty)
              _instagramController.text = url;
          } else if (pLower == 'whatsapp') {
            if (_whatsappController.text.isEmpty)
              _whatsappController.text = url.replaceAll("https://wa.me/", "");
          }
          // 2. बाकी लिंक्स (YouTube etc) को हम अब Save/Update के टाइम LIVE fetch करेंगे
          // ताकी _preservedOtherLinks stale (पुराना) न रह जाये।
          else {
            _preservedOtherLinks.add({"platform": platform, "url": url});
          }
        }
      }

      // 💕 [CRITICAL CHANGE] Initialize ID for Edit Mode
      if (data['id'] != null) {
        _tempCardId = data['id'].toString();
        debugPrint("💕 Editing Existing Card ID: $_tempCardId");
      } else if (data['card_id'] != null) {
        _tempCardId = data['card_id'].toString();
        debugPrint("💕 Editing Existing Card ID: $_tempCardId");
      }

      // ... [Rest of initState logic for images/videos same as before] ...
      // 1. Business Logo Logic
      if (data['businessLogoPath'] != null) {
        String logoPath = data['businessLogoPath'].toString();
        if (logoPath.startsWith('http')) {
          _serverBusinessLogoUrl = logoPath;
        } else {
          _businessLogo = File(logoPath);
        }
      }

      // 2. Owner Image Logic
      if (data['ownerImagePath'] != null) {
        String ownerPath = data['ownerImagePath'].toString();
        if (ownerPath.startsWith('http')) {
          _serverOwnerImageUrl = ownerPath;
        } else {
          _ownerImage = File(ownerPath);
        }
      }

      if (data['primaryColor'] != null) {
        try {
          _primaryColor = Color(int.parse(data['primaryColor'].toString()));
        } catch (e) {}
      }
      if (data['secondaryColor'] != null) {
        try {
          _secondaryColor = Color(int.parse(data['secondaryColor'].toString()));
        } catch (e) {}
      }

      if (data['galleryData'] != null && data['galleryData'] is List) {
        List<dynamic> galleryList = data['galleryData'];
        for (var item in galleryList) {
          if (item['image_path'] != null) {
            _serverGalleryUrls.add(item['image_path'].toString());
          }
        }
      }

      if (data['videoData'] != null && data['videoData'] is List) {
        List<dynamic> videoList = data['videoData'];
        for (var item in videoList) {
          if (item['video_path'] != null) {
            _serverVideoUrls.add(item['video_path'].toString());
          }
        }
      }

      if (data['aboutData'] != null && data['aboutData'] is List) {
        List<dynamic> apiAbout = data['aboutData'];
        if (apiAbout.isNotEmpty) {
          aboutGroups.clear();
          for (var item in apiAbout) {
            var newGroup = AboutGroup();
            newGroup.headingController.text = item['heading'] ?? '';
            newGroup.contentController.text = item['content'] ?? '';
            aboutGroups.add(newGroup);
          }
        }
      }

      if (data['servicesData'] != null && data['servicesData'] is List) {
        List<dynamic> apiServices = data['servicesData'];
        if (apiServices.isNotEmpty) {
          serviceGroups.clear();
          for (var item in apiServices) {
            var newGroup = ServiceGroup();
            newGroup.headingController.text = item['heading'] ?? '';
            if (item['items'] != null && item['items'] is List) {
              List<dynamic> itemsList = item['items'];
              String joinedItems = itemsList
                  .map((i) => (i['item_name'] ?? '').toString())
                  .join('\n');
              newGroup.itemsController.text = joinedItems;
            }
            serviceGroups.add(newGroup);
          }
        }
      }
    }
  }

  // start🔥 [NEW METHOD] Smart Helper Method to handle both URL and Username
  String _formatSocialUrl(String platform, String input) {
    String val = input.trim();
    if (val.isEmpty) return "";

    // 1. Agar user ne '@' lagaya hai toh usko hata do
    if (val.startsWith('@')) {
      val = val.substring(1);
    }

    // 2. Agar proper URL hai, toh waise hi return karo
    if (val.startsWith('http://') || val.startsWith('https://')) {
      return val;
    }

    // 3. Agar 'www.' se shuru hota hai par 'http' nahi hai
    if (val.startsWith('www.')) {
      return 'https://$val';
    }

    String pLower = platform.toLowerCase();

    // 4. Agar string mein platform ka domain pehle se hai (eg: facebook.com/user)
    if (val.contains('$pLower.com') ||
        val.contains('t.me') ||
        val.contains('youtu')) {
      return 'https://$val';
    }

    // 5. Agar sirf Username hai, toh Base URL automatically add karo
    switch (pLower) {
      case 'facebook':
        return 'https://www.facebook.com/$val';
      case 'instagram':
        return 'https://www.instagram.com/$val';
      case 'snapchat':
        return 'https://www.snapchat.com/add/$val';
      case 'telegram':
        return 'https://t.me/$val';
      case 'youtube':
        return 'https://www.youtube.com/@$val'; // Modern YouTube handle format
      case 'twitter':
      case 'x':
        return 'https://twitter.com/$val';
      case 'linkedin':
        return 'https://www.linkedin.com/in/$val';
      default:
        return val; // Fallback ke liye as it is return kar do
    }
  }
  //................................end

  Future<String> _fetchAndMergeLatestLinks() async {
    List<Map<String, String>> finalLinks = [];

    // 1. Koshish karein ki API se latest data mile (Other links ke liye)
    // Taaki agar user ne 'media_uploads_screen' se kuch add kiya ho to wo delete na ho.
    try {
      if (_tempCardId != null) {
        // Use ApiService static or instance method to get card details
        // Assuming ApiService.fetchCardMedia is the method used in media screen
        final response = await ApiService.fetchCardMedia(_tempCardId!);

        if (response['status'] == true && response['data'] != null) {
          List<dynamic> serverLinks = response['data']['social'] ?? [];

          for (var item in serverLinks) {
            String p = (item['platform'] ?? item['label'] ?? '').toString();
            String u = (item['url'] ?? item['link'] ?? '').toString();
            String pLower = p.toLowerCase();

            // 🔥 Logic: Facebook, Insta, Whatsapp ko chhod do (Kyunki wo Form ke control mein hain)
            // Baaki sab (YouTube, LinkedIn etc) ko preserve karo
            if (pLower != 'facebook' &&
                pLower != 'instagram' &&
                pLower != 'whatsapp') {
              finalLinks.add({
                "platform": p, // Keep original casing
                "url": u
              });
              debugPrint("✅ Preserved from Server Sync: $p");
            }
          }
        }
      }
    } catch (e) {
      debugPrint(
          "⚠️ Could not fetch latest links, falling back to initial data: $e");
      // Agar API fail ho jaye, to fallback karein purane logic par
      for (var link in _preservedOtherLinks) {
        finalLinks.add({
          "platform": link['platform'].toString(),
          "url": link['url'].toString()
        });
      }
    }

    // Agar API call ke baad bhi empty hai (First time creation), to fallback use karein
    if (finalLinks.isEmpty &&
        _preservedOtherLinks.isNotEmpty &&
        _tempCardId == null) {
      for (var link in _preservedOtherLinks) {
        finalLinks.add({
          "platform": link['platform'].toString(),
          "url": link['url'].toString()
        });
      }
    }

    // 2. Ab Form wale FB/Insta/WA add karein
    // if (_facebookController.text.trim().isNotEmpty) {
    //   finalLinks.add({"platform": "Facebook", "url": _facebookController.text.trim()});
    // }
    // if (_instagramController.text.trim().isNotEmpty) {
    //   finalLinks.add({"platform": "Instagram", "url": _instagramController.text.trim()});
    // }
    // 2. Ab Form wale FB/Insta/WA add karein
    // 🔥 [UPDATED] Yahan humne _formatSocialUrl helper lagaya hai
    if (_facebookController.text.trim().isNotEmpty) {
      finalLinks.add({
        "platform": "Facebook",
        "url": _formatSocialUrl("Facebook", _facebookController.text)
      });
    }
    if (_instagramController.text.trim().isNotEmpty) {
      finalLinks.add({
        "platform": "Instagram",
        "url": _formatSocialUrl("Instagram", _instagramController.text)
      });
    }
    if (_whatsappController.text.trim().isNotEmpty) {
      String wa = _whatsappController.text.trim();
      if (!wa.startsWith('http')) wa = "https://wa.me/$wa";
      finalLinks.add({"platform": "WhatsApp", "url": wa});
    }

    debugPrint("🚀 Final Synced Uploading Links: ${jsonEncode(finalLinks)}");
    return jsonEncode(finalLinks);
  }

  // 🔥 MARK: Cashfree Error Callback
  void onError(CFErrorResponse errorResponse, String orderId) {
    debugPrint("Cashfree Error: ${errorResponse.getMessage()}");
    snack.AppSnackBar.show(
      context,
      message: "Payment Failed: ${errorResponse.getMessage()}",
      type: snack.ContentType.failure,
    );
    // ScaffoldMessenger.of(context).showSnackBar(
    //   SnackBar(
    //       content: Text("Payment Failed: ${errorResponse.getMessage()}"),
    //       backgroundColor: Colors.red),
    // );
    setState(() => _isLoading = false);
  }

  // ... [verifyPayment Logic Same as Before] ...
  void verifyPayment(String orderId) async {
    debugPrint("Gateway Success. Verifying with Server for Order: $orderId");
    final response = await _apiService.verifyPayment(orderId);
    setState(() => _isLoading = false);

    if (response['status'] == true) {
      widget.onCardCreated?.call({
        'status': true,
        'card_id': _tempCardId,
        'order_id': orderId,
        'fullName': _fullNameController.text,
        'jobTitle': _jobTitleController.text,
        'isPremium': true
      });
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
            content: Text("Payment Successful! Plan Activated."),
            backgroundColor: Colors.green),
      );
      Navigator.pop(context);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
            content: Text(response['message'] ?? "Payment Verification Failed"),
            backgroundColor: Colors.red),
      );
    }
  }

  // ... [Remove Photo/Video Logic Same as Before] ...
  void _removePhoto(int index, {bool isServer = false}) {
    setState(() {
      if (isServer) {
        _serverGalleryUrls.removeAt(index);
      } else {
        _galleryPhotos.removeAt(index);
      }
    });
  }

  void _removeVideo(int index, {bool isServer = false}) {
    setState(() {
      if (isServer) {
        _serverVideoUrls.removeAt(index);
      } else {
        _galleryVideos.removeAt(index);
      }
    });
  }

  // ... [Thumbnail Widget Same as Before] ...
  Widget _buildThumbnail(
      {required Widget child,
      required VoidCallback onRemove,
      bool isVideo = false}) {
    return Stack(
      clipBehavior: Clip.none,
      children: [
        Container(
          width: 70,
          height: 70,
          margin:
              const EdgeInsets.only(right: 12, top: 5, bottom: 5), // Spacing
          decoration: BoxDecoration(
              color: Colors.grey[200],
              borderRadius: BorderRadius.circular(12.5), // Rounded Corners
              border: Border.all(color: Color(0xFFE8C200)),
              boxShadow: [
                BoxShadow(
                    color: Colors.black.withOpacity(0.05),
                    blurRadius: 4,
                    offset: const Offset(0, 2))
              ]),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: child,
          ),
        ),
      ],
    );
  }

  // ... [Fetch Packages Same as Before] ...
  Future<void> _fetchPackages() async {
    setState(() => _arePlansLoading = true);

    try {
      final data = await _apiService.getPackages();
      if (data.isNotEmpty) {
        setState(() {
          _apiPlans = data.map((item) {
            String name = item['name'].toString();
            String price = item['price'].toString();
            String periodNum = item['period'].toString();
            String periodYear = item['period_type'] ?? "Yearly";
            String fullDuration = "$periodNum $periodYear";

            String nameLower = name.toLowerCase();
            Color pColor = Colors.blueGrey;
            IconData pIcon = Icons.credit_card;

            if (nameLower.contains('basic')) {
              pColor = const Color(0xFF607D8B);
              pIcon = Icons.credit_card;
            } else if (nameLower.contains('advance')) {
              pColor = const Color(0xFF009688);
              pIcon = FontAwesomeIcons.rocket;
            } else if (nameLower.contains('premium')) {
              pColor = const Color(0xFF673AB7);
              pIcon = FontAwesomeIcons.diamond;
            } else if (nameLower.contains('platinum')) {
              pColor = const Color(0xFFFF6F00);
              pIcon = FontAwesomeIcons.crown;
            } else if (nameLower.contains('enterprise')) {
              pColor = const Color(0xFF1565C0);
              pIcon = FontAwesomeIcons.building;
            }

            List<String> featuresList = [];
            if (item['features'] != null &&
                item['features'].toString().isNotEmpty) {
              featuresList = item['features']
                  .toString()
                  .split(',')
                  .map((e) => e.trim())
                  .toList();
            } else {
              featuresList = ['Standard Features'];
            }

            return PlanModel(
              id: item['id'].toString(),
              title: name,
              price: "₹$price",
              subPrice: fullDuration,
              features: featuresList,
              primaryColor: pColor,
              icon: pIcon,
              isPopular: item['highlight'] == true,
              badgeText: (item['highlight'] == true) ? 'Recommended' : null,
            );
          }).toList();
          _arePlansLoading = false;
        });
      } else {
        throw Exception("Empty Data");
      }
    } catch (e) {
      setState(() {
        _apiPlans = _PlanSelectionWidget.plans;
        _arePlansLoading = false;
      });
    }
  }

  @override
  void dispose() {
    for (var g in aboutGroups) g.dispose();
    for (var g in serviceGroups) g.dispose();
    _fullNameController.dispose();
    _jobTitleController.dispose();
    _companyController.dispose();
    _taglineController.dispose();
    _emailController.dispose();
    _mobileController.dispose();
    _addressController.dispose();
    _facebookController.dispose();
    _instagramController.dispose();
    _whatsappController.dispose();
    super.dispose();
    _lottieController.dispose();
  }

  // --- PICKER FUNCTIONS ---
  Future<void> _pickbusinessLogo() async {
    try {
      final XFile? pickedFile =
          await _picker.pickImage(source: ImageSource.gallery);
      if (pickedFile != null)
        setState(() => _businessLogo = File(pickedFile.path));
    } catch (e) {
      debugPrint('Error: $e');
    }
  }

  Future<void> _pickOwnerImage() async {
    try {
      final XFile? pickedFile =
          await _picker.pickImage(source: ImageSource.gallery);
      if (pickedFile != null)
        setState(() => _ownerImage = File(pickedFile.path));
    } catch (e) {
      debugPrint('Error: $e');
    }
  }

  Future<void> _pickCardPhotos() async {
    try {
      final List<XFile> images = await _picker.pickMultiImage();
      if (images.isNotEmpty) {
        setState(() {
          _galleryPhotos.addAll(images);
        });
        ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('${images.length} Photos Selected')));
      }
    } catch (e) {
      debugPrint('Error: $e');
    }
  }

  Future<void> _pickCardVideo() async {
    try {
      final XFile? video = await _picker.pickVideo(source: ImageSource.gallery);
      if (video != null) {
        setState(() {
          _galleryVideos.add(File(video.path));
        });
        ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Video Added Succesfully')));
      }
    } catch (e) {
      debugPrint('Error: $e');
    }
  }

  void showProSnackBar(
    BuildContext context, {
    required String message,
    required ContentType type,
  }) {
    final config = {
      ContentType.success: {
        'color': Colors.green.shade600,
        'icon': FontAwesomeIcons.circleCheck,
      },
      ContentType.failure: {
        'color': Colors.red.shade600,
        'icon': FontAwesomeIcons.circleXmark,
      },
      ContentType.warning: {
        'color': Colors.orange.shade700,
        'icon': FontAwesomeIcons.triangleExclamation,
      },
      ContentType.info: {
        'color': Colors.blueGrey.shade700,
        'icon': FontAwesomeIcons.circleInfo,
      },
    };

    final bgColor = config[type]!['color'] as Color;
    final icon = config[type]!['icon'] as IconData;

    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          behavior: SnackBarBehavior.floating,
          backgroundColor: bgColor,
          elevation: 2,
          margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
          duration: const Duration(seconds: 2),
          content: Row(
            children: [
              FaIcon(icon, color: Colors.white, size: 20),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  message,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
        ),
      );
  }

  // 💎 STEP PROCESSING LOGIC (Combined UI Steps with API Calls)
  Future<void> _processStepNavigation() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    String? token = prefs.getString('auth_token');

    if (token == null) {
      ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Authentication Error. Login again.")));
      return;
    }

    // --- CASE 1: Moving from Personal (0) to Business (1) ---
    if (_currentStep == 0) {
      if (_step1FormKey.currentState!.validate()) {
        setState(() => _isLoading = true);
        final response = await _apiService.submitStep1(
          token: token,
          fullName: _fullNameController.text,
          jobTitle: _jobTitleController.text,
          mobile: _mobileController.text,
          ownerImage: _ownerImage,
          cardId: _tempCardId,
        );
        setState(() => _isLoading = false);

        if (response['status'] == true) {
          var rawId = response['card_id'] ?? response['id'];
          if (rawId == null && response['data'] != null) {
            rawId = response['data']['id'] ?? response['data']['card_id'];
          }
          if (rawId != null) {
            _tempCardId = rawId.toString();
            setState(() => _currentStep = 1);
          } else {
            ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
                content: Text("Error: Card ID not found in response")));
          }
        } else {
          showProSnackBar(
            context,
            message: response['message'] ??
                response['error'] ??
                "Failed to save details",
            type: response['error'] != null
                ? ContentType.failure
                : ContentType.warning,
          );
        }
      }
    }
    // --- CASE 2: Business (1) -> Theme (2) ---
    else if (_currentStep == 1) {
      if (_step2FormKey.currentState!.validate()) {
        if (_tempCardId == null) {
          ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
              content: Text("Error: Card ID missing. Please restart form.")));
          return;
        }

        setState(() => _isLoading = true);
        final response = await _apiService.submitStep2(
          token: token,
          cardId: _tempCardId!,
          businessName: _companyController.text,
          tagline: _taglineController.text,
          email: _emailController.text,
          address: _addressController.text,
          businessLogo: _businessLogo,
        );
        setState(() => _isLoading = false);

        if (response['status'] == true) {
          setState(() => _currentStep = 2);
        } else {
          ScaffoldMessenger.of(context).showSnackBar(SnackBar(
              content: Text(response['message'] ?? "Failed to save details")));
        }
      }
    }
    // --- CASE 3: Theme (2) -> Content (3) ---
    else if (_currentStep == 2) {
      if (_step3FormKey.currentState!.validate()) {
        if (_tempCardId == null) {
          ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
              content: Text("Error: Card ID missing. Please restart form.")));
          return;
        }

        setState(() => _isLoading = true);

        // 🔥 MARK: Yahan par bhi hum latest links fetch karke merge karenge
        // (Wizard flow ke liye)
        String finalSocialJson = await _fetchAndMergeLatestLinks();

        List<File>? galleryFiles;
        if (_galleryPhotos != null)
          galleryFiles = _galleryPhotos!.map((e) => File(e.path)).toList();
        String toHex(Color c) => '#${c.value.toRadixString(16).substring(2)}';

        final response = await _apiService.submitStep3(
          token: token,
          cardId: _tempCardId!,
          primaryColor: toHex(_primaryColor),
          secondaryColor: toHex(_secondaryColor),
          socialLinksJson: finalSocialJson, // 🔥 UPDATED
          videoFiles: _galleryVideos,
          galleryImages: galleryFiles,
        );

        setState(() => _isLoading = false);

        if (response['status'] == true) {
          setState(() {
            _galleryPhotos.clear();
            _galleryVideos.clear();
            _currentStep = 3;
          });
        } else {
          ScaffoldMessenger.of(context).showSnackBar(SnackBar(
              content: Text(response['message'] ?? "Failed to save details")));
        }
      }
    }
    // --- CASE 4: Content (3) -> Plans (4) (UI ONLY) ---
    else if (_currentStep == 3) {
      if (_tempCardId == null) return;

      setState(() => _isLoading = true);

      final aboutData = jsonEncode(aboutGroups
          .map((g) => {
                "heading": g.headingController.text.trim(),
                "content": g.contentController.text.trim(),
              })
          .toList());

      final servicesData = jsonEncode(serviceGroups
          .map((g) => {
                "heading": g.headingController.text.trim(),
                "items": _toList(g.itemsController.text),
              })
          .toList());

      final response = await _apiService.submitStep4(
        token: token,
        cardId: _tempCardId!,
        aboutJson: aboutData,
        servicesJson: servicesData,
      );

      setState(() => _isLoading = false);

      if (response['status'] == true) {
        setState(() => _currentStep = 4);
      } else {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
            content: Text(response['message'] ?? "Failed to save content")));
      }
    }
  }

  // --- FINAL SUBMIT FUNCTION ---
  void _finalSubmit(PlanModel selectedPlan) async {
    if (_tempCardId == null) return;
    setState(() => _isLoading = true);

    SharedPreferences prefs = await SharedPreferences.getInstance();
    String? token = prefs.getString('auth_token');

    if (token == null) {
      setState(() => _isLoading = false);
      ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Auth Error: Token missing")));
      return;
    }

    try {
      final initResponse = await _apiService.initiatePayment(
        token: token,
        cardId: _tempCardId!,
        packageId: selectedPlan.id,
      );

      if (initResponse['status'] == true && initResponse['data'] != null) {
        String paymentSessionId = initResponse['data']['payment_session_id'];
        String orderId = initResponse['data']['order_id'];
        //payment set like dumy(SANDBOX) / real(PRODUCTION)
        var session = CFSessionBuilder()
            .setEnvironment(CFEnvironment.PRODUCTION)
            .setOrderId(orderId)
            .setPaymentSessionId(paymentSessionId)
            .build();

        var cfWebCheckout =
            CFWebCheckoutPaymentBuilder().setSession(session).build();

        cfPaymentGatewayService.doPayment(cfWebCheckout);
      } else {
        setState(() => _isLoading = false);
        if (_isEditMode) {
          widget.onCardCreated?.call({
            'status': true,
            'card_id': _tempCardId,
            'fullName': _fullNameController.text
          });
          Navigator.pop(context);
          snack.AppSnackBar.show(
            context,
            message: "Changes Saved!",
            type: snack.ContentType.success,
          );
        } else {
          ScaffoldMessenger.of(context).showSnackBar(SnackBar(
              content: Text(initResponse['message'] ?? "Error"),
              backgroundColor: Colors.red));
        }
      }
    } catch (e) {
      setState(() => _isLoading = false);
      debugPrint("Payment Exception: $e");
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text("Error: $e")));
    }
  }

  // [BUILD METHOD KE ANDAR KE WIDGETS SAME HAIN]
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          Container(
            decoration: const BoxDecoration(
              image: DecorationImage(
                image: AssetImage('assets/background-bg.jpg'),
                fit: BoxFit.cover,
              ),
            ),
          ),
          Positioned(
            top: 40,
            left: 10,
            child: GestureDetector(
              onTap: () => Navigator.pop(context),
              child: Container(
                padding:
                    const EdgeInsets.symmetric(vertical: 16.0, horizontal: 4.0),
                decoration: BoxDecoration(
                  color: Colors.grey.withOpacity(0.10),
                  shape: BoxShape.circle,
                ),
                child: Tooltip(
                    message: "Back",
                    child: const Icon(Icons.arrow_back_rounded,
                        color: Colors.black87)),
              ),
            ),
          ),
          SafeArea(
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 15),
                  child: Text(
                    widget.isFullAccess ? 'Card Form' : 'Card Form',
                    style: const TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                        color: Colors.black87),
                  ),
                ),
                Expanded(
                  child: Container(
                    margin: const EdgeInsets.symmetric(
                        horizontal: 8.0, vertical: 5.0),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.95),
                      borderRadius: BorderRadius.circular(20),
                      boxShadow: [
                        BoxShadow(color: Colors.black26, blurRadius: 8.0)
                      ],
                    ),
                    child: Theme(
                      data: Theme.of(context).copyWith(
                        colorScheme:
                            const ColorScheme.light(primary: Color(0xFFE8C200)),
                        canvasColor: Colors.transparent,
                      ),
                      child: Stepper(
                        onStepTapped: (index) {
                          if (index < _currentStep)
                            setState(() => _currentStep = index);
                        },
                        stepIconBuilder: (stepIndex, stepState) {
                          // [Icons Logic Same as before]
                          IconData stepIcon;
                          switch (stepIndex) {
                            case 0:
                              stepIcon = FontAwesomeIcons.user;
                              break;
                            case 1:
                              stepIcon = FontAwesomeIcons.building;
                              break;
                            case 2:
                              stepIcon = FontAwesomeIcons.palette;
                              break;
                            case 3:
                              stepIcon = FontAwesomeIcons.fileLines;
                              break;
                            case 4:
                              stepIcon = FontAwesomeIcons.creditCard;
                              break;
                            default:
                              stepIcon = Icons.circle;
                          }
                          Color circleColor;
                          Color iconColor;
                          if (_currentStep == stepIndex) {
                            circleColor = const Color(0xFFFFD70B);
                            iconColor = Colors.black;
                          } else if (_currentStep > stepIndex) {
                            circleColor = const Color(0xFFFFD700);
                            iconColor = Colors.white;
                          } else {
                            circleColor = Colors.grey.shade300;
                            iconColor = Colors.grey.shade700;
                          }
                          return Container(
                            width: 40,
                            height: 40,
                            decoration: BoxDecoration(
                              color: circleColor,
                              shape: BoxShape.circle,
                              boxShadow: _currentStep == stepIndex
                                  ? [
                                      BoxShadow(
                                          color: Colors.orange.withOpacity(0.5),
                                          blurRadius: 6,
                                          spreadRadius: 2)
                                    ]
                                  : null,
                            ),
                            child: Center(
                              child: Icon(stepIcon, size: 18, color: iconColor),
                            ),
                          );
                        },
                        type: StepperType.horizontal,
                        physics: const ClampingScrollPhysics(),
                        currentStep: _currentStep,
                        elevation: 0,
                        controlsBuilder: (context, details) {
                          if (_currentStep == 4) {
                            // 👇 YAHAN SE CHANGES HAIN 3: Check _isCardPaid
                            if (_isEditMode && _isCardPaid) {
                              // Agar PAID card edit ho raha hai, toh back button chupao
                              return const SizedBox.shrink();
                            }
                            // Agar UNPAID (Draft) card hai, toh back button dikhao
                            // taaki wo peeche jaake form edit kar sake
                            // ☝️ YAHAN TAK CHANGES HAIN 3
                            return Padding(
                              padding: const EdgeInsets.only(top: 10.0),
                              child: OutlinedButton(
                                onPressed: details.onStepCancel,
                                style: OutlinedButton.styleFrom(
                                  minimumSize: const Size(double.infinity, 45),
                                  side: const BorderSide(color: Colors.black54),
                                ),
                                child: const Text("BACK TO CONTENT",
                                    style: TextStyle(color: Colors.black87)),
                              ),
                            );
                          }
                          return Padding(
                            padding: const EdgeInsets.only(top: 30.0),
                            child: Row(
                              children: [
                                if (_currentStep != 0)
                                  Expanded(
                                    child: OutlinedButton(
                                      onPressed: details.onStepCancel,
                                      style: OutlinedButton.styleFrom(
                                        padding: const EdgeInsets.symmetric(
                                            vertical: 15),
                                        side: const BorderSide(
                                            color: Colors.black54),
                                        shape: RoundedRectangleBorder(
                                            borderRadius:
                                                BorderRadius.circular(10)),
                                      ),
                                      child: const Text("BACK",
                                          style:
                                              TextStyle(color: Colors.black87)),
                                    ),
                                  ),
                                if (_currentStep != 0)
                                  const SizedBox(width: 15),
                                Expanded(
                                  child: ElevatedButton(
                                    onPressed: _processStepNavigation,
                                    style: ElevatedButton.styleFrom(
                                      padding: const EdgeInsets.symmetric(
                                          vertical: 15),
                                      backgroundColor: const Color(0xFFFFDB1D),
                                      foregroundColor: Colors.black,
                                      shape: RoundedRectangleBorder(
                                          borderRadius:
                                              BorderRadius.circular(10)),
                                    ),
                                    child: Text(
                                      _currentStep == 3
                                          ? (_isEditMode
                                              ? "REVIEW UPDATE"
                                              : "SELECT PLAN")
                                          : "NEXT STEP",
                                      style: const TextStyle(
                                          fontWeight: FontWeight.bold),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          );
                        },
                        onStepContinue: _processStepNavigation,
                        onStepCancel: () {
                          if (_currentStep > 0)
                            setState(() => _currentStep -= 1);
                        },
                        steps: [
                          // --- STEP 0: PERSONAL ---
                          Step(
                            state: _currentStep > 0
                                ? StepState.complete
                                : StepState.indexed,
                            isActive: _currentStep >= 0,
                            title: const SizedBox.shrink(),
                            content: Form(
                              key: _step1FormKey,
                              child: Column(
                                children: [
                                  const SizedBox(height: 10),
                                  _buildOwnerImageButton(),
                                  const SizedBox(height: 20),
                                  _buildLabel('Owner Name *'),
                                  _buildTextField(
                                      _fullNameController,
                                      'Enter Name',
                                      (v) => v!.isEmpty ? 'Required' : null),
                                  _buildLabel('Job Title'),
                                  _buildTextField(
                                      _jobTitleController, 'Job Title', null),
                                  if (widget.isFullAccess) ...[
                                    _buildLabel('Mobile Number'),
                                    _buildNumberField(_mobileController,
                                        'Enter Mobile Number', (val) {
                                      if (val == null || val.isEmpty)
                                        return 'Required';
                                      if (val.length != 10)
                                        return 'Must be exactly 10 digits';
                                      return null;
                                    }),
                                  ],
                                ],
                              ),
                            ),
                          ),
                          // --- STEP 1: BUSINESS ---
                          Step(
                            state: _currentStep > 1
                                ? StepState.complete
                                : StepState.indexed,
                            isActive: _currentStep >= 1,
                            title: const SizedBox.shrink(),
                            content: Form(
                              key: _step2FormKey,
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Center(child: _buildBusinessLogoHeader()),
                                  const SizedBox(height: 15),
                                  _buildLabel('Business Name'),
                                  _buildTextField(
                                      _companyController,
                                      'Tech Solutions',
                                      (v) => v!.isEmpty ? 'Required' : null),
                                  _buildLabel('Business Tagline'),
                                  _buildTextField(
                                      _taglineController, 'Your Tagline', null),
                                  _buildLabel('Email'),
                                  _buildTextField(
                                      _emailController,
                                      'business@mail.com',
                                      (v) => v!.isNotEmpty && !v.contains('@')
                                          ? 'Invalid'
                                          : null),
                                  if (widget.isFullAccess) ...[
                                    _buildLabel('Address'),
                                    _buildTextField(
                                        _addressController,
                                        '123 Street, City',
                                        null,
                                        TextInputType.streetAddress,
                                        2),
                                  ],
                                ],
                              ),
                            ),
                          ),
                          // --- STEP 2: THEME & MEDIA ---
                          Step(
                            state: _currentStep > 2
                                ? StepState.complete
                                : StepState.indexed,
                            isActive: _currentStep >= 2,
                            title: const SizedBox.shrink(),
                            content: Form(
                              key: _step3FormKey,
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Text("Card Appearance",
                                      style: TextStyle(
                                          fontSize: 18,
                                          fontWeight: FontWeight.bold)),
                                  const SizedBox(height: 15),
                                  Row(
                                    children: [
                                      Expanded(
                                        child: _buildThemeToggle(
                                            title: "Solid Color",
                                            icon: Icons.format_color_fill,
                                            isSelected: !_useGradientBackground,
                                            onTap: () => setState(() =>
                                                _useGradientBackground =
                                                    false)),
                                      ),
                                      const SizedBox(width: 15),
                                      Expanded(
                                        child: _buildThemeToggle(
                                            title: "Gradient",
                                            icon: Icons.gradient,
                                            isSelected: _useGradientBackground,
                                            onTap: () => setState(() =>
                                                _useGradientBackground = true)),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 12.0),
                                  AnimatedCrossFade(
                                    duration: const Duration(milliseconds: 400),
                                    crossFadeState: _useGradientBackground
                                        ? CrossFadeState.showSecond
                                        : CrossFadeState.showFirst,
                                    firstChild: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        _buildColorPicker(
                                            "Primary / Background Color",
                                            _primaryColor,
                                            (c) => setState(
                                                () => _primaryColor = c)),
                                        const SizedBox(height: 10),
                                        _buildColorPicker(
                                            "Secondary Color",
                                            _secondaryColor,
                                            (c) => setState(
                                                () => _secondaryColor = c)),
                                      ],
                                    ),
                                    secondChild: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        const Text("Gradient Preview",
                                            style: TextStyle(
                                                fontWeight: FontWeight.w600,
                                                fontSize: 14)),
                                        const SizedBox(height: 8),
                                        Container(
                                          height: 70,
                                          width: double.infinity,
                                          decoration: BoxDecoration(
                                            borderRadius:
                                                BorderRadius.circular(10),
                                            gradient: LinearGradient(
                                              colors: [
                                                _gradientColor1,
                                                _gradientColor2
                                              ],
                                              begin: Alignment.topLeft,
                                              end: Alignment.bottomRight,
                                            ),
                                            border: Border.all(
                                                color: Colors.grey.shade300),
                                            boxShadow: const [
                                              BoxShadow(
                                                  color: Colors.black12,
                                                  blurRadius: 4,
                                                  offset: Offset(0, 2))
                                            ],
                                          ),
                                          child: const Center(
                                            child: Text("Card Preview Color",
                                                style: TextStyle(
                                                    color: Colors.white,
                                                    fontWeight: FontWeight.bold,
                                                    fontSize: 16)),
                                          ),
                                        ),
                                        const SizedBox(height: 15),
                                        _buildColorPicker(
                                            "Gradient Color 1 (Start)",
                                            _gradientColor1,
                                            (c) => setState(
                                                () => _gradientColor1 = c)),
                                        const SizedBox(height: 10),
                                        _buildColorPicker(
                                            "Gradient Color 2 (End)",
                                            _gradientColor2,
                                            (c) => setState(
                                                () => _gradientColor2 = c)),
                                        const SizedBox(height: 10),
                                        _buildColorPicker(
                                            "Secondary / Text Color",
                                            _secondaryColor,
                                            (c) => setState(
                                                () => _secondaryColor = c)),
                                      ],
                                    ),
                                  ),
                                  const SizedBox(height: 10),
                                  const Divider(),
                                  const SizedBox(height: 10),
                                  const Text("Gallery & Video",
                                      style: TextStyle(
                                          fontSize: 18,
                                          fontWeight: FontWeight.bold)),
                                  const SizedBox(height: 10),
                                  Row(
                                    children: [
                                      Expanded(
                                        child: _buildMediaButton(
                                            icon: Icons.image,
                                            label: (_galleryPhotos == null &&
                                                    _serverGalleryUrls.isEmpty)
                                                ? 'Add Photos'
                                                : '${_serverGalleryUrls.length + (_galleryPhotos?.length ?? 0)} Photos',
                                            isSelected: _galleryPhotos !=
                                                    null ||
                                                _serverGalleryUrls.isNotEmpty,
                                            onTap: _pickCardPhotos),
                                      ),
                                      const SizedBox(width: 15),
                                      Expanded(
                                        child: _buildMediaButton(
                                            icon: Icons.video_collection,
                                            label: (_galleryVideos.isEmpty &&
                                                    _serverVideoUrls.isEmpty)
                                                ? 'Add Video'
                                                : '${_serverVideoUrls.length + _galleryVideos.length} Videos',
                                            isSelected:
                                                _galleryVideos.isNotEmpty ||
                                                    _serverVideoUrls.isNotEmpty,
                                            onTap: _pickCardVideo),
                                      ),
                                    ],
                                  ),
                                  // 🔶 PHOTO PREVIEW SECTION
                                  if ((_galleryPhotos != null &&
                                          _galleryPhotos!.isNotEmpty) ||
                                      _serverGalleryUrls.isNotEmpty) ...[
                                    const SizedBox(height: 12),
                                    const Text("Selected Photos:",
                                        style: TextStyle(
                                            fontSize: 12,
                                            color: Colors.grey,
                                            fontWeight: FontWeight.bold)),
                                    const SizedBox(height: 5),
                                    SizedBox(
                                      height: 80,
                                      child: ListView(
                                        scrollDirection: Axis.horizontal,
                                        children: [
                                          ...List.generate(
                                              _serverGalleryUrls.length,
                                              (index) {
                                            return _buildThumbnail(
                                              onRemove: () => _removePhoto(
                                                  index,
                                                  isServer: true),
                                              child: Image.network(
                                                _serverGalleryUrls[index],
                                                fit: BoxFit.cover,
                                                width: double.infinity,
                                                height: double.infinity,
                                              ),
                                            );
                                          }),
                                          if (_galleryPhotos != null)
                                            ...List.generate(
                                                _galleryPhotos!.length,
                                                (index) {
                                              return _buildThumbnail(
                                                onRemove: () => _removePhoto(
                                                    index,
                                                    isServer: false),
                                                child: Image.file(
                                                  File(_galleryPhotos![index]
                                                      .path),
                                                  fit: BoxFit.cover,
                                                  width: double.infinity,
                                                  height: double.infinity,
                                                ),
                                              );
                                            }),
                                        ],
                                      ),
                                    ),
                                  ],

                                  // 🔶 VIDEO PREVIEW SECTION
                                  if (_galleryVideos.isNotEmpty ||
                                      _serverVideoUrls.isNotEmpty) ...[
                                    const SizedBox(height: 12),
                                    const Text("Selected Videos:",
                                        style: TextStyle(
                                            fontSize: 12,
                                            color: Colors.grey,
                                            fontWeight: FontWeight.bold)),
                                    const SizedBox(height: 5),
                                    SizedBox(
                                      height: 80,
                                      child: ListView(
                                        scrollDirection: Axis.horizontal,
                                        children: [
                                          ...List.generate(
                                              _serverVideoUrls.length, (index) {
                                            return _buildThumbnail(
                                              isVideo: true,
                                              onRemove: () => _removeVideo(
                                                  index,
                                                  isServer: true),
                                              child: VideoThumbnailItem(
                                                videoPath:
                                                    _serverVideoUrls[index],
                                                isNetwork: true, // Server URL
                                              ),
                                            );
                                          }),
                                          ...List.generate(
                                              _galleryVideos.length, (index) {
                                            return _buildThumbnail(
                                              isVideo: true,
                                              onRemove: () => _removeVideo(
                                                  index,
                                                  isServer: false),
                                              child: VideoThumbnailItem(
                                                videoPath:
                                                    _galleryVideos[index].path,
                                                isNetwork: false, // Local File
                                              ),
                                            );
                                          }),
                                        ],
                                      ),
                                    ),
                                  ],

                                  const SizedBox(height: 20),
                                  const Divider(),
                                  const SizedBox(height: 10),
                                  const Text("Social Links",
                                      style: TextStyle(
                                          fontSize: 18,
                                          fontWeight: FontWeight.bold)),
                                  const SizedBox(height: 10),
                                  Container(
                                    key: _socialToggleKey,
                                    child: OutlinedButton.icon(
                                      onPressed: _handleSocialToggle,
                                      icon: Icon(_showSocialLinks
                                          ? Icons.keyboard_arrow_up
                                          : Icons.link),
                                      label: Text(_showSocialLinks
                                          ? "Hide Social Links"
                                          : "Add Social Media Links"),
                                      style: OutlinedButton.styleFrom(
                                          minimumSize:
                                              const Size(double.infinity, 45),
                                          foregroundColor: Colors.black87),
                                    ),
                                  ),
                                  AnimatedCrossFade(
                                    firstChild:
                                        const SizedBox(width: double.infinity),
                                    secondChild: Column(
                                      children: [
                                        const SizedBox(height: 10),
                                        _buildSocialField(
                                            'Facebook URL',
                                            _facebookController,
                                            FontAwesomeIcons.facebook,
                                            const Color(0xFF1877F2)),
                                        _buildSocialField(
                                            'Instagram URL',
                                            _instagramController,
                                            FontAwesomeIcons.instagram,
                                            const Color(0xFFE4405F)),
                                        const SizedBox(height: 15),
                                        _buildNumberField(_whatsappController,
                                            'WhatsApp Number', (val) {
                                          if (val!.isNotEmpty &&
                                              val.length != 10)
                                            return 'Must be 10 digits';
                                          return null;
                                        },
                                            icon: FontAwesomeIcons.whatsapp,
                                            iconColor: const Color(0xFF25D366)),
                                      ],
                                    ),
                                    crossFadeState: _showSocialLinks
                                        ? CrossFadeState.showSecond
                                        : CrossFadeState.showFirst,
                                    duration: const Duration(milliseconds: 700),
                                    sizeCurve: Curves.easeInOutQuart,
                                  ),
                                ],
                              ),
                            ),
                          ),
                          // --- STEP 3: CONTENT ---
                          Step(
                            state: _currentStep > 3
                                ? StepState.complete
                                : StepState.indexed,
                            isActive: _currentStep >= 3,
                            title: const SizedBox.shrink(),
                            content: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text("About Section",
                                    style: TextStyle(
                                        fontSize: 18,
                                        fontWeight: FontWeight.bold)),
                                const SizedBox(height: 8),
                                ...List.generate(aboutGroups.length, (index) {
                                  final group = aboutGroups[index];
                                  return Card(
                                    color: Colors.grey[50],
                                    margin: const EdgeInsets.only(bottom: 12),
                                    child: Padding(
                                      padding: const EdgeInsets.all(12),
                                      child: Column(
                                        children: [
                                          _buildTextField(
                                              group.headingController,
                                              "Heading (e.g. Our Journey)",
                                              null),
                                          const SizedBox(height: 8),
                                          _buildTextField(
                                              group.contentController,
                                              "Content description...",
                                              null,
                                              TextInputType.multiline,
                                              3),
                                          if (aboutGroups.length > 1)
                                            Align(
                                              alignment: Alignment.centerRight,
                                              child: TextButton(
                                                onPressed: () => setState(() =>
                                                    aboutGroups
                                                        .removeAt(index)),
                                                child: const Text("Remove",
                                                    style: TextStyle(
                                                        color: Colors.red)),
                                              ),
                                            ),
                                        ],
                                      ),
                                    ),
                                  );
                                }),
                                TextButton.icon(
                                  onPressed: () => setState(
                                      () => aboutGroups.add(AboutGroup())),
                                  icon: const Icon(Icons.add),
                                  label: const Text("Add Another Section"),
                                ),
                                const Divider(height: 30),
                                const Text("Services Section",
                                    style: TextStyle(
                                        fontSize: 18,
                                        fontWeight: FontWeight.bold)),
                                const SizedBox(height: 8),
                                ...List.generate(serviceGroups.length, (index) {
                                  final group = serviceGroups[index];
                                  return Card(
                                    color: Colors.grey[50],
                                    margin: const EdgeInsets.only(bottom: 12),
                                    child: Padding(
                                      padding: const EdgeInsets.all(12),
                                      child: Column(
                                        children: [
                                          _buildTextField(
                                              group.headingController,
                                              "Category (e.g. For Men)",
                                              null),
                                          const SizedBox(height: 8),
                                          _buildTextField(
                                              group.itemsController,
                                              "Items (one per line)",
                                              null,
                                              TextInputType.multiline,
                                              3),
                                          if (serviceGroups.length > 1)
                                            Align(
                                              alignment: Alignment.centerRight,
                                              child: TextButton(
                                                onPressed: () => setState(() =>
                                                    serviceGroups
                                                        .removeAt(index)),
                                                child: const Text("Remove",
                                                    style: TextStyle(
                                                        color: Colors.red)),
                                              ),
                                            ),
                                        ],
                                      ),
                                    ),
                                  );
                                }),
                                TextButton.icon(
                                  onPressed: () => setState(
                                      () => serviceGroups.add(ServiceGroup())),
                                  icon: const Icon(Icons.add),
                                  label: const Text("Add Service Category"),
                                ),
                                const SizedBox(height: 0),
                              ],
                            ),
                          ),
                          // --- STEP 4: PLANS ---
                          Step(
                            state: _currentStep == 4
                                ? StepState.editing
                                : StepState.indexed,
                            isActive: _currentStep >= 4,
                            title: const SizedBox.shrink(),

                            // 👇 YAHAN SE CHANGES HAIN 4: Condition update ki
                            content: (_isEditMode && _isCardPaid)
                                // ☝️ YAHAN TAK CHANGES HAIN 4
                                ? Container(
                                    width: double.infinity,
                                    padding: const EdgeInsets.all(20),
                                    child: Column(
                                      children: [
                                        SizedBox(
                                          height: 100,
                                          width: 100,
                                          child: Lottie.asset(
                                            'assets/icons/Ok Checked Complete Done Accept Apply.json',
                                            controller: _lottieController,
                                            repeat: false,
                                            fit: BoxFit.contain,
                                          ),
                                        ),
                                        const SizedBox(height: 20),
                                        const Text(
                                          "Ready to Update ?",
                                          style: TextStyle(
                                              fontSize: 20,
                                              fontWeight: FontWeight.bold),
                                        ),
                                        const SizedBox(height: 10),
                                        const Text(
                                          "Your changes have been captured.\n Click below to save your card details.",
                                          textAlign: TextAlign.center,
                                          style: TextStyle(color: Colors.grey),
                                        ),
                                        const SizedBox(height: 25),
                                        //update button.....
                                        SizedBox(
                                          width: double.infinity,
                                          height: 50.0,
                                          child: ElevatedButton.icon(
                                            onPressed: _isLoading
                                                ? null
                                                : _handleDirectUpdate, // Calls the logic we added above
                                            style: ElevatedButton.styleFrom(
                                              backgroundColor:
                                                  Colors.green[700],
                                              foregroundColor: Colors.white,
                                              shape: RoundedRectangleBorder(
                                                borderRadius:
                                                    BorderRadius.circular(25.0),
                                              ),
                                              elevation: 1.5,
                                            ),
                                            icon: const Icon(
                                                Icons.save_as_rounded,
                                                size: 25),
                                            label: const Text(
                                              "UPDATE & SAVE",
                                              style: TextStyle(
                                                  fontSize: 16.0,
                                                  fontWeight: FontWeight.bold),
                                            ),
                                          ),
                                        ),
                                        const SizedBox(height: 20),
                                      ],
                                    ),
                                  )
                                : Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      const Text("Choose Your Plan",
                                          style: TextStyle(
                                              fontSize: 20,
                                              fontWeight: FontWeight.bold)),
                                      const Text(
                                          "Select the best plan to publish your card",
                                          style: TextStyle(color: Colors.grey)),
                                      const SizedBox(height: 20),
                                      _arePlansLoading
                                          ? const Padding(
                                              padding: EdgeInsets.all(20.0),
                                              child: Center(
                                                  child:
                                                      CircularProgressIndicator()),
                                            )
                                          : Column(
                                              children: _apiPlans.map((p) {
                                              return _PlanSelectionWidget
                                                  ._buildPlanCard(context, p,
                                                      () => _finalSubmit(p));
                                            }).toList())
                                    ],
                                  ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          if (_isLoading)
            Container(
              color: Colors.black54,
              child: const Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    CircularProgressIndicator(color: Colors.yellow),
                    SizedBox(height: 15),
                    Text("Creating Card & Uploading Media...",
                        style: TextStyle(
                            color: Colors.white, fontWeight: FontWeight.bold))
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }

  // --- HELPER WIDGETS ---
  // (All helper widgets remain exactly the same as your provided code)
  // Owner Image, Business Logo, Color Picker, Text Fields etc.
  // I am omitting them here for brevity as they don't change, but in your file keep them.

  Widget _buildOwnerImageButton() {
    return Center(
      child: GestureDetector(
        onTap: _pickOwnerImage,
        child: Column(
          children: [
            Container(
              height: 100,
              width: 100,
              decoration: BoxDecoration(
                color: Colors.grey[200],
                shape: BoxShape.circle,
                border: Border.all(color: _secondaryColor, width: 2),
                image: _ownerImage != null
                    ? DecorationImage(
                        image: FileImage(_ownerImage!), fit: BoxFit.cover)
                    : (_serverOwnerImageUrl != null &&
                            _serverOwnerImageUrl!.isNotEmpty
                        ? DecorationImage(
                            image: NetworkImage(_serverOwnerImageUrl!),
                            fit: BoxFit.cover)
                        : null),
              ),
              child: (_ownerImage == null && _serverOwnerImageUrl == null)
                  ? Icon(Icons.person_add, size: 35, color: Colors.grey[600])
                  : null,
            ),
            const SizedBox(height: 8),
            const Text("Upload Owner Photo",
                style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                    color: Colors.black87)),
          ],
        ),
      ),
    );
  }

  Widget _buildBusinessLogoHeader() {
    return GestureDetector(
      onTap: _pickbusinessLogo,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Stack(
            alignment: Alignment.center,
            children: [
              CircleAvatar(
                radius: 45,
                backgroundColor: const Color(0xFFFFD700),
                backgroundImage: _businessLogo != null
                    ? FileImage(_businessLogo!)
                    : (_serverBusinessLogoUrl != null &&
                            _serverBusinessLogoUrl!.isNotEmpty
                        ? NetworkImage(_serverBusinessLogoUrl!)
                        : null) as ImageProvider?,
                child: (_businessLogo == null && _serverBusinessLogoUrl == null)
                    ? const Icon(Icons.business_rounded,
                        size: 45, color: Colors.black87)
                    : null,
              ),
              Positioned(
                right: 0,
                bottom: 0,
                child: Container(
                  padding: const EdgeInsets.all(6),
                  decoration: const BoxDecoration(
                    color: Colors.white,
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(blurRadius: 3, color: Colors.black26)
                    ],
                  ),
                  child: const Icon(Icons.camera_alt,
                      size: 18, color: Colors.black87),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8.0),
          const Text("Business Logo",
              style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                  color: Colors.grey)),
        ],
      ),
    );
  }

  Widget _buildColorPicker(
      String title, Color currentColor, Function(Color) onColorChanged) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 8),
          child: Text(title,
              style:
                  const TextStyle(fontWeight: FontWeight.w600, fontSize: 14)),
        ),
        GestureDetector(
          onTap: () {
            showDialog(
              context: context,
              builder: (context) {
                Color tempColor = currentColor;
                return AlertDialog(
                  title: const Text('Pick a color'),
                  content: SingleChildScrollView(
                    child: ColorPicker(
                      pickerColor: currentColor,
                      onColorChanged: (color) => tempColor = color,
                      enableAlpha: false,
                      displayThumbColor: true,
                      paletteType: PaletteType.hsvWithHue,
                    ),
                  ),
                  actions: [
                    TextButton(
                      child: const Text('Select'),
                      onPressed: () {
                        onColorChanged(tempColor);
                        Navigator.of(context).pop();
                      },
                    ),
                  ],
                );
              },
            );
          },
          child: Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: Colors.grey.shade300),
            ),
            child: Row(
              children: [
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                      color: currentColor,
                      shape: BoxShape.circle,
                      border: Border.all(color: Colors.grey.shade300),
                      boxShadow: [
                        BoxShadow(
                            color: currentColor.withOpacity(0.4),
                            blurRadius: 4,
                            offset: const Offset(0, 2))
                      ]),
                ),
                const SizedBox(width: 15),
                Expanded(
                  child: Text("Tap to change color",
                      style: TextStyle(
                          color: Colors.grey[700],
                          fontWeight: FontWeight.w500)),
                ),
                const Icon(Icons.color_lens_outlined, color: Colors.grey),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildLabel(String text) => Padding(
      padding: const EdgeInsets.only(top: 10, bottom: 5),
      child: Align(
          alignment: Alignment.centerLeft,
          child:
              Text(text, style: const TextStyle(fontWeight: FontWeight.w600))));

  Widget _buildTextField(TextEditingController controller, String hint,
      String? Function(String?)? validator,
      [TextInputType type = TextInputType.text, int lines = 1]) {
    return TextFormField(
      controller: controller,
      keyboardType: type,
      maxLines: lines,
      validator: validator,
      decoration: InputDecoration(
        hintText: hint,
        filled: true,
        fillColor: Colors.grey[100],
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 15, vertical: 12),
        border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(10),
            borderSide: BorderSide.none),
      ),
    );
  }

  Widget _buildNumberField(TextEditingController controller, String hint,
      String? Function(String?)? validator,
      {IconData? icon, Color? iconColor}) {
    return TextFormField(
      controller: controller,
      keyboardType: TextInputType.phone,
      maxLength: 10,
      validator: validator,
      inputFormatters: [FilteringTextInputFormatter.digitsOnly],
      decoration: InputDecoration(
        prefixIcon: icon != null
            ? Icon(icon, color: iconColor)
            : const Icon(Icons.phone, color: Colors.grey),
        hintText: hint,
        counterText: "",
        filled: true,
        fillColor: Colors.grey[100],
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 15, vertical: 12),
        border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(10),
            borderSide: BorderSide.none),
      ),
    );
  }

  Widget _buildMediaButton(
      {required IconData icon,
      required String label,
      required VoidCallback onTap,
      bool isSelected = false}) {
    return InkWell(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
            color: isSelected ? const Color(0xFFFFF4D6) : Colors.transparent,
            border: Border.all(
                color:
                    isSelected ? const Color(0xFFB88A00) : Colors.grey[300]!),
            borderRadius: BorderRadius.circular(10)),
        child: Column(children: [
          Icon(icon, color: const Color(0xFFB88A00)),
          const SizedBox(height: 5),
          Text(label,
              style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold))
        ]),
      ),
    );
  }

  Widget _buildSocialField(String label, TextEditingController controller,
      IconData icon, Color color) {
    return Padding(
      padding: const EdgeInsets.only(top: 10.0),
      child: TextFormField(
        controller: controller,
        decoration: InputDecoration(
          prefixIcon: Padding(
            padding: const EdgeInsets.all(12.0),
            child: Icon(icon, color: color, size: 24),
          ),
          labelText: label,
          filled: true,
          fillColor: Colors.white,
          border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: BorderSide(color: Colors.grey.shade300)),
          enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: BorderSide(color: Colors.grey.shade300)),
          contentPadding:
              const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
        ),
      ),
    );
  }
}

// --- PLAN SELECTION WIDGET ---
class _PlanSelectionWidget {
  static List<PlanModel> get plans => [
        PlanModel(
          id: '1',
          title: 'Basic',
          price: '₹149',
          features: [
            '1 Card Only',
            '3 Photos Allowed',
            '1 Video Allowed',
            'Standard Theme Colors',
            'Google Map Link',
            'WhatsApp Share Link'
          ],
          primaryColor: const Color(0xFF607D8B),
          icon: Icons.credit_card,
          backgroundGradient: const LinearGradient(
            colors: [Color(0xFFFFFFFF), Color(0xFFECEFF1)],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        PlanModel(
          id: '2',
          title: 'Advance',
          price: '₹349',
          features: [
            '3 Cards',
            '5 Photos Allowed',
            '5 Videos Allowed',
            'Custom Theme Builder',
            'Enquiry & Feedback Tool'
          ],
          primaryColor: const Color(0xFF009688),
          icon: FontAwesomeIcons.rocket,
          backgroundGradient: const LinearGradient(
            colors: [Color(0xFFE0F2F1), Color(0xFFB2DFDB)],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        PlanModel(
          id: '3',
          title: 'Premium',
          price: '₹449',
          features: [
            'Multiple Cards Support',
            'Unlimited Media Upload',
            'Custom Branding (Logo)',
            'Custom Theme Builder',
            'Enquiry & Feedback Tool'
          ],
          primaryColor: const Color(0xFF673AB7),
          icon: FontAwesomeIcons.diamond,
          isPopular: true,
          badgeText: 'Most Popular',
          backgroundGradient: const LinearGradient(
            colors: [Color(0xFFEDE7F6), Color(0xFFD1C4E9)],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        PlanModel(
          id: '4',
          title: 'Platinum',
          price: '₹649',
          features: [
            'Multiple Cards',
            'Unlimited Media Upload',
            'Custom Branding',
            'Custom Theme Builder',
            'Enquiry & Feedback',
            'Accept Payments (Gateway)'
          ],
          primaryColor: const Color(0xFFFF6F00),
          icon: FontAwesomeIcons.crown,
          badgeText: 'Best Value',
          isPopular: true,
          backgroundGradient: const LinearGradient(
            colors: [Color(0xFFFFF8E1), Color(0xFFFFECB3)],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        PlanModel(
          id: '5',
          title: 'Enterprise',
          price: '₹799',
          features: [
            'Team Identity Cards',
            'Multiple Team Cards',
            'Unlimited Media Upload',
            'Custom Branding',
            'Custom Theme Builder',
            'Enquiry & Feedback'
          ],
          primaryColor: const Color(0xFF1565C0), // Corporate Blue
          icon: FontAwesomeIcons.building,
          backgroundGradient: const LinearGradient(
            colors: [Color(0xFFE3F2FD), Color(0xFFBBDEFB)],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
      ];

  static Widget _buildFeatureItem(String text) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Padding(
            padding: EdgeInsets.only(top: 2),
            child: Icon(Icons.check_circle_rounded,
                color: Color(0xFF4CAF50), size: 16),
          ),
          const SizedBox(width: 8.0),
          Expanded(
            child: Text(text,
                style: const TextStyle(
                    fontSize: 14, color: Colors.black87, height: 1.2)),
          ),
        ],
      ),
    );
  }

  static Widget _buildPlanCard(
      BuildContext context, PlanModel plan, VoidCallback onSelect) {
    return Container(
      margin: const EdgeInsets.only(bottom: 20),
      decoration: BoxDecoration(
        gradient: plan.backgroundGradient ??
            const LinearGradient(colors: [Colors.white, Colors.grey]),
        borderRadius: BorderRadius.circular(15),
        border: Border.all(
          color:
              plan.isPopular ? plan.primaryColor : Colors.grey.withOpacity(0.3),
          width: plan.isPopular ? 1.5 : 1,
        ),
        boxShadow: [
          BoxShadow(
              color: Colors.grey.withOpacity(0.15),
              spreadRadius: 1,
              blurRadius: 8.0,
              offset: const Offset(0, 1)),
        ],
      ),
      child: Stack(
        children: [
          Padding(
            padding: const EdgeInsets.all(15.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: const BoxDecoration(
                          color: Colors.white, shape: BoxShape.circle),
                      child:
                          Icon(plan.icon, size: 24, color: plan.primaryColor),
                    ),
                    const SizedBox(width: 15),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(plan.title,
                              style: const TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.black87)),
                          const SizedBox(height: 4),
                          RichText(
                            text: TextSpan(children: [
                              TextSpan(
                                  text: plan.price,
                                  style: TextStyle(
                                      fontSize: 20,
                                      fontWeight: FontWeight.w800,
                                      color: plan.primaryColor)),
                              if (plan.subPrice.isNotEmpty)
                                TextSpan(
                                    text: " / ${plan.subPrice}",
                                    style: const TextStyle(
                                        fontSize: 12, color: Colors.black54)),
                            ]),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 15),
                const Divider(height: 1, color: Colors.black12),
                const SizedBox(height: 15),
                ...plan.features.map(_buildFeatureItem),
                const SizedBox(height: 15),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: onSelect,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: plan.primaryColor,
                      foregroundColor: Colors.white,
                      elevation: 1.5,
                      padding: const EdgeInsets.symmetric(vertical: 1),
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8)),
                    ),
                    child: const Text("CHOOSE PLAN",
                        style: TextStyle(fontWeight: FontWeight.bold)),
                  ),
                )
              ],
            ),
          ),
          if (plan.isPopular && plan.badgeText != null)
            Positioned(
              top: 0,
              right: 0,
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 8.0, vertical: 4.0),
                decoration: BoxDecoration(
                  color: plan.primaryColor,
                  borderRadius: const BorderRadius.only(
                      topRight: Radius.circular(13),
                      bottomLeft: Radius.circular(13)),
                ),
                child: Text(plan.badgeText!,
                    style: const TextStyle(
                        fontSize: 10.5,
                        fontWeight: FontWeight.bold,
                        color: Colors.white)),
              ),
            ),
        ],
      ),
    );
  }
}
