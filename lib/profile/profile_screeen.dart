// import  'package:flutter/material.dart';
// import 'dart:ui';
// import 'package:font_awesome_flutter/font_awesome_flutter.dart';
// import 'package:visiting_card/features%20screen/update_pin.dart';
// import 'package:visiting_card/profile/web_map.dart';
// import 'package:visiting_card/services/location_service.dart'; // API Logic ke liye
//
// // Main Profile
// class ProfileScreen extends StatefulWidget {
//   const ProfileScreen({super.key});
//
//
//   @override
//   State<ProfileScreen> createState() => _ProfileScreenState();
// }
//
// class _ProfileScreenState extends State<ProfileScreen> {
//   final LocationService _locationService = LocationService(); //.................
//   bool _isUpdating = false; // Loading dikhane ke liye
//   // Set all toggles to OFF by default (as per your request)
//   bool _isDarkModeEnabled = false;
//   bool _areNotificationsEnabled = false; // Changed to false
//   bool _areEmailAlertsEnabled = false; // Changed to false
//
//   // State for editable fields
//   bool _isEditing = false;
//   late TextEditingController _nameController;
//   late TextEditingController _designationController;
//   late TextEditingController _companyController;
//   late TextEditingController _phoneController;
//   late TextEditingController _emailController;
//   late TextEditingController _addressController;
//
//   @override
//   void initState() {
//     super.initState();
//     _initializeControllers();
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       // We keep the AppBar hidden to match the provided design's layout
//       appBar: AppBar(
//         title: const Text(
//           'Profile',
//           style: TextStyle(
//             fontSize: 24,
//             fontWeight: FontWeight.bold,
//             color: Colors.black87,
//           ),
//         ),
//         automaticallyImplyLeading: false,
//         actions: [
//           Padding(
//             padding: const EdgeInsets.symmetric(horizontal: 7.0),
//             child: IconButton(
//               icon: FaIcon(
//                 FontAwesomeIcons.gear,
//                 color: Colors.black87,
//                 size: 20,
//               ),
//               onPressed: () {},
//             ),
//           ),
//         ],
//         // toolbarHeight: 10,
//         flexibleSpace: ClipRRect(
//           child: BackdropFilter(
//             filter: ImageFilter.blur(sigmaX: 10, sigmaY: 20),
//             child: Container(color: Colors.white.withOpacity(0.1)),
//           ),
//         ),
//         backgroundColor: Colors.white,
//         foregroundColor: Colors.black,
//         elevation: 0.1,
//       ),
//       backgroundColor: Colors.white,
//       body: SingleChildScrollView(
//         padding: const EdgeInsets.all(15.0),
//         child: Column(
//           crossAxisAlignment: CrossAxisAlignment.start,
//           children: [
//             // User Profile Card............
//             Container(
//               decoration: BoxDecoration(
//                 border: Border.all(color: const Color(0xFFFFDB1D), width: 1.1),
//                 gradient: const LinearGradient(
//                   colors: [
//                     Color(0xFFFFFCF4),
//                     Color(0xFFFDE4BB),
//                   ],
//                   begin: Alignment.topLeft,
//                   end: Alignment.bottomRight,
//                   stops: [0.2, 1.0],
//                 ),
//                 color: Colors.white,
//                 borderRadius: BorderRadius.circular(20),
//                 boxShadow: [
//                   BoxShadow(
//                     color: Colors.black.withOpacity(0.1), // 👈 Shadow color
//                     offset: Offset(1, 1), // 👈 Shadow position (x, y)
//                     blurRadius: 3, // 👈 Shadow softness
//                     spreadRadius: 2, // 👈 Shadow spread
//                   ),
//                 ],
//               ),
//               // elevation: 2,
//               // shape: RoundedRectangleBorder(
//               //   borderRadius: BorderRadius.circular(20),
//               // ),
//               child: Column(
//                 children: [
//                   Padding(
//                     padding: const EdgeInsets.all(16.0),
//                     child: Column(
//                       children: [
//                         Row(
//                           crossAxisAlignment: CrossAxisAlignment.start,
//                           children: [
//                             // Profile Picture
//                             Container(
//                               width: 60,
//                               height: 60,
//                               decoration: BoxDecoration(
//                                 color: Color(0xFFFFDB1D),
//                                 shape: BoxShape.circle,
//                               ),
//                               child: const Icon(
//                                 Icons.person,
//                                 color: Colors.black87,
//                                 size: 50,
//                               ),
//                             ),
//                             const SizedBox(width: 12),
//                             Expanded(
//                               child: Column(
//                                 crossAxisAlignment: CrossAxisAlignment.start,
//                                 children: [
//                                   _isEditing
//                                       ? _buildEditableTextField(
//                                       _nameController, 'Full Name')
//                                       : Text(
//                                     _nameController.text,
//                                     style: const TextStyle(
//                                       fontSize: 18,
//                                       fontWeight: FontWeight.bold,
//                                       color: Colors.black87,
//                                     ),
//                                   ),
//                                   const SizedBox(height: 2),
//                                   _isEditing
//                                       ? _buildEditableTextField(
//                                       _designationController,
//                                       'Job Title')
//                                       : Text(
//                                     _designationController
//                                         .text, // Example Data
//                                     style: TextStyle(
//                                       fontSize: 16,
//                                       fontWeight: FontWeight.bold,
//                                       color: Colors.grey[700],
//                                     ),
//                                   ),
//                                   const SizedBox(height: 2),
//                                   _isEditing
//                                       ? _buildEditableTextField(
//                                       _companyController, 'Business Name')
//                                       : Text(
//                                     _companyController.text, // Example Data
//                                     style: TextStyle(
//                                       fontSize: 15,
//                                       fontWeight: FontWeight.bold,
//                                       color: Colors.yellow[800],
//                                     ),
//                                   ),
//                                 ],
//                               ),
//                             ),
//                             // **EDIT BUTTON (Functionality updated for navigation)**
//                             InkWell(
//                               onTap: () {
//                                 setState(() {
//                                   if (_isEditing) {
//                                     // Save logic can be added here
//                                   }
//                                   _isEditing = !_isEditing;
//                                 });
//                               },
//                               child: Container(
//                                 padding: const EdgeInsets.symmetric(
//                                     horizontal: 16, vertical: 8),
//                                 decoration: BoxDecoration(
//                                   color: _isEditing
//                                       ? Colors.green[50]
//                                       : Colors.yellow[50],
//                                   borderRadius: BorderRadius.circular(20),
//                                   border: Border.all(
//                                       color: _isEditing
//                                           ? Colors.green.shade700
//                                           : Colors.yellow.shade700),
//                                 ),
//                                 child: Row(
//                                   children: [
//                                     Icon(_isEditing ? Icons.save : Icons.edit,
//                                         size: 18,
//                                         color: _isEditing
//                                             ? Colors.green[700]
//                                             : Colors.yellow[700]),
//                                     const SizedBox(width: 4),
//                                     Text(
//                                       _isEditing ? 'Save' : 'Edit',
//                                       style: TextStyle(
//                                           color: _isEditing
//                                               ? Colors.green[700]
//                                               : Colors.yellow[700],
//                                           fontWeight: FontWeight.bold),
//                                     ),
//                                   ],
//                                 ),
//                               ),
//                             ),
//                           ],
//                         ),
//                         const SizedBox(height: 8.0),
//                         Divider(color: Colors.yellow[700]),
//                         const SizedBox(height: 8.0),
//
//                         _buildContactRow(
//                           icon: FontAwesomeIcons.envelope,
//                           isEditing: _isEditing,
//                           controller: _emailController,
//                           hintText: 'example@business.com',
//                           onTap: _isEditing
//                               ? null
//                               : () {
//                             // Action: Open email app
//                             ScaffoldMessenger.of(context).showSnackBar(
//                               const SnackBar(
//                                   content: Text('Email action initiated!')),
//                             );
//                           },
//                         ),
//                         const SizedBox(height: 5),
//
//                       ],
//                     ),
//                   ),
//                 ],
//               ),
//             ),
//             const SizedBox(height: 15),
//
//             // Manage Location & View Enquiries
//             Row(
//               crossAxisAlignment: CrossAxisAlignment.start,
//               children: [
//                 Expanded(
//                   child:// ... inside your build method ...
//
//                   _buildFeatureCard(
//                     icon: Icons.location_on_outlined,
//                     title: 'Update Your Location',
//                     subtitle: _isUpdating ? 'Updating website...' : 'Tap to sync with website',
//                     onTap: () async {
//                       // 1. Map Screen open karo
//                       final result = await Navigator.push(
//                         context,
//                         MaterialPageRoute(
//                           builder: (context) => const AdvancedMapPicker(),
//                         ),
//                       );
//
//                       // 2. Agar location select hui hai
//                       if (result != null) {
//                         double lat = result['lat'];
//                         double lng = result['lng'];
//
//                         setState(() {
//                           _isUpdating = true; // Loading Spinner Start
//                         });
//
//                         // --- 🔴 IMPORTANT: Yahan apne Real IDs dalein ---
//                         // Login API se jo user_id aur card_id mila tha, wo yahan use karein.
//                         // Abhi testing ke liye main 1 aur 101 daal raha hoon.
//                         int myUserId = 13;
//                         int myCardId = 20;
//
//                         // 3. Updated API Function Call karein
//                         bool success = await _locationService.updateCardLocation(
//                           userId: myUserId,
//                           cardId: myCardId,
//                           lat: lat,
//                           lng: lng,
//                         );
//
//                         setState(() {
//                           _isUpdating = false; // Loading Spinner Stop
//                         });
//
//                         // 4. Result dikhayein
//                         if (mounted) {
//                           if (success) {
//                             ScaffoldMessenger.of(context).showSnackBar(
//                               const SnackBar(
//                                 content: Text('✅ Location Updated Successfully!'),
//                                 backgroundColor: Colors.green,
//                               ),
//                             );
//                           } else {
//                             ScaffoldMessenger.of(context).showSnackBar(
//                               const SnackBar(
//                                 content: Text('❌ Update Failed. Check ID or Internet.'),
//                                 backgroundColor: Colors.red,
//                               ),
//                             );
//                           }
//                         }
//                       }
//                     },
//                   ),
//                 ),
//               ],
//             ),
//             const SizedBox(height: 15),
//
//             // Settings Section
//             const Text(
//               'Settings',
//               style: TextStyle(
//                 fontSize: 20,
//                 fontWeight: FontWeight.bold,
//                 color: Colors.black87,
//               ),
//             ),
//             const SizedBox(height: 2),
//             const SizedBox(height: 10),
//             AnimatedContainer(
//               duration: const Duration(milliseconds: 300),
//               //color: Colors.white,
//               padding: const EdgeInsets.all(0.0),
//               decoration: BoxDecoration(
//                 color: Color(0xFFFFFCF4),
//                 borderRadius: BorderRadius.circular(20.0),
//                 border: Border.all(color: const Color(0xFFFFDB1D), width: 1.1),
//                 boxShadow: [
//                   BoxShadow(
//                     color: Colors.grey.withOpacity(0.2),
//                     spreadRadius: 2,
//                     blurRadius: 3,
//                     offset: const Offset(0, 1),
//                   ),
//                 ],
//               ),
//               child: Padding(
//                 padding: const EdgeInsets.symmetric(vertical: 8.0),
//                 child: Column(
//                   children: [
//                     _buildSettingsItem(
//                       icon: Icons.lock,
//                       title: 'Change PIN',
//                       subtitle: 'Update security PIN',
//                       trailing: ElevatedButton(
//                         onPressed: () {
//                           Navigator.of(context, rootNavigator: false)
//                               .pushReplacement(
//                             MaterialPageRoute(
//                               builder: (context) => ChangePinScreen(),
//                             ),
//                           );
//                         },
//                         style: ElevatedButton.styleFrom(
//                           backgroundColor: Colors.yellow[100],
//                           foregroundColor: Colors.yellow[700],
//                           shape: RoundedRectangleBorder(
//                             borderRadius: BorderRadius.circular(20),
//                             side: BorderSide(color: Colors.yellow.shade700),
//                           ),
//                           elevation: 0,
//                           padding: const EdgeInsets.symmetric(
//                               horizontal: 16, vertical: 8),
//                         ),
//                         child: const Text('Change'),
//                       ),
//                     ),
//                     _buildSettingsToggleItem(
//                       icon: Icons.dark_mode,
//                       title: 'Dark Mode',
//                       subtitle: 'Toggle app theme',
//                       value: _isDarkModeEnabled,
//                       onChanged: (bool value) {
//                         setState(() {
//                           _isDarkModeEnabled = value;
//                           // **Functionality:** Implement actual dark/light theme switch here
//                           ScaffoldMessenger.of(context).showSnackBar(
//                             SnackBar(
//                                 content: Text(
//                                     'Dark Mode ${value ? 'enabled' : 'disabled'}')),
//                           );
//                         });
//                       },
//                     ),
//                     _buildSettingsToggleItem(
//                       icon: Icons.notifications,
//                       title: 'Notifications',
//                       subtitle: 'Push notifications',
//                       value: _areNotificationsEnabled, // Defaults to FALSE
//                       onChanged: (bool value) {
//                         setState(() {
//                           _areNotificationsEnabled = value;
//                           // **Functionality:** Update user notification preferences in the backend/local storage
//                           ScaffoldMessenger.of(context).showSnackBar(
//                             SnackBar(
//                                 content: Text(
//                                     'Notifications ${value ? 'enabled' : 'disabled'}')),
//                           );
//                         });
//                       },
//                       activeColor: Colors.yellow[700],
//                       inactiveTrackColor: Colors.grey[300],
//                     ),
//                     _buildSettingsToggleItem(
//                       icon: Icons.email,
//                       title: 'Email Alerts',
//                       subtitle: 'Email notifications',
//                       value: _areEmailAlertsEnabled, // Defaults to FALSE
//                       onChanged: (bool value) {
//                         setState(() {
//                           _areEmailAlertsEnabled = value;
//                           // **Functionality:** Update user email alert preferences in the backend/local storage
//                           ScaffoldMessenger.of(context).showSnackBar(
//                             SnackBar(
//                                 content: Text(
//                                     'Email Alerts ${value ? 'enabled' : 'disabled'}')),
//                           );
//                         });
//                       },
//                       activeColor: Colors.yellow[700],
//                       inactiveTrackColor: Colors.grey[300],
//                     ),
//                   ],
//                 ),
//               ),
//             ),
//             const SizedBox(height: 30),
//
//             // LOGOUT BUTTON Functionality
//             Center(
//               child: SizedBox(
//                 width:
//                 MediaQuery.of(context).size.width * 1.0, // Responsive width
//                 child: ElevatedButton(
//                   onPressed: () {
//                     Navigator.pushReplacementNamed(context, '/login');
//                     // **Functionality:** Implement actual logout logic
//                     // 1. Clear user session/tokens (e.g., SharedPreferences, secure storage)
//                     // 2. Navigate back to the Login/Splash screen
//                     ScaffoldMessenger.of(context).showSnackBar(
//                       const SnackBar(content: Text('LogOut...')),
//                     );
//                   },
//                   style: ElevatedButton.styleFrom(
//                     backgroundColor: Color(0xCAFFFCF4),
//                     foregroundColor: Colors.red[700],
//                     padding: const EdgeInsets.symmetric(vertical: 14),
//                     shape: RoundedRectangleBorder(
//                       borderRadius: BorderRadius.circular(10),
//                       side: BorderSide(color: Colors.red.shade700, width: 1),
//                     ),
//                     elevation: 0,
//                   ),
//                   child: Row(
//                     mainAxisAlignment: MainAxisAlignment.center,
//                     children: [
//                       Icon(Icons.logout_rounded, color: Colors.red[700]),
//                       const SizedBox(width: 5),
//                       Text(
//                         'LogOut',
//                         style: TextStyle(
//                           fontSize: 16,
//                           fontWeight: FontWeight.bold,
//                           color: Colors.red[700],
//                         ),
//                       ),
//                     ],
//                   ),
//                 ),
//               ),
//             ),
//             const SizedBox(height: 20),
//           ],
//         ),
//       ),
//     );
//   }
//
//   // Initialize controllers with default text
//   void _initializeControllers() {
//     _nameController = TextEditingController(text: 'Full Name');
//     _designationController = TextEditingController(text: 'Job Title');
//     _companyController = TextEditingController(text: 'Business Name');
//     _emailController = TextEditingController(text: 'example@business.com');
//   }
//
//   @override
//   void dispose() {
//     // Dispose controllers to free up resources
//     _nameController.dispose();
//     _designationController.dispose();
//     _companyController.dispose();
//     _phoneController.dispose();
//     _emailController.dispose();
//     _addressController.dispose();
//     super.dispose();
//   }
//
//   // Helper for text fields in the main card
//   Widget _buildEditableTextField(
//       TextEditingController controller, String hintText) {
//     return SizedBox(
//       height: 24, // Constrain height to prevent layout jumps
//       child: TextField(
//         controller: controller,
//         style: const TextStyle(
//             fontSize: 16, fontWeight: FontWeight.bold, color: Colors.black87),
//         decoration: InputDecoration(
//           isDense: true,
//           contentPadding: EdgeInsets.zero,
//           hintText: hintText,
//           border: InputBorder.none,
//           enabledBorder: InputBorder.none,
//           focusedBorder: const UnderlineInputBorder(
//               borderSide: BorderSide(color: Colors.black54)),
//         ),
//       ),
//     );
//   }
//
//   // Helper Widgets (Unchanged from previous response, still used for structure)
//   Widget _buildContactRow(
//       {required IconData icon,
//         VoidCallback? onTap,
//         bool isEditing = false,
//         TextEditingController? controller,
//         String hintText = ''}) {
//     return InkWell(
//       onTap: onTap,
//       child: Padding(
//         padding: const EdgeInsets.symmetric(vertical: 4.0),
//         child: Row(
//           children: [
//             Icon(icon, size: 20, color: Colors.grey[600]),
//             const SizedBox(width: 12),
//             Expanded(
//               child: isEditing && controller != null
//                   ? TextField(
//                 controller: controller,
//                 style: TextStyle(fontSize: 15, color: Colors.grey[800]),
//                 decoration: InputDecoration(
//                   isDense: true,
//                   contentPadding: EdgeInsets.zero,
//                   hintText: hintText,
//                   border: InputBorder.none,
//                 ),
//               )
//                   : Text(controller?.text ?? hintText,
//                   style: TextStyle(fontSize: 15, color: Colors.grey[800])),
//             )
//           ],
//         ),
//       ),
//     );
//   }
//
// // row helper widget text & icons
//   Widget _buildFeatureCard({
//     required IconData icon,
//     required String title,
//     required String subtitle,
//     VoidCallback? onTap,
//   }) {
//     return InkWell(
//       onTap: onTap,
//       child: Container(
//         height: 150,
//         decoration: BoxDecoration(
//           borderRadius: BorderRadius.circular(20.0),
//           border: Border.all(color: const Color(0xFFFFDB1D), width: 1.1),
//           color: Colors.white,
//           // gradient: const LinearGradient(
//           //   colors: [
//           //     Color(0xFFFFFCF4),
//           //     Color(0xFFFDE4BB),
//           //   ],
//           //   begin: Alignment.topLeft,
//           //   end: Alignment.bottomRight,
//           //   stops: [0.2, 1.0],
//           // ),
//           boxShadow: [
//             BoxShadow(
//               color: Colors.grey.withOpacity(0.2),
//               spreadRadius: 3,
//               blurRadius: 4,
//               offset: const Offset(1, 1),
//             ),
//           ],
//         ),
//         child: Padding(
//           padding: const EdgeInsets.all(15.0),
//           child: Column(
//             crossAxisAlignment: CrossAxisAlignment.start,
//             children: [
//               Container(
//                 padding: const EdgeInsets.all(10),
//                 decoration: BoxDecoration(
//                   color: Color(0xFFFFDB1D),
//                   borderRadius: BorderRadius.circular(8),
//                 ),
//                 child: Icon(icon, color: Colors.black54, size: 25.0),
//               ),
//               const SizedBox(height: 8.0),
//               Text(
//                 title,
//                 style: const TextStyle(
//                   fontSize: 15,
//                   fontWeight: FontWeight.bold,
//                   color: Colors.black87,
//                 ),
//               ),
//               const SizedBox(height: 2),
//               Text(
//                 subtitle,
//                 style: TextStyle(
//                   fontSize: 12,
//                   color: Colors.grey[600],
//                 ),
//               ),
//             ],
//           ),
//         ),
//       ),
//     );
//   }
//
//   Widget _buildSettingsItem({
//     required IconData icon,
//     required String title,
//     required String subtitle,
//     Widget? trailing,
//     VoidCallback? onTap,
//   }) {
//     return InkWell(
//       onTap: onTap,
//       child: Padding(
//         padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 10.0),
//         child: Row(
//           children: [
//             Icon(icon, size: 24, color: Colors.grey[700]),
//             const SizedBox(width: 16),
//             Expanded(
//               child: Column(
//                 crossAxisAlignment: CrossAxisAlignment.start,
//                 children: [
//                   Text(
//                     title,
//                     style: const TextStyle(
//                       fontSize: 16,
//                       fontWeight: FontWeight.w500,
//                       color: Colors.black87,
//                     ),
//                   ),
//                   const SizedBox(height: 2),
//                   Text(
//                     subtitle,
//                     style: TextStyle(
//                       fontSize: 13,
//                       color: Colors.grey[600],
//                     ),
//                   ),
//                 ],
//               ),
//             ),
//             if (trailing != null) trailing,
//           ],
//         ),
//       ),
//     );
//   }
//
//   Widget _buildSettingsToggleItem({
//     required IconData icon,
//     required String title,
//     required String subtitle,
//     required bool value,
//     required ValueChanged<bool> onChanged,
//     Color? activeColor,
//     Color? inactiveTrackColor,
//   }) {
//     return Padding(
//       padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 10.0),
//       child: Row(
//         children: [
//           Icon(icon, size: 24, color: Colors.grey[700]),
//           const SizedBox(width: 16),
//           Expanded(
//             child: Column(
//               crossAxisAlignment: CrossAxisAlignment.start,
//               children: [
//                 Text(
//                   title,
//                   style: const TextStyle(
//                     fontSize: 16,
//                     fontWeight: FontWeight.w500,
//                     color: Colors.black87,
//                   ),
//                 ),
//                 const SizedBox(height: 2),
//                 Text(
//                   subtitle,
//                   style: TextStyle(
//                     fontSize: 13,
//                     color: Colors.grey[600],
//                   ),
//                 ),
//               ],
//             ),
//           ),
//           Switch(
//             value: value,
//             onChanged: onChanged,
//             activeThumbColor: activeColor ?? Colors.yellow[700],
//             inactiveTrackColor: inactiveTrackColor ?? Colors.grey[300],
//           ),
//         ],
//       ),
//     );
//   }
// }

