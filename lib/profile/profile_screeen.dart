import 'dart:io';
import 'package:flutter/material.dart';
import 'dart:ui';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:image_picker/image_picker.dart';
import 'package:lottie/lottie.dart';
import 'package:onesignal_flutter/onesignal_flutter.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:visiting_card/SnackbarPro/app_snackbar.dart';
import 'package:visiting_card/features%20screen/update_pin.dart';
import 'package:visiting_card/profile/legal_content_screen.dart';
import 'package:visiting_card/profile/nfc_booking_screen.dart';
import 'package:visiting_card/profile/web_map.dart';
import 'package:visiting_card/services/location_service.dart'; // API Logic ke liye
import 'package:shared_preferences/shared_preferences.dart'; // 🔥 API CHANGE: ID lene ke liye
import 'package:visiting_card/services/api_service.dart'; // 🔥 API CHANGE: Import ApiService

// Main Profile
class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final LocationService _locationService = LocationService();
  bool _isUpdating = false; // Loading dikhane ke liye

  // API CHANGE: Service & Loading State
  final ApiService _apiService = ApiService();
  bool _isLoadingData = true; // Data fetch loading
  bool _isSavingProfile = false; // API CHANGE: Saving loader ke liye

  String? _serverProfileImageUrl; // To store image URL from server
  String _appVersion = "1.0.0";

  // 🔥 REAL-APP UI UPDATE: Sync time state variable
  String _lastSyncedTime = "Never";

  File? _profileImage;
  final ImagePicker _picker = ImagePicker();

  Future<void> _pickProfileImage() async {
    final XFile? pickedFile =
        await _picker.pickImage(source: ImageSource.gallery);

    if (pickedFile != null) {
      setState(() {
        _profileImage = File(pickedFile.path);
      });
    }
  }

  // Settings Toggles
  bool _isDarkModeEnabled = false;
  bool _areNotificationsEnabled = false;
  bool _areEmailAlertsEnabled = false;

  // State for editable fields
  bool _isEditing = false; // Matches your existing variable name
  late TextEditingController _nameController;
  late TextEditingController _designationController;
  late TextEditingController _companyController;
  late TextEditingController _phoneController;
  late TextEditingController _emailController;
  String _fetchedAddress = "";

  @override
  void initState() {
    super.initState();
    // _initializeControllers();
    _initializeControllers(); // Pehle empty initialize karo
    _fetchProfileData(); // 🔥 API CHANGE: Phir API se data mangao
    _getAppVersion();
    _loadSyncTime(); // 🔥 REAL-APP UI UPDATE: Load last sync on start
    _loadNotificationSettings();
  }

  // 🔥 NEW CHANGE: SharedPreferences se saved toggle state nikalna
  Future<void> _loadNotificationSettings() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    setState(() {
      // Default true man rahe hain, ya fir OneSignal ke current status se sync kar sakte hain
      _areNotificationsEnabled = prefs.getBool('notifications_enabled') ?? true;
    });
  }

  // 🔥 NEW CHANGE: Toggle change hone par OneSignal ko batana
  Future<void> _toggleNotifications(bool value) async {
    SharedPreferences prefs = await SharedPreferences.getInstance();

    setState(() {
      _areNotificationsEnabled = value;
    });

    // Memory mein save karein
    await prefs.setBool('notifications_enabled', value);

    // OneSignal ko control karein (SDK v5 syntax)
    if (value) {
      OneSignal.User.pushSubscription.optIn(); // Notifications Chalu
      OneSignal.Notifications.requestPermission(
          true); // Agar permission nahi di hai to popup aayega
      AppSnackBar.show(context,
          message: 'Notifications Enabled', type: ContentType.success);
    } else {
      OneSignal.User.pushSubscription.optOut(); // Notifications Band
      AppSnackBar.show(context,
          message: 'Notifications Disabled', type: ContentType.info);
    }
  }

  // 🔥 REAL-APP UI UPDATE: Persistent sync time fetch karna
  Future<void> _loadSyncTime() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    setState(() {
      _lastSyncedTime = prefs.getString('last_map_sync_time') ?? "Never";
    });
  }

  // 🎉 NEW FUNCTION: Device se real version uthane ke liye
  Future<void> _getAppVersion() async {
    PackageInfo packageInfo = await PackageInfo.fromPlatform();
    setState(() {
      // version (1.0.0) + build number (1) dono dikhayega professional tarike se
      _appVersion = "${packageInfo.version}+${packageInfo.buildNumber}";
    });
  }

  Future<void> _fetchProfileData() async {
    setState(() => _isLoadingData = true);

    try {
      SharedPreferences prefs = await SharedPreferences.getInstance();
      String? userId = prefs.getString('user_id');
      String? token = prefs.getString('auth_token');

      if (userId == null || token == null) {
        setState(() => _isLoadingData = false);
        return;
      }

      final response = await _apiService.getUserProfile(userId, token);

      if (response['status'] == true) {
        var data = response['data'];

        // 🛑 DEBUG: Console mein dekhein ki server kya bhej raha hai
        debugPrint("🔥 FULL API DATA: $data");

        setState(() {
          // 1. Text Data
          _nameController.text = data['full_name'] ?? data['name'] ?? '';
          _designationController.text =
              data['job_title'] ?? data['designation'] ?? '';
          _companyController.text =
              data['business_name'] ?? data['company'] ?? '';
          _emailController.text = data['email'] ?? '';

          // 🔥 MARK: CHANGED (Added Phone Number Fetch)
          _phoneController.text =
              data['mobile'] ?? data['phone'] ?? data['phone_number'] ?? '';
          _fetchedAddress = data['address'] ?? data['location'] ?? '';

          //profile image fix it
          var tempImage = data['profile_pic'];

          if (tempImage != null &&
              tempImage.toString() != "null" &&
              tempImage.toString().isNotEmpty) {
            String imgString = tempImage.toString();

            // Agar URL http se shuru nahi hota, toh hum Domain add kar denge
            if (!imgString.startsWith('http')) {
              // ⚠️ DHYAN DEIN: Yahan wo path dalein jahan images upload hoti hain
              // Usually ye 'uploads/' ya 'images/' folder hota hai server par
              _serverProfileImageUrl =
                  "http://oneclickcard.in/api/uploads/$imgString";
            } else {
              _serverProfileImageUrl = imgString;
            }

            debugPrint("✅ FINAL IMAGE URL: $_serverProfileImageUrl");
          } else {
            debugPrint("❌ Image is NULL in API response");
          }
        });
      }
    } catch (e) {
      debugPrint("Error fetching profile: $e");
    } finally {
      if (mounted) setState(() => _isLoadingData = false);
    }
  }
  // ----

  // API CHANGE: Update Profile Function
  Future<void> _updateProfileData() async {
    // 1. Validation
    if (_nameController.text.isEmpty || _emailController.text.isEmpty) {
      AppSnackBar.show(
        context,
        message: "Name and Email are required",
        type: ContentType.warning,
      );
      return;
    }

    // Loader Start
    setState(() => _isSavingProfile = true);

    try {
      // 2. Get Token (User ID is not needed in body, PHP gets it from Token)
      SharedPreferences prefs = await SharedPreferences.getInstance();
      String? token = prefs.getString('auth_token');

      if (token != null) {
        // 3. Call Update API
        final response = await _apiService.updateProfile(
          token: token,
          name: _nameController.text.trim(),

          // 🔥 Mapping Flutter Controllers to PHP Keys
          jobTitle: _designationController.text.trim(), // Sends as 'job_title'
          company: _companyController.text.trim(), // Sends as 'company'
          email: _emailController.text.trim(),
          phone: _phoneController.text.trim(), // Optional

          imageFile: _profileImage, // Sends as 'profile_pic'
        );

        // 4. Handle Response
        if (response['status'] == true) {
          AppSnackBar.show(
            context,
            message: "Profile Updated Successfully!",
            type: ContentType.success,
          );
          setState(() {
            _isEditing = false; // Edit mode band karein
          });

          // Optional: Update SharedPreferences locally with new data immediately
          // prefs.setString('name', _nameController.text.trim());

          _fetchProfileData(); // Data refresh from server to be sure
        } else {
          AppSnackBar.show(context,
              message:
                  response['error'] ?? response['message'] ?? "Update Failed",
              type: ContentType.failure);
        }
      }
    } catch (e) {
      debugPrint("Update Error: $e");
      AppSnackBar.show(
        context,
        message: "Error: $e",
        type: ContentType.failure,
      );
    } finally {
      if (mounted) setState(() => _isSavingProfile = false); // Loader Stop
    }
  }