import 'dart:io';
import 'package:flutter/material.dart';
import 'dart:ui';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:image_picker/image_picker.dart';
import 'package:visiting_card/features%20screen/update_pin.dart';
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

  @override
  void initState() {
    super.initState();
   // _initializeControllers();
    _initializeControllers(); // Pehle empty initialize karo
    _fetchProfileData();      // 🔥 API CHANGE: Phir API se data mangao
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
          _designationController.text = data['job_title'] ?? data['designation'] ?? '';
          _companyController.text = data['business_name'] ?? data['company'] ?? '';
          _emailController.text = data['email'] ?? '';

          // 2. IMAGE LOGIC (Bahut Saare checks lagaye hain)
          // Kabhi key 'profile_image' hoti hai, kabhi 'owner_image'. Hum sab check karenge.
          var tempImage = data['profile_image'] ?? data['owner_image'] ?? data['image'];

          if (tempImage != null && tempImage.toString() != "null" && tempImage.toString().isNotEmpty) {

            String imgString = tempImage.toString();

            // Agar URL http se shuru nahi hota, toh hum Domain add kar denge
            if (!imgString.startsWith('http')) {
              // ⚠️ DHYAN DEIN: Yahan wo path dalein jahan images upload hoti hain
              // Usually ye 'uploads/' ya 'images/' folder hota hai server par
              _serverProfileImageUrl = "http://oneclickcard.in/api/uploads/$imgString";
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
      if(mounted) setState(() => _isLoadingData = false);
    }
  }
  // ----

  // API CHANGE: Update Profile Function
  Future<void> _updateProfileData() async {
    // 1. Validation
    if (_nameController.text.isEmpty || _emailController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Name and Email are required")));
      return;
    }

    // Loader Start
    setState(() => _isSavingProfile = true);

    try {
      // 2. Get ID & Token
      SharedPreferences prefs = await SharedPreferences.getInstance();
      String? userId = prefs.getString('user_id');
      String? token = prefs.getString('auth_token');

      if (userId != null && token != null) {

        // 3. Call Update API
        final response = await _apiService.updateProfile(
          userId: userId,
          token: token,
          name: _nameController.text.trim(),
          jobTitle: _designationController.text.trim(),
          businessName: _companyController.text.trim(),
          email: _emailController.text.trim(),
          imageFile: _profileImage, // Nayi image agar select hui hai
        );

        // 4. Handle Response
        if (response['status'] == true) {
          ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text("Profile Updated Successfully!"), backgroundColor: Colors.green)
          );

          setState(() {
            _isEditing = false; // Edit mode band karein
          });

          _fetchProfileData(); // Data refresh karein

        } else {
          ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text(response['message'] ?? "Update Failed"), backgroundColor: Colors.red)
          );
        }
      }
    } catch (e) {
      debugPrint("Update Error: $e");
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
        ?const Center(child: CircularProgressIndicator(color: Color(0xFFFFDB1D)))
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
                  border: Border.all(color: const Color(0xFFFFDB1D), width: 1.5),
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
                                    border: Border.all(color: Colors.white, width: 2),
                                    boxShadow: const [
                                      BoxShadow(color: Colors.black12, blurRadius: 5, spreadRadius: 1.5)
                                    ],
                                  ),
                                  child: ClipOval(
                                    // 🔥 API CHANGE: Image Logic
                                    // 1. Local File (Agar abhi select ki)
                                    // 2. Server Image (Agar API se aayi)
                                    // 3. Default Icon
                                    child: _profileImage != null
                                        ? Image.file(_profileImage!, fit: BoxFit.cover, width: 75, height: 75)
                                        : (_serverProfileImageUrl != null
                                        ? Image.network(
                                      _serverProfileImageUrl!,
                                      fit: BoxFit.cover, width: 75, height: 75,
                                      errorBuilder: (c, o, s) => const Icon(Icons.person, size: 40), // Error handling
                                    )
                                        : const Icon(Icons.person_rounded, color: Colors.black87, size: 50.0)),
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
                                        border: Border.all(color: Colors.white, width: 2),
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
        
                          const SizedBox(width: 15),
        
                          // 📝 2. EDITABLE DETAILS SECTION
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                // Full Name Field
                                _buildSmartField(
                                  label: "Full Name",
                                  controller: _nameController,
                                  isEditing: _isEditing,
                                  textStyle: const TextStyle(
                                    fontSize: 19,
                                    fontWeight: FontWeight.w800,
                                    color: Colors.black87,
                                  ),
                                ),
        
                                const SizedBox(height: 6), // Spacing
        
                                // Job Title Field
                                _buildSmartField(
                                  label: "Job Title",
                                  controller: _designationController,
                                  isEditing: _isEditing,
                                  textStyle: TextStyle(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w600,
                                    color: Colors.grey[700],
                                    letterSpacing: 0.5,
                                  ),
                                  isUpperCase: true, // Job title often looks better uppercase
                                ),
        
                                const SizedBox(height: 6), // Spacing
        
                                // Company Name Field
                                _buildSmartField(
                                  label: "Company",
                                  controller: _companyController,
                                  isEditing: _isEditing,
                                  textStyle: TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.orange[800],
                                  ),
                                  icon: _isEditing ? null : Icons.verified, // Show icon only in View mode
                                ),
                              ],
                            ),
                          ),
        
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
                              padding: const EdgeInsets.all(8),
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
                                child: CircularProgressIndicator(strokeWidth: 2, color: Colors.green),
                              )
                                  : Icon(
                                _isEditing ? Icons.check : Icons.edit,
                                size: 20,
                                color: _isEditing ? Colors.green[700] : Colors.grey[600],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
        
                    // --- DIVIDER ---
                    Divider(height: 3, color: Colors.grey[200], thickness: 1.5),
        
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
                            child: Icon(Icons.email_outlined, size: 18, color:Colors.black54),
                          ),
                          const SizedBox(width: 10.0),
        
                          // Email Field
                          Expanded(
                            child: _buildSmartField(
                              label: "Email Address",
                              controller: _emailController,
                              isEditing: _isEditing,
                              textStyle: TextStyle(
                                fontSize: 14,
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
        
              // Manage Location & View Enquiries (Unchanged)
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: _buildFeatureCard(
                      icon: Icons.location_on_outlined,
                      title: 'Update Your Location',
                      subtitle: _isUpdating ? 'Updating website...' : 'Tap to sync with website',
                      onTap: () async {
                        // 1. Map Screen open karo
                        final result = await Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => const AdvancedMapPicker(),
                          ),
                        );
        
                        // 2. Agar location select hui hai
                        if (result != null) {
                          double lat = result['lat'];
                          double lng = result['lng'];
        
                          setState(() {
                            _isUpdating = true; // Loading Spinner Start
                          });
        
                          // --- 🔴 IMPORTANT: Yahan apne Real IDs dalein ---
                          int myUserId = 13;
                          int myCardId = 20;
        
                          // 3. Updated API Function Call karein
                          bool success = await _locationService.updateCardLocation(
                            userId: myUserId,
                            cardId: myCardId,
                            lat: lat,
                            lng: lng,
                          );
        
                          setState(() {
                            _isUpdating = false; // Loading Spinner Stop
                          });
        
                          // 4. Result dikhayein
                          if (mounted) {
                            if (success) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                  content: Text('✅ Location Updated Successfully!'),
                                  backgroundColor: Colors.green,
                                ),
                              );
                            } else {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                  content: Text('❌ Update Failed. Check ID or Internet.'),
                                  backgroundColor: Colors.red,
                                ),
                              );
                            }
                          }
                        }
                      },
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 15),
        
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
                  border: Border.all(color: const Color(0xFFFFDB1D), width: 1.1),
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
                              side: BorderSide(color: Colors.yellow.shade700),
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
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(content: Text('Dark Mode ${value ? 'enabled' : 'disabled'}')),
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
                          setState(() {
                            _areNotificationsEnabled = value;
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(content: Text('Notifications ${value ? 'enabled' : 'disabled'}')),
                            );
                          });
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
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(content: Text('Email Alerts ${value ? 'enabled' : 'disabled'}')),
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
              const SizedBox(height: 30),
        
              // LOGOUT BUTTON (Unchanged)
              Center(
                child: SizedBox(
                  width: MediaQuery.of(context).size.width * 1.0,
                  child: ElevatedButton(
                    onPressed: () {
                      Navigator.pushReplacementNamed(context, '/login');
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('LogOut...')),
                      );
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xCAFFFCF4),
                      foregroundColor: Colors.red[700],
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                        side: BorderSide(color: Colors.red.shade700, width: 1),
                      ),
                      elevation: 0,
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.logout_rounded, color: Colors.red[700]),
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
              const SizedBox(height: 20),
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
            style: const TextStyle(fontSize: 10, color: Colors.grey, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 2),
          // Input Container
          SizedBox(
            height: 35, // Compact height
            child: TextField(
              controller: controller,
              style: textStyle.copyWith(fontSize: 14, fontWeight: FontWeight.normal),
              decoration: InputDecoration(
                contentPadding: const EdgeInsets.symmetric(horizontal: 10, vertical: 0),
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

  Widget _buildFeatureCard({
    required IconData icon,
    required String title,
    required String subtitle,
    VoidCallback? onTap,
  }) {
    return InkWell(
      onTap: onTap,
      child: Container(
        height: 150,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(20.0),
          border: Border.all(color: const Color(0xFFFFDB1D), width: 1.1),
          color: Colors.white,
          boxShadow: [
            BoxShadow(
              color: Colors.grey.withOpacity(0.2),
              spreadRadius: 3,
              blurRadius: 4,
              offset: const Offset(1, 1),
            ),
          ],
        ),
        child: Padding(
          padding: const EdgeInsets.all(15.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: const Color(0xFFFFDB1D),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(icon, color: Colors.black54, size: 25.0),
              ),
              const SizedBox(height: 8.0),
              Text(
                title,
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.bold,
                  color: Colors.black87,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                subtitle,
                style: TextStyle(
                  fontSize: 12,
                  color: Colors.grey[600],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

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