//.....................

  @override
  void dispose() {
    _nameController.dispose();
    _designationController.dispose();
    _companyController.dispose();
    _phoneController.dispose();
    _emailController.dispose(); // Missed in your code
    super.dispose();
  }

  // Initialize controllers with default text
  void _initializeControllers() {
    // Default Empty rakh rahe hain taaki API data overwrite kare
    _nameController = TextEditingController(text: 'Loading...');
    _designationController = TextEditingController(text: '');
    _companyController = TextEditingController(text: '');
    _emailController = TextEditingController(text: '');
    _phoneController = TextEditingController(text: '');
  }

  // 1. Popup Window Dikhane ka Function
  void _showLogoutConfirmation(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        elevation: 2,
        shadowColor: Colors.black,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text(
          "Logout",
          style: TextStyle(
            fontWeight: FontWeight.w500,
          ),
        ),
        content: const Text("Are you sure you want to secure logout?"),
        actions: [
          // Cancel Button
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child:
                const Text("Cancel", style: TextStyle(color: Colors.black54)),
          ),
          // Confirm Button
          TextButton(
            onPressed: () {
              Navigator.of(ctx).pop(); // Popup band karo
              _performLogout(context); // API Call function chalao
            },
            child: const Text("LogOut",
                style:
                    TextStyle(color: Colors.red, fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }

  // 2. API Call & Processing Function
  Future<void> _performLogout(BuildContext context) async {
    // A. Loader dikhao taaki user wait kare
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => const Center(
        child:
            CircularProgressIndicator(color: Color(0xFFFFDB1D), strokeWidth: 2),
      ),
    );

    // B. Service Call (Jo humne ApiService me banaya tha)
    bool success = await _apiService.logoutUser(context);

    // C. Loader hatao
    if (mounted) Navigator.of(context).pop();

    // D. Result Check
    if (success) {
      // Login screen par bhejo aur back history clear kardo
      if (mounted) {
        Navigator.of(context)
            .pushNamedAndRemoveUntil('/login', (route) => false);
      }
    } else {
      if (mounted) {
        AppSnackBar.show(
          context,
          message: "Logout failed. Please check your internet.",
          type: ContentType.failure,
        );
      }
    }
  }
  // --------------------

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Profile',
          style: TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.bold,
            color: Colors.black87,
          ),
        ),
        automaticallyImplyLeading: false,
        actions: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 7.0),
            child: IconButton(
              icon: const FaIcon(
                FontAwesomeIcons.gear,
                color: Colors.black87,
                size: 20,
              ),
              onPressed: () {},
            ),
          ),
        ],
        flexibleSpace: ClipRRect(
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 10, sigmaY: 20),
            child: Container(color: Colors.white.withOpacity(0.1)),
          ),
        ),
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
        elevation: 0.1,
      ),
      backgroundColor: Colors.white,
      body: _isLoadingData
          ? Center(
              child: Lottie.asset(
                'assets/icons/Loading.json',
                width: 120,
                height: 120,
                repeat: true,
              ),
            )
          : SingleChildScrollView(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(15.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // NEW UPDATED PROFILE CARD (Merged Here)
                    Container(
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(20.0),
                        // border: Border.all(color: const Color(0xFFFFDB1D).withOpacity(0.6), width: 1.5),
                        color: const Color(0xFFFFFCF4),
                        border: Border.all(
                            color: const Color(0xFFFFDB1D), width: 1.5),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.grey.shade300,
                            blurRadius: 10,
                            spreadRadius: 3,
                            offset: const Offset(0, 5),
                          ),
                        ],
                      ),
                      child: Column(
                        children: [
                          // --- TOP SECTION ---
                          Padding(
                            padding: const EdgeInsets.all(20),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                // 📸 1. PROFILE PICTURE (Editable)
                                GestureDetector(
                                  onTap: _isEditing ? _pickProfileImage : null,
                                  child: Stack(
                                    children: [
                                      Container(
                                        width: 75,
                                        height: 75,
                                        decoration: BoxDecoration(
                                          color: const Color(0xFFFFDB1D),
                                          shape: BoxShape.circle,
                                          border: Border.all(
                                              color: Colors.white, width: 2),
                                          boxShadow: const [
                                            BoxShadow(
                                                color: Colors.black12,
                                                blurRadius: 5,
                                                spreadRadius: 1.5)
                                          ],
                                        ),
                                        child: ClipOval(
                                          // 🔥 API CHANGE: Image Logic
                                          // 1. Local File (Agar abhi select ki)
                                          // 2. Server Image (Agar API se aayi)
                                          // 3. Default Icon
                                          child: _profileImage != null
                                              ? Image.file(_profileImage!,
                                                  fit: BoxFit.cover,
                                                  width: 75,
                                                  height: 75)
                                              : (_serverProfileImageUrl != null
                                                  ? Image.network(
                                                      _serverProfileImageUrl!,
                                                      fit: BoxFit.cover,
                                                      width: 75, height: 75,
                                                      errorBuilder: (c, o, s) =>
                                                          const Icon(
                                                              Icons.person,
                                                              size:
                                                                  40), // Error handling
                                                    )
                                                  : const Icon(
                                                      Icons.person_rounded,
                                                      color: Colors.black87,
                                                      size: 50.0)),
                                        ),
                                      ),
                                      // Camera Icon Overlay (Only in Edit Mode)
                                      if (_isEditing)
                                        Positioned(
                                          bottom: 0,
                                          right: 0,
                                          child: Container(
                                            padding: const EdgeInsets.all(5),
                                            decoration: BoxDecoration(
                                              color: Colors.black,
                                              shape: BoxShape.circle,
                                              border: Border.all(
                                                  color: Colors.white,
                                                  width: 2),
                                            ),
                                            child: const Icon(
                                              Icons.camera_alt,
                                              color: Colors.white,
                                              size: 14,
                                            ),
                                          ),
                                        ),
                                    ],
                                  ),
                                ),

                                const SizedBox(width: 12.0),

                                // 📝 2. EDITABLE DETAILS SECTION
                                Expanded(
                                  flex: 2,
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.end,
                                    children: [
                                      // Full Name Field
                                      _buildSmartField(
                                        label: "Full Name",
                                        controller: _nameController,
                                        isEditing: _isEditing,
                                        textStyle: const TextStyle(
                                          fontSize: 16.0,
                                          fontWeight: FontWeight.w800,
                                          color: Colors.black87,
                                          letterSpacing: 0.5,
                                        ),
                                        isUpperCase: true,
                                      ),

                                      const SizedBox(height: 6), // Spacing

                                      // Job Title Field
                                      _buildSmartField(
                                        label: "Job Title",
                                        controller: _designationController,
                                        isEditing: _isEditing,
                                        textStyle: TextStyle(
                                          fontSize: 14.0,
                                          fontWeight: FontWeight.w600,
                                          color: Colors.grey[700],
                                          letterSpacing: 0.5,
                                        ),
                                        isUpperCase:
                                            true, // Job title often looks better uppercase
                                      ),

                                      const SizedBox(height: 6), // Spacing

                                      // Company Name Field
                                      _buildSmartField(
                                        label: "Company",
                                        controller: _companyController,
                                        isEditing: _isEditing,
                                        textStyle: TextStyle(
                                          fontSize: 12.0,
                                          fontWeight: FontWeight.bold,
                                          color: Colors.orange[800],
                                        ),
                                        icon: _isEditing
                                            ? null
                                            : FontAwesomeIcons
                                                .solidBuilding, // Show icon only in View mode
                                      ),
                                    ],
                                  ),
                                ),
                                const SizedBox(width: 8.0),

                                // 3. EDIT BUTTON
                                InkWell(
                                  onTap: () {
                                    if (_isEditing) {
                                      //  API CHANGE: Agar Edit Mode ON hai, to SAVE karo
                                      _updateProfileData();
                                    } else {
                                      // Agar Edit Mode OFF hai, to ON karo
                                      setState(() {
                                        _isEditing = true;
                                      });
                                    }
                                  },
                                  borderRadius: BorderRadius.circular(50),
                                  child: Container(
                                    padding: const EdgeInsets.all(8.0),
                                    decoration: BoxDecoration(
                                      color: _isEditing
                                          ? Colors.green.withOpacity(0.1)
                                          : Colors.grey.withOpacity(0.1),
                                      shape: BoxShape.circle,
                                    ),
                                    // 🔥 API CHANGE: Loader Dikhana agar save ho raha hai
                                    child: _isSavingProfile
                                        ? const SizedBox(
                                            height: 20,
                                            width: 20,
                                            child: CircularProgressIndicator(
                                                strokeWidth: 2,
                                                color: Colors.green),
                                          )
                                        : Icon(
                                            _isEditing
                                                ? Icons.check
                                                : Icons.edit_note_rounded,
                                            size: 20,
                                            color: _isEditing
                                                ? Colors.green[700]
                                                : Colors.grey[800],
                                          ),
                                  ),
                                ),
                              ],
                            ),
                          ),

                          // --- DIVIDER ---
                          Divider(
                              height: 3,
                              color: Colors.grey[200],
                              thickness: 1.5),

                          // --- BOTTOM SECTION: EMAIL ---
                          Padding(
                            padding: const EdgeInsets.all(20),
                            child: Row(
                              children: [
                                Container(
                                  padding: const EdgeInsets.all(8),
                                  decoration: BoxDecoration(
                                    color: const Color(0xFFFFDB1D),
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: Icon(Icons.email_outlined,
                                      size: 18, color: Colors.black54),
                                ),
                                const SizedBox(width: 10.0),

                                // Email Field
                                Expanded(
                                  child: _buildSmartField(
                                    label: "Email Address",
                                    controller: _emailController,
                                    isEditing: _isEditing,
                                    textStyle: TextStyle(
                                      fontSize: 14.8,
                                      color: Colors.grey[800],
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    // END NEW PROFILE CARD
                    const SizedBox(height: 15),
                    // Manage Location

                    // const Text(
                    //   'Digital Identity',
                    //   style: TextStyle(
                    //       fontSize: 18,
                    //       fontWeight: FontWeight.w800,
                    //       letterSpacing: 0.5,
                    //       color: Colors.black87),
                    // ),
                    const SizedBox(height: 12),
                    AnimatedContainer(
                      duration: const Duration(milliseconds: 400),
                      curve: Curves.easeInOut,
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(20.0),
                        boxShadow: [
                          BoxShadow(
                            color: const Color(0xFFFFDB1D).withOpacity(0.15),
                            blurRadius: 6,
                            offset: const Offset(0, 6),
                          ),
                          BoxShadow(
                            color: Colors.black.withOpacity(0.03),
                            blurRadius: 1,
                            spreadRadius: 1,
                          ),
                        ],
                        border: Border.all(
                          color: _isUpdating
                              ? const Color(0xFFFFDB1D)
                              : Color(0xFFFFDB1D),
                          width: 1.1,
                        ),
                      ),
                      child: Material(
                        color: Colors.transparent,
                        child: InkWell(
                          borderRadius: BorderRadius.circular(24),
                          onTap: _isUpdating
                              ? null
                              : () async {
                                  SharedPreferences prefs =
                                      await SharedPreferences.getInstance();
                                  String? userIdStr =
                                      prefs.getString('user_id');
                                  int myUserId =
                                      int.tryParse(userIdStr ?? '0') ?? 0;
                                  int initialCardId =
                                      prefs.getInt('card_id') ?? 0;

                                  if (myUserId == 0) {
                                    AppSnackBar.show(context,
                                        message: 'Please Login First',
                                        type: ContentType.failure);
                                    return;
                                  }

                                  final result = await Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (context) => AdvancedMapPicker(
                                        userId: myUserId,
                                        initialCardId: initialCardId,
                                      ),
                                    ),
                                  );

                                  if (result != null) {
                                    setState(() => _isUpdating = true);
                                    String? token =
                                        prefs.getString('auth_token');
                                    if (token == null) {
                                      setState(() => _isUpdating = false);
                                      return;
                                    }

                                    int selectedCardId = result['card_id'];
                                    final response =
                                        await _apiService.updateCardLocation(
                                      userId: myUserId,
                                      cardId: selectedCardId,
                                      latitude: result['lat'].toString(),
                                      longitude: result['lng'].toString(),
                                    );

                                    if (mounted) {
                                      setState(() => _isUpdating = false);
                                      if (response['status'] == true) {
                                        // Update time after successful sync
                                        final now = DateTime.now();
                                        String formattedTime =
                                            "${now.hour}:${now.minute.toString().padLeft(2, '0')} ${now.hour >= 12 ? 'PM' : 'AM'}";
                                        await prefs.setString(
                                            'last_map_sync_time',
                                            formattedTime);
                                        setState(() {
                                          _lastSyncedTime = formattedTime;
                                        });
                                        AppSnackBar.show(context,
                                            // message: '✅ Location Updated for Card #$selectedCardId!', // card id aayegi isme
                                            message:
                                                'Location updated successfully!',
                                            type: ContentType.success);
                                      } else {
                                        AppSnackBar.show(context,
                                            message: response['error'] ??
                                                'Update Failed',
                                            type: ContentType.failure);
                                      }
                                    }
                                  }
                                },
                          child: Padding(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 16, vertical: 20),
                            child: Row(
                              children: [
                                Stack(
                                  alignment: Alignment.center,
                                  children: [
                                    if (_isUpdating)
                                      const SizedBox(
                                        width: 50,
                                        height: 50,
                                        child: CircularProgressIndicator(
                                          strokeWidth: 2,
                                          valueColor:
                                              AlwaysStoppedAnimation<Color>(
                                                  Color(0xFFFFDB1D)),
                                        ),
                                      ),
                                    Container(
                                      width: 48,
                                      height: 48,
                                      decoration: BoxDecoration(
                                        gradient: LinearGradient(
                                          colors: [
                                            const Color(0xFFFFDB1D),
                                            Colors.yellow.shade600
                                          ],
                                          begin: Alignment.topLeft,
                                          end: Alignment.bottomRight,
                                        ),
                                        borderRadius: BorderRadius.circular(12),
                                        boxShadow: [
                                          BoxShadow(
                                            color: const Color(0xFFFFDB1D)
                                                .withOpacity(0.4),
                                            blurRadius: 6,
                                            offset: const Offset(0, 4),
                                          ),
                                        ],
                                      ),
                                      child: Icon(
                                        _isUpdating
                                            ? Icons.sync
                                            : Icons.location_on_rounded,
                                        color: Colors.black87,
                                        size: 24,
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(width: 16),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      const Text(
                                        "Update Your Location",
                                        style: TextStyle(
                                          fontSize: 16,
                                          fontWeight: FontWeight.w700,
                                          color: Colors.black87,
                                        ),
                                      ),
                                      const SizedBox(height: 4),
                                      Row(
                                        children: [
                                          Container(
                                            width: 8,
                                            height: 8,
                                            decoration: BoxDecoration(
                                              color: _isUpdating
                                                  ? Colors.orange
                                                  : Colors.green,
                                              shape: BoxShape.circle,
                                            ),
                                          ),
                                          const SizedBox(width: 6),
                                          Text(
                                            _isUpdating
                                                ? "Syncing with cloud..."
                                                : "Last Sync: $_lastSyncedTime",
                                            style: TextStyle(
                                              fontSize: 12,
                                              color: Colors.grey.shade600,
                                              fontWeight: FontWeight.w500,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),
                                ),
                                Icon(
                                  Icons.arrow_forward_ios_rounded,
                                  size: 16,
                                  color: Colors.grey.shade400,
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 15),

                    // BOOK NFC CARD SECTION
                    const Text(
                      'Get Smart Card',
                      style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: Colors.black87),
                    ),
                    const SizedBox(height: 10),

                    // Custom Design to highlight this feature
                    InkWell(
                      onTap: () async {
                        // 🔍 Step 1: Get Token
                        SharedPreferences prefs =
                            await SharedPreferences.getInstance();
                        String? savedToken = prefs.getString('auth_token');

                        // Optional: Get pre-saved user details for auto-fill
                        // (Ye details card specific nahi hain, user specific hain)
                        String? userPhone =
                            _phoneController.text; // Profile screen wala phone
                        String? userAddress =
                            _fetchedAddress; // Profile screen wala address

                        if (savedToken != null && savedToken.isNotEmpty) {
                          // 🔍 Step 2: Navigate Directly (No Card Logic Here)
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => NfcOrderScreen(
                                userToken: savedToken,
                                // Card ID ab NfcOrderScreen khud dropdown se select karega

                                // Basic User Info Pass kar rahe hain taaki typing bach jaye
                                initialPhone: userPhone,
                                initialAddress: userAddress,
                              ),
                            ),
                          );
                        } else {
                          // User Not Logged In
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                                content: Text("Please login first!")),
                          );
                        }
                      },
                      child: Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          // Special Dark/Gold Theme to make it look premium
                          gradient: const LinearGradient(
                            colors: [Color(0xFF6A6A6A), Color(0xFFFFD94C)],
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                          ),
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(
                              color: const Color(0xFFF6F1F1), width: 1.1),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.3),
                              blurRadius: 3,
                              offset: const Offset(0, 1),
                            ),
                          ],
                        ),
                        child: Row(
                          children: [
                            // Left Icon Box
                            Container(
                              padding: const EdgeInsets.all(10),
                              decoration: BoxDecoration(
                                color: const Color(
                                    0xFFFFDB1D), // Your brand Yellow
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: const Icon(Icons.nfc_rounded,
                                  color: Colors.black, size: 28),
                            ),
                            const SizedBox(width: 15),

                            // Text Content
                            const Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    "Book Your NFC Card",
                                    style: TextStyle(
                                      color: Colors.white,
                                      fontSize: 16,
                                      fontWeight: FontWeight.bold,
                                      letterSpacing: 0.5,
                                    ),
                                  ),
                                  SizedBox(height: 4),
                                  Text(
                                    "Tap to share details instantly",
                                    style: TextStyle(
                                      color: Colors.white70,
                                      fontSize: 12,
                                    ),
                                  ),
                                ],
                              ),
                            ),

                            // Arrow
                            Container(
                              padding: const EdgeInsets.all(6),
                              decoration: BoxDecoration(
                                color: Colors.white.withOpacity(0.30),
                                shape: BoxShape.circle,
                              ),
                              child: const Icon(Icons.arrow_forward_ios_rounded,
                                  color: Color(0xFFFFFFFF), size: 16),
                            ),
                          ],
                        ),
                      ),
                    ),
                    // ADDED SECTION

                    const SizedBox(height: 18.0),

                    // Settings Section (Unchanged)
                    const Text(
                      'Settings',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: Colors.black87,
                      ),
                    ),
                    const SizedBox(height: 10),
                    AnimatedContainer(
                      duration: const Duration(milliseconds: 300),
                      padding: const EdgeInsets.all(0.0),
                      decoration: BoxDecoration(
                        color: const Color(0xFFFFFCF4),
                        borderRadius: BorderRadius.circular(20.0),
                        border: Border.all(
                            color: const Color(0xFFFFDB1D), width: 1.1),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.grey.withOpacity(0.2),
                            spreadRadius: 2,
                            blurRadius: 3,
                            offset: const Offset(0, 1),
                          ),
                        ],
                      ),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(vertical: 8.0),
                        child: Column(
                          children: [
                            _buildSettingsItem(
                              icon: Icons.lock,
                              title: 'Change PIN',
                              subtitle: 'Update security PIN',
                              trailing: ElevatedButton(
                                onPressed: () {
                                  Navigator.of(context, rootNavigator: false)
                                      .pushReplacement(
                                    MaterialPageRoute(
                                      builder: (context) => ChangePinScreen(),
                                    ),
                                  );
                                },
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: Colors.yellow[100],
                                  foregroundColor: Colors.yellow[700],
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(20),
                                    side: BorderSide(
                                        color: Colors.yellow.shade700),
                                  ),
                                  elevation: 0,
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 16, vertical: 8),
                                ),
                                child: const Text('Change'),
                              ),
                            ),
                            _buildSettingsToggleItem(
                              icon: Icons.dark_mode,
                              title: 'Dark Mode',
                              subtitle: 'Toggle app theme',
                              value: _isDarkModeEnabled,
                              onChanged: (bool value) {
                                setState(() {
                                  _isDarkModeEnabled = value;
                                  AppSnackBar.show(
                                    context,
                                    message:
                                        'Dark Mode ${value ? 'enabled' : 'disabled'}',
                                    type: ContentType.info,
                                  );
                                });
                              },
                            ),
                            _buildSettingsToggleItem(
                              icon: Icons.notifications,
                              title: 'Notifications',
                              subtitle: 'Push notifications',
                              value: _areNotificationsEnabled,
                              onChanged: (bool value) {
                                _toggleNotifications(value);
                                // setState(() {
                                //   _areNotificationsEnabled = value;
                                //   AppSnackBar.show(
                                //     context,
                                //     message:
                                //         'Notifications ${value ? 'enabled' : 'disabled'}',
                                //     type: ContentType.info,
                                //   );
                                // });
                              },
                              activeColor: Colors.yellow[700],
                              inactiveTrackColor: Colors.grey[300],
                            ),
                            _buildSettingsToggleItem(
                              icon: Icons.email,
                              title: 'Email Alerts',
                              subtitle: 'Email notifications',
                              value: _areEmailAlertsEnabled,
                              onChanged: (bool value) {
                                setState(() {
                                  _areEmailAlertsEnabled = value;
                                  AppSnackBar.show(
                                    context,
                                    message:
                                        'Email Alerts ${value ? 'enabled' : 'disabled'}',
                                    type: ContentType.info,
                                  );
                                });
                              },
                              activeColor: Colors.yellow[700],
                              inactiveTrackColor: Colors.grey[300],
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 18.0),

                    // Support & Legal Section
                    const Text(
                      'Support',
                      style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: Colors.black87),
                    ),
                    const SizedBox(height: 10),
                    Container(
                      decoration: BoxDecoration(
                        color: const Color(0xFFFFFCF4),
                        borderRadius: BorderRadius.circular(20.0),
                        border: Border.all(
                            color: const Color(0xFFFFDB1D), width: 1.1),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.grey.withOpacity(0.2),
                            spreadRadius: 3,
                            blurRadius: 4,
                            offset: const Offset(1, 1),
                          ),
                        ],
                      ),
                      child: Column(
                        children: [
                          // 1. Privacy Policy
                          _buildSettingsItem(
                            icon: Icons.privacy_tip,
                            title: 'Privacy Policy',
                            subtitle: 'How we handle your data',
                            trailing: const Icon(Icons.arrow_forward_ios,
                                size: 14, color: Colors.grey),
                            onTap: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) =>
                                      const LegalContentScreen(
                                    title: 'Privacy Policy',
                                    content:
                                        '''OCC - OneClickCard\nBusiness Identity & Legal Documentation\nManaged by: Devexa Solutions\nOfficial Website: https://oneclickcard.in\nSupport Email: info@oneclickcard.in\n\nLast Updated: February 6, 2026\n\nAt OneClickCard (OCC), your privacy is our priority. This policy explains how our application functions and how we protect your business data.\n\n1. Data Collection & App Functionality\n- Digital Card Creation: We collect business details (name, contact, location) to generate your digital identity.\n- Multimedia Support: The app stores photos and videos uploaded by you.\n- Social Media & Location: We integrate your social media links and GPS location.\n\n2. Customization & Growth\nOCC is built specifically to help business owners grow.\n\n3. Data Security\nWe implement high-standard security measures. We do not sell your data.\n\n4. Contact Support\nWeb: https://oneclickcard.in\nEmail: info@oneclickcard.in''',
                                  ),
                                ),
                              );
                            },
                          ),
                          Divider(
                            height: 1,
                            color: Colors.yellow.withOpacity(0.3),
                            indent: 20,
                            endIndent: 20,
                          ),

                          // 2. Terms & Conditions
                          _buildSettingsItem(
                            icon: Icons.description,
                            title: 'Terms & Conditions',
                            subtitle: 'Our service agreement',
                            trailing: const Icon(Icons.arrow_forward_ios,
                                size: 14, color: Colors.grey),
                            onTap: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) =>
                                      const LegalContentScreen(
                                    title: 'Terms & Conditions',
                                    content:
                                        '''Last Updated: February 6, 2026\nBy using the OneClickCard (OCC) app, you agree to these terms by Devexa Solutions.\n\n1. Use of Service: OCC grants you the right to create, customize, and share digital business cards.\n\n2. User Conduct: You are responsible for the content uploaded. You agree not to post misleading information.\n\n3. Intellectual Property: The software and design are exclusive property of Devexa Solutions.\n\n4. Disclaimer: Devexa Solutions is not liable for business losses or service interruptions.\n\n5. Support & Communications\nWebsite: https://oneclickcard.in\nEmail: info@oneclickcard.in''',
                                  ),
                                ),
                              );
                            },
                          ),
                          Divider(
                            height: 1,
                            color: Colors.yellow.withOpacity(0.3),
                            indent: 20,
                            endIndent: 20,
                          ),

                          _buildSettingsItem(
                            icon: Icons.currency_exchange_rounded,
                            title: 'Refund & Cancellation',
                            subtitle:
                                'Transparent refund & cancellation policy',
                            trailing: const Icon(Icons.arrow_forward_ios,
                                size: 14, color: Colors.grey),
                            onTap: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) =>
                                      const LegalContentScreen(
                                    title:
                                        'Refund & Cancellation',
                                    showBottomButtons:
                                        false, //Ye parameter sirf is screen se buttons hide karega
                                    content: '''1. Subscription & Payments
All payments are made in advance for selected plans.

2. Refund Policy
• Refund requests are accepted within 7 days of the subscription start date.
• No refunds are provided for renewal payments or requests made after the 7-day window.
• Refunds are only processed if the user faces critical technical issues that our team is unable to resolve within a reasonable timeframe.

3. How to Request a Refund or Cancellation
To request a refund or cancel your subscription, please contact our support team at info@oneclickcard.in with your order details.

4. Cancellation Policy
Canceling your subscription will:
• Stop future auto-renewals (if applicable).
• Allow you to access the services until the current billing period ends.
• Not result in a refund for the remaining period unless it falls under our specific refund conditions.

5. Contact Us
For any questions related to terms, privacy, or refunds, contact us at:
info@oneclickcard.in''',
                                  ),
                                ),
                              );
                            },
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 24.0),
                    // LOGOUT BUTTON (Unchanged)
                    Center(
                      child: SizedBox(
                        width: MediaQuery.of(context).size.width * 1.0,
                        child: ElevatedButton(
                          onPressed: () {
                            // Popup Function Call
                            _showLogoutConfirmation(context);
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xCAFFFCF4),
                            foregroundColor: Colors.red[700],
                            padding: const EdgeInsets.symmetric(vertical: 14),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10),
                              side: BorderSide(
                                  color: Colors.red.shade700, width: 1),
                            ),
                            elevation: 0,
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(Icons.logout_rounded,
                                  color: Colors.red[700]),
                              const SizedBox(width: 5),
                              Text(
                                'LogOut',
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.red[700],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 18.0),
                    Center(
                      child: Column(
                        children: [
                          Text(
                            "App Version $_appVersion", // ✅ Ab ye dynamic ho gaya hai
                            style: const TextStyle(
                                color: Colors.grey,
                                fontSize: 12,
                                fontWeight: FontWeight.bold,
                                letterSpacing: 0.5),
                          ),
                          const SizedBox(height: 4),
                          const Text(
                            "© 2026 OneClickCard",
                            style:
                                TextStyle(color: Colors.grey, fontSize: 10.0),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
    );
  }

  // 🔥 CUSTOM SMART WIDGET: Handles "Text" vs "Edit Box" view
  // Added this method to support the new card design
  Widget _buildSmartField({
    required String label,
    required TextEditingController controller,
    required bool isEditing,
    required TextStyle textStyle,
    IconData? icon,
    bool isUpperCase = false,
  }) {
    // 1. EDIT MODE: Show a nice Input Box
    if (isEditing) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Small Label above the box
          Text(
            label,
            style: const TextStyle(
                fontSize: 10, color: Colors.grey, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 2),
          // Input Container
          SizedBox(
            height: 35, // Compact height
            child: TextField(
              controller: controller,
              style: textStyle.copyWith(
                  fontSize: 14, fontWeight: FontWeight.normal),
              decoration: InputDecoration(
                contentPadding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 0),
                filled: true,
                fillColor: Colors.grey[100],
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                  borderSide: BorderSide(color: Colors.grey.shade300),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                  borderSide: BorderSide(color: Colors.grey.shade300),
                ),
                focusedBorder: const OutlineInputBorder(
                  borderRadius: BorderRadius.all(Radius.circular(8)),
                  borderSide: BorderSide(color: Color(0xFFFFDB1D), width: 1.5),
                ),
              ),
            ),
          ),
        ],
      );
    }

    // 2. VIEW MODE: Show simple Text (Professional)
    return Row(
      children: [
        if (icon != null) ...[
          Icon(icon, size: 14, color: textStyle.color),
          const SizedBox(width: 4),
        ],
        Flexible(
          child: Text(
            isUpperCase ? controller.text.toUpperCase() : controller.text,
            style: textStyle,
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );
  }

  // --- EXISTING HELPERS (Preserved) ---

  // Widget _buildFeatureCard({
  //   required IconData icon,
  //   required String title,
  //   required String subtitle,
  //   VoidCallback? onTap,
  // }) {
  //   return InkWell(
  //     onTap: onTap,
  //     child: Container(
  //       height: 150,
  //       decoration: BoxDecoration(
  //         borderRadius: BorderRadius.circular(20.0),
  //         border: Border.all(color: const Color(0xFFFFDB1D), width: 1.1),
  //         color: Colors.white,
  //         boxShadow: [
  //           BoxShadow(
  //             color: Colors.grey.withOpacity(0.2),
  //             spreadRadius: 3,
  //             blurRadius: 4,
  //             offset: const Offset(1, 1),
  //           ),
  //         ],
  //       ),
  //       child: Padding(
  //         padding: const EdgeInsets.all(15.0),
  //         child: Column(
  //           crossAxisAlignment: CrossAxisAlignment.start,
  //           children: [
  //             Container(
  //               padding: const EdgeInsets.all(10),
  //               decoration: BoxDecoration(
  //                 color: const Color(0xFFFFDB1D),
  //                 borderRadius: BorderRadius.circular(8),
  //               ),
  //               child: Icon(icon, color: Colors.black54, size: 25.0),
  //             ),
  //             const SizedBox(height: 8.0),
  //             Text(
  //               title,
  //               style: const TextStyle(
  //                 fontSize: 15,
  //                 fontWeight: FontWeight.bold,
  //                 color: Colors.black87,
  //               ),
  //             ),
  //             const SizedBox(height: 2),
  //             Text(
  //               subtitle,
  //               style: TextStyle(
  //                 fontSize: 12,
  //                 color: Colors.grey[600],
  //               ),
  //             ),
  //           ],
  //         ),
  //       ),
  //     ),
  //   );
  // }

  Widget _buildSettingsItem({
    required IconData icon,
    required String title,
    required String subtitle,
    Widget? trailing,
    VoidCallback? onTap,
  }) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 10.0),
        child: Row(
          children: [
            Icon(icon, size: 24, color: Colors.grey[700]),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w500,
                      color: Colors.black87,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    style: TextStyle(
                      fontSize: 13,
                      color: Colors.grey[600],
                    ),
                  ),
                ],
              ),
            ),
            if (trailing != null) trailing,
          ],
        ),
      ),
    );
  }

  Widget _buildSettingsToggleItem({
    required IconData icon,
    required String title,
    required String subtitle,
    required bool value,
    required ValueChanged<bool> onChanged,
    Color? activeColor,
    Color? inactiveTrackColor,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 10.0),
      child: Row(
        children: [
          Icon(icon, size: 24, color: Colors.grey[700]),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w500,
                    color: Colors.black87,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  style: TextStyle(
                    fontSize: 13,
                    color: Colors.grey[600],
                  ),
                ),
              ],
            ),
          ),
          Switch(
            value: value,
            onChanged: onChanged,
            activeThumbColor: activeColor ?? Colors.yellow[700],
            inactiveTrackColor: inactiveTrackColor ?? Colors.grey[300],
          ),
        ],
      ),
    );
  }
}
