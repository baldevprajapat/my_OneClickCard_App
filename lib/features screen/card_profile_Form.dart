// import 'dart:io';
// import 'package:flutter/material.dart';
// import 'package:image_picker/image_picker.dart';
// import 'package:visiting_card/screens/home_screen.dart';
//
// class CompleteProfileScreen extends StatefulWidget {
//   const CompleteProfileScreen({super.key});
//
//   @override
//   State<CompleteProfileScreen> createState() => _CompleteProfileScreenState();
// }
//
// class _CompleteProfileScreenState extends State<CompleteProfileScreen> {
//   // Key to validate the form
//   final _formKey = GlobalKey<FormState>();
//
//   // IMAGE PICKER STATE & FUNCTIONALITY
//   File? _imageFile; // Selected image file ko store karne ke liye
//   final ImagePicker _picker = ImagePicker();
//
//   // Gallery se photo select karne ka function
//   Future<void> _pickImage() async {
//     try {
//       final XFile? pickedFile = await _picker.pickImage(source: ImageSource.gallery);
//       if (pickedFile != null) {
//         setState(() {
//           _imageFile = File(pickedFile.path); // State update karein
//         });
//       }
//     } catch (e) {
//       // Error handling
//       // Note: In a real app, ensure proper permission handling for ImagePicker.
//       if (mounted) {
//         ScaffoldMessenger.of(context).showSnackBar(
//           SnackBar(content: Text('Error picking image: $e')),
//         );
//       }
//     }
//   }
//
//   // Controllers for text fields
//   final TextEditingController _fullNameController = TextEditingController();
//   final TextEditingController _jobTitleController = TextEditingController();
//   final TextEditingController _companyController = TextEditingController();
//   final TextEditingController _emailController = TextEditingController();
//
//   // // Social Media Controllers
//   // final TextEditingController _facebookController = TextEditingController();
//   // final TextEditingController _linkedinController = TextEditingController();
//   // final TextEditingController _instagramController = TextEditingController();
//   // final TextEditingController _whatsappController = TextEditingController();
//   // final TextEditingController _telegramController = TextEditingController();
//   // final TextEditingController _twitterController = TextEditingController();
//
//   // Function to handle form submission and validation
//   void _saveAndContinue() {
//     if (_formKey.currentState!.validate()) {
//       // If validation passes, proceed with data handling
//
//       // Collect Data (Image file path bhi include kiya gaya hai)
//       final profileData = {
//         'fullName': _fullNameController.text,
//         'jobTitle': _jobTitleController.text,
//         'business': _companyController.text,
//         'email': _emailController.text,
//         // 'facebook': _facebookController.text,
//         // 'linkedin': _linkedinController.text,
//         // 'instagram': _instagramController.text,
//         // 'whatsapp': _whatsappController.text,
//         // 'telegram': _telegramController.text,
//         // 'twitter': _twitterController.text,
//         'profileImagePath': _imageFile?.path, // Image path
//       };
//
//       // **TODO:** Implement API call here to save the profile data to your backend.
//
//       // Show success message and simulate navigation
//       // Log data for demonstration
//       print('Profile Data: $profileData');
//
//       // Example Navigation (Replace with your actual route)
//       //Navigator.pushReplacementNamed(context, '/home');  // navigate to home screen
//       Navigator.pushAndRemoveUntil(
//         context,
//         MaterialPageRoute(builder: (context) => const HomeScreen()),
//             (route) => false,
//       );
//
//       // Pop this screen and send data back
//       //Navigator.pop(context, profileData); // ✅ This will send data to HomeScreen
//
//     }
//     // else {
//     // //   // If validation fails
//     // //   ScaffoldMessenger.of(context).showSnackBar(
//     // //     const SnackBar(
//     // //       content: Text('Please fill in all required fields correctly.'),
//     // //       backgroundColor: Colors.red,
//     // //     ),
//     // //   );
//     // }
//   }
//
//   // Dispose controllers
//   @override
//   void dispose() {
//     _fullNameController.dispose();
//     _jobTitleController.dispose();
//     _companyController.dispose();
//     _emailController.dispose();
//     // _facebookController.dispose();
//     // _linkedinController.dispose();
//     // _instagramController.dispose();
//     // _whatsappController.dispose();
//     // _telegramController.dispose();
//     // _twitterController.dispose();
//     super.dispose();
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     // The entire screen body is wrapped in Center, ConstrainedBox, Card, and Padding
//     return Scaffold(
//       body: Container(
//         decoration: BoxDecoration(
//           image: DecorationImage(
//             image: AssetImage('assets/background-bg.jpg'),
//             fit: BoxFit.cover),
//         ),
//         child: Center(
//           child: ConstrainedBox(
//             constraints: const BoxConstraints(maxWidth: 600), // Max width for desktop/tablet
//             child: Padding(
//               padding: const EdgeInsets.fromLTRB(15.0, 50.0, 15.0, 50.0), // Margin around the Card
//               child: Container(
//                 decoration: BoxDecoration(
//                   borderRadius: BorderRadius.circular(20),
//                   boxShadow: [
//                     BoxShadow(
//                       color: Colors.grey.withOpacity(0.5),
//                       spreadRadius: 1,
//                       blurRadius: 5.0,
//                       offset: const Offset(0, 0), // subtle shadow
//                     ),
//                   ],
//                   gradient: const LinearGradient(
//                     colors: [
//                       Color(0xFFFFFCF4),
//                       Color(0xFFFDE4BB),
//                     ],
//                     begin: Alignment.topLeft,
//                     end: Alignment.bottomRight,
//                     stops: [0.2, 1.0],
//                   ),
//                 ),
//                 child: SingleChildScrollView(
//                   // SingleChildScrollView is inside Card to ensure only content scrolls
//                   child: Column(
//                     children: [
//                       // Top Section (Icon and Title)
//                       Padding(
//                         padding: const EdgeInsets.only(top: 30, bottom: 20, left: 20, right: 20),
//                         child: Column(
//                           children: [
//                             // PROFILE PHOTO WIDGET (Clickable)
//                             GestureDetector(
//                               onTap: _pickImage, // Photo select karne ke liye function call
//                               child: Stack(
//                                 alignment: Alignment.center,
//                                 children: [
//                                   // Main Avatar Circle
//                                   CircleAvatar(
//                                     radius: 40,
//                                     backgroundColor: const Color(0xFFFFD700),
//                                     // Agar image select ho gayi hai toh usse dikhao
//                                     backgroundImage: _imageFile != null
//                                         ? FileImage(_imageFile!) as ImageProvider
//                                         : null,
//                                     // Agar image select nahi hui hai toh default icon dikhao
//                                     child: _imageFile == null
//                                         ? const Icon(
//                                       Icons.person,
//                                       color: Colors.black87,
//                                       size: 45,
//                                     )
//                                         : null,
//                                   ),
//                                   // Edit Icon Overlay (Professional Touch)
//                                   Positioned(
//                                     right: 0,
//                                     bottom: 0,
//                                     child: Container(
//                                       padding: const EdgeInsets.all(4),
//                                       decoration: BoxDecoration(
//                                           color: Colors.white,
//                                           shape: BoxShape.circle,
//                                           border: Border.all(color: const Color(0xFFFFD700), width: 1),
//                                           boxShadow: [
//                                             BoxShadow(
//                                               color: Colors.black.withOpacity(0.1),
//                                               blurRadius: 3,
//                                             ),
//                                           ]
//                                       ),
//                                       child: const Icon(
//                                         Icons.camera_alt,
//                                         color: Colors.black87,
//                                         size: 18,
//                                       ),
//                                     ),
//                                   ),
//                                 ],
//                               ),
//                             ),
//                             const SizedBox(height: 16),
//
//                             // Title
//                             const Text(
//                               'Complete Your Profile',
//                               style: TextStyle(
//                                 fontSize: 25,
//                                 fontWeight: FontWeight.bold,
//                                 color: Colors.black87,
//                               ),
//                             ),
//                             const SizedBox(height: 2),
//
//                             // Subtitle
//                             Text(
//                               'Tell us about yourself and connect your social links.',
//                               textAlign: TextAlign.center,
//                               style: TextStyle(
//                                 fontSize: 15,
//                                 color: Colors.grey[600],
//                               ),
//                             ),
//                           ],
//                         ),
//                       ),
//
//                       // Form Section
//                       Padding(
//                         padding: const EdgeInsets.symmetric(horizontal: 15.0, vertical: 15.0),
//                         child: Form(
//                           key: _formKey,
//                           child: Column(
//                             crossAxisAlignment: CrossAxisAlignment.start,
//                             children: [
//                               // Full Name
//                               _buildLabel('Full Name *'),
//                               _buildTextField(
//                                 controller: _fullNameController,
//                                 hintText: 'John Doe',
//                                 validator: (value) {
//                                   if (value == null || value.isEmpty) {
//                                     return 'Full Name is required';
//                                   }
//                                   return null;
//                                 },
//                               ),
//
//                               // --- Job Title ---
//                               _buildLabel('Job Title'),
//                               _buildTextField(
//                                 controller: _jobTitleController,
//                                 hintText: 'Software Engineer',
//                               ),
//
//                               // Company
//                               _buildLabel('Business'),
//                               _buildTextField(
//                                 controller: _companyController,
//                                 hintText: 'Your Business Name',
//                               ),
//
//                               // Email
//                               _buildLabel('Email *'),
//                               _buildTextField(
//                                 controller: _emailController,
//                                 hintText: 'john@example.com',
//                                 keyboardType: TextInputType.emailAddress,
//                                 validator: (value) {
//                                   if (value == null || value.isEmpty) {
//                                     return 'Email is required';
//                                   }
//                                   // Basic email format check
//                                   if (!RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$').hasMatch(value)) {
//                                     return 'Enter a valid email address';
//                                   }
//                                   return null;
//                                 },
//                               ),
//                               const SizedBox(height: 25),
//
//                               // Social links adding form
//                               // // Social Media Links form......
//                               // const Text(
//                               //   'Social Media Links (Optional)',
//                               //   style: TextStyle(
//                               //     fontSize: 18,
//                               //     fontWeight: FontWeight.bold,
//                               //     color: Colors.black87,
//                               //   ),
//                               // ),
//                               // const SizedBox(height: 0),
//                               //
//                               // // Social Media Grid (Responsive)
//                               // LayoutBuilder(
//                               //   builder: (context, constraints) {
//                               //     // Use 2 columns for wider screens, 1 for very narrow screens
//                               //     int crossAxisCount = constraints.maxWidth > 500 ? 2 : 1;
//                               //     double childAspectRatio = constraints.maxWidth > 500 ? 3.0 : 3.0;
//                               //
//                               //     return GridView.count(
//                               //       shrinkWrap: true,
//                               //       physics: const NeverScrollableScrollPhysics(),
//                               //       crossAxisCount: crossAxisCount,
//                               //       crossAxisSpacing: 16.0,
//                               //       mainAxisSpacing: 0.0,
//                               //       childAspectRatio: childAspectRatio,
//                               //       children: [
//                               //         _buildSocialMediaField(label: 'Facebook', controller: _facebookController, hintText: 'facebook.com/username', keyboardType: TextInputType.url),
//                               //         _buildSocialMediaField(label: 'LinkedIn', controller: _linkedinController, hintText: 'linkedin.com/in/username', keyboardType: TextInputType.url),
//                               //         _buildSocialMediaField(label: 'Instagram', controller: _instagramController, hintText: '@username', keyboardType: TextInputType.url),
//                               //         // WhatsApp and Telegram are phone number inputs
//                               //         _buildSocialMediaField(label: 'Whatsapp', controller: _whatsappController, hintText: '+91 82354-85641', keyboardType: TextInputType.phone),
//                               //         _buildSocialMediaField(label: 'Telegram', controller: _telegramController, hintText: '+91 99999-99999', keyboardType: TextInputType.phone),
//                               //         _buildSocialMediaField(label: 'Twitter/X', controller: _twitterController, hintText: '@handle', keyboardType: TextInputType.url),
//                               //       ],
//                               //     );
//                               //   },
//                               // ),
//                               //const SizedBox(height: 0),
//
//                               // Save & Continue Button
//
//                               SizedBox(
//                                 width: double.infinity,
//                                 height: 50,
//                                 child: ElevatedButton(
//                                   onPressed: _saveAndContinue,
//                                   style: ElevatedButton.styleFrom(
//                                     backgroundColor: Color(0xFFFFDB1D),
//                                     foregroundColor: Colors.black87,
//                                     shape: RoundedRectangleBorder(
//                                       borderRadius: BorderRadius.circular(12),
//                                     ),
//                                     elevation: 1,
//                                   ),
//                                   child: const Text(
//                                     'Save & Continue',
//                                     style: TextStyle(
//                                       fontSize: 18,
//                                       fontWeight: FontWeight.bold,
//                                     ),
//                                   ),
//                                 ),
//                               ),
//                               const SizedBox(height: 5.0),
//                             ],
//                           ),
//                         ),
//                       ),
//                     ],
//                   ),
//                 ),
//               ),
//             ),
//           ),
//         ),
//       ),
//     );
//   }
//
//   // Helper widget for field labels
//   Widget _buildLabel(String text) {
//     return Padding(
//       padding: const EdgeInsets.only(bottom: 5.0, top: 10.0),
//       child: Text(
//         text,
//         style: const TextStyle(
//           fontSize: 15,
//           fontWeight: FontWeight.w600,
//           color: Colors.black87,
//         ),
//       ),
//     );
//   }
//
//   // Helper widget for standard text fields
//   Widget _buildTextField({
//     required TextEditingController controller,
//     required String hintText,
//     TextInputType keyboardType = TextInputType.text,
//     String? Function(String?)? validator,
//   }) {
//     return TextFormField(
//       controller: controller,
//       keyboardType: keyboardType,
//       validator: validator,
//       cursorColor: const Color(0xFFFFD700),
//       decoration: InputDecoration(
//         hintText: hintText,
//         filled: true,
//         fillColor: Colors.grey[50], // Light background for contrast
//         border: OutlineInputBorder(
//           borderRadius: BorderRadius.circular(12),
//           borderSide: BorderSide.none,
//         ),
//         enabledBorder: OutlineInputBorder(
//           borderRadius: BorderRadius.circular(12),
//           borderSide: BorderSide(color: Colors.grey[300]!, width: 1.0),
//         ),
//         focusedBorder: OutlineInputBorder(
//           borderRadius: BorderRadius.circular(12),
//           borderSide: const BorderSide(color: Color(0xFFFFD700), width: 2.0),
//         ),
//         errorBorder: OutlineInputBorder(
//           borderRadius: BorderRadius.circular(12),
//           borderSide: const BorderSide(color: Colors.red, width: 1.5),
//         ),
//         focusedErrorBorder: OutlineInputBorder(
//           borderRadius: BorderRadius.circular(12),
//           borderSide: const BorderSide(color: Colors.red, width: 2.0),
//         ),
//         contentPadding: const EdgeInsets.symmetric(horizontal: 15, vertical: 12),
//       ),
//     );
//   }
//
//   // Helper widget for social media fields (with label next to it)
//   Widget _buildSocialMediaField({
//     required String label,
//     required TextEditingController controller,
//     required String hintText,
//     TextInputType keyboardType = TextInputType.url,
//   }) {
//     return Column(
//       crossAxisAlignment: CrossAxisAlignment.start,
//       children: [
//         Text(
//           label,
//           style: const TextStyle(
//             fontSize: 15,
//             fontWeight: FontWeight.w600,
//             color: Colors.black87,
//           ),
//         ),
//         const SizedBox(height: 5.0),
//         TextFormField(
//           controller: controller,
//           keyboardType: keyboardType,
//           cursorColor: const Color(0xFFFFD700),
//           decoration: InputDecoration(
//             hintText: hintText,
//             filled: true,
//             fillColor: Colors.grey[50],
//             border: OutlineInputBorder(
//               borderRadius: BorderRadius.circular(10),
//               borderSide: BorderSide.none,
//             ),
//             enabledBorder: OutlineInputBorder(
//               borderRadius: BorderRadius.circular(10),
//               borderSide: BorderSide(color: Colors.grey[300]!, width: 1.0),
//             ),
//             focusedBorder: OutlineInputBorder(
//               borderRadius: BorderRadius.circular(10),
//               borderSide: const BorderSide(color: Color(0xFFFFD700), width: 2.0),
//             ),
//             contentPadding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
//           ),
//         ),
//       ],
//     );
//   }
// }

import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:visiting_card/screens/home_screen.dart';

class CompleteProfileScreen extends StatefulWidget {
  // Ye variable control karega ki user ko saare fields dikhenge ya nahi
  // true = Edit Mode/Paid User (Sab kuch dikhega)
  // false = First Time Login (Sirf basic info)
  final bool isFullAccess;

  const CompleteProfileScreen({
    super.key,
    this.isFullAccess = false // Default false rakha hai (First time user ke liye)
  });

  @override
  State<CompleteProfileScreen> createState() => _CompleteProfileScreenState();
}

class _CompleteProfileScreenState extends State<CompleteProfileScreen> {
  final _formKey = GlobalKey<FormState>();

  // IMAGE PICKER
  File? _imageFile;
  final ImagePicker _picker = ImagePicker();

  Future<void> _pickImage() async {
    try {
      final XFile? pickedFile = await _picker.pickImage(source: ImageSource.gallery);
      if (pickedFile != null) {
        setState(() {
          _imageFile = File(pickedFile.path);
        });
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error: $e')));
      }
    }
  }

  // --- BASIC CONTROLLERS ---
  final TextEditingController _fullNameController = TextEditingController();
  final TextEditingController _jobTitleController = TextEditingController();
  final TextEditingController _companyController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();

  // --- NEW ADVANCED CONTROLLERS (Full Access) ---
  final TextEditingController _mobileController = TextEditingController();
  final TextEditingController _addressController = TextEditingController();

  // Social Media Controllers (Abhi hidden rahenge jab tak user expand na kare)
  final TextEditingController _facebookController = TextEditingController();
  final TextEditingController _instagramController = TextEditingController();
  final TextEditingController _whatsappController = TextEditingController();

  // CARD COLOR SELECTION STATE
  Color _selectedCardColor = Colors.white; // Default color
  final List<Color> _cardColors = [
    Colors.white,
    Colors.black,
    const Color(0xFF1A237E), // Navy Blue
    const Color(0xFFB71C1C), // Dark Red
    const Color(0xFF004D40), // Teal
    const Color(0xFFFFD700), // Gold
  ];

  // UI Toggle for Social Section
  bool _showSocialLinks = false;

  void _saveAndContinue() {
    if (_formKey.currentState!.validate()) {

      final profileData = {
        'fullName': _fullNameController.text,
        'jobTitle': _jobTitleController.text,
        'business': _companyController.text,
        'email': _emailController.text,
        'profileImagePath': _imageFile?.path,

        // Conditional Data (sirf tab bhejo agar full access ho)
        if (widget.isFullAccess) ...{
          'mobile': _mobileController.text,
          'address': _addressController.text,
          'cardColor': _selectedCardColor.value.toString(),
          'facebook': _facebookController.text,
          'instagram': _instagramController.text,
          'whatsapp': _whatsappController.text,
        }
      };

      print('Profile Data: $profileData');

      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(builder: (context) => const HomeScreen()),
            (route) => false,
      );
    }
  }

  @override
  void dispose() {
    _fullNameController.dispose();
    _jobTitleController.dispose();
    _companyController.dispose();
    _emailController.dispose();
    _mobileController.dispose();
    _addressController.dispose();
    _facebookController.dispose();
    _instagramController.dispose();
    _whatsappController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          image: DecorationImage(
              image: AssetImage('assets/background-bg.jpg'),
              fit: BoxFit.cover),
        ),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 600),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(15.0, 50.0, 15.0, 50.0),
              child: Container(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.grey.withOpacity(0.5),
                      spreadRadius: 1,
                      blurRadius: 5.0,
                      offset: const Offset(0, 0),
                    ),
                  ],
                  gradient: const LinearGradient(
                    colors: [Color(0xFFFFFCF4), Color(0xFFFDE4BB)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    stops: [0.2, 1.0],
                  ),
                ),
                child: SingleChildScrollView(
                  child: Column(
                    children: [
                      // --- HEADER SECTION ---
                      Padding(
                        padding: const EdgeInsets.only(top: 30, bottom: 20, left: 20, right: 20),
                        child: Column(
                          children: [
                            GestureDetector(
                              onTap: _pickImage,
                              child: Stack(
                                alignment: Alignment.center,
                                children: [
                                  CircleAvatar(
                                    radius: 40,
                                    backgroundColor: const Color(0xFFFFD700),
                                    backgroundImage: _imageFile != null
                                        ? FileImage(_imageFile!) as ImageProvider
                                        : null,
                                    child: _imageFile == null
                                        ? const Icon(Icons.person, color: Colors.black87, size: 45)
                                        : null,
                                  ),
                                  Positioned(
                                    right: 0, bottom: 0,
                                    child: Container(
                                      padding: const EdgeInsets.all(4),
                                      decoration: BoxDecoration(
                                          color: Colors.white,
                                          shape: BoxShape.circle,
                                          border: Border.all(color: const Color(0xFFFFD700), width: 1),
                                          boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.1), blurRadius: 3)]
                                      ),
                                      child: const Icon(Icons.camera_alt, color: Colors.black87, size: 18),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: 16),
                            Text(
                              widget.isFullAccess ? 'Edit Your Card' : 'Complete Your Profile',
                              style: const TextStyle(fontSize: 25, fontWeight: FontWeight.bold, color: Colors.black87),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              widget.isFullAccess
                                  ? 'Update your card details and design.'
                                  : 'Tell us about yourself to get started.',
                              textAlign: TextAlign.center,
                              style: TextStyle(fontSize: 15, color: Colors.grey[600]),
                            ),
                          ],
                        ),
                      ),

                      // --- FORM SECTION ---
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 15.0, vertical: 15.0),
                        child: Form(
                          key: _formKey,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              // 1. BASIC FIELDS (Always Visible)
                              _buildLabel('Full Name *'),
                              _buildTextField(
                                controller: _fullNameController,
                                hintText: 'John Doe',
                                validator: (val) => val!.isEmpty ? 'Required' : null,
                              ),

                              _buildLabel('Job Title'),
                              _buildTextField(
                                controller: _jobTitleController,
                                hintText: 'Software Engineer',
                              ),

                              _buildLabel('Business Name'),
                              _buildTextField(
                                controller: _companyController,
                                hintText: 'Your Business Name',
                              ),

                              _buildLabel('Email *'),
                              _buildTextField(
                                controller: _emailController,
                                hintText: 'john@example.com',
                                keyboardType: TextInputType.emailAddress,
                                validator: (val) => !val!.contains('@') ? 'Invalid Email' : null,
                              ),

                              // 2. ADVANCED FIELDS (Visible ONLY if isFullAccess is true)
                              if (widget.isFullAccess) ...[
                                const SizedBox(height: 10),
                                const Divider(thickness: 1, color: Colors.black12),
                                const SizedBox(height: 10),

                                const Text(
                                    "Premium Details",
                                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xFFB88A00))
                                ),

                                // Mobile Number
                                _buildLabel('Mobile Number'),
                                _buildTextField(
                                  controller: _mobileController,
                                  hintText: '+91 98765 43210',
                                  keyboardType: TextInputType.phone,
                                ),

                                // Address
                                _buildLabel('Address'),
                                _buildTextField(
                                  controller: _addressController,
                                  hintText: '123, Main Street, City',
                                  maxLines: 2,
                                ),

                                // Color Picker Section
                                _buildLabel('Select Card Color'),
                                SizedBox(
                                  height: 50,
                                  child: ListView.separated(
                                    scrollDirection: Axis.horizontal,
                                    itemCount: _cardColors.length,
                                    separatorBuilder: (ctx, i) => const SizedBox(width: 15),
                                    itemBuilder: (ctx, index) {
                                      final color = _cardColors[index];
                                      final isSelected = _selectedCardColor == color;
                                      return GestureDetector(
                                        onTap: () {
                                          setState(() {
                                            _selectedCardColor = color;
                                          });
                                        },
                                        child: Container(
                                          width: 40,
                                          height: 40,
                                          decoration: BoxDecoration(
                                              color: color,
                                              shape: BoxShape.circle,
                                              border: Border.all(
                                                color: isSelected ? const Color(0xFFFFDB1D) : Colors.grey.withOpacity(0.3),
                                                width: isSelected ? 3 : 1,
                                              ),
                                              boxShadow: [
                                                if (isSelected)
                                                  BoxShadow(color: Colors.black.withOpacity(0.2), blurRadius: 4, spreadRadius: 1)
                                              ]
                                          ),
                                          child: isSelected
                                              ? Icon(Icons.check, size: 20, color: color == Colors.white ? Colors.black : Colors.white)
                                              : null,
                                        ),
                                      );
                                    },
                                  ),
                                ),

                                const SizedBox(height: 20),

                                // Import Media Buttons (Images/Videos)
                                Row(
                                  children: [
                                    Expanded(
                                      child: _buildMediaButton(
                                        icon: Icons.image,
                                        label: 'Add Photos',
                                        onTap: () {
                                          // TODO: Implement Multiple Image Picker logic
                                          print("Add Photos Clicked");
                                        },
                                      ),
                                    ),
                                    const SizedBox(width: 15),
                                    Expanded(
                                      child: _buildMediaButton(
                                        icon: Icons.video_collection,
                                        label: 'Add Videos',
                                        onTap: () {
                                          // TODO: Implement Video Picker logic
                                          print("Add Videos Clicked");
                                        },
                                      ),
                                    ),
                                  ],
                                ),

                                const SizedBox(height: 20),

                                // Social Links Button (Expandable)
                                SizedBox(
                                  width: double.infinity,
                                  child: OutlinedButton.icon(
                                    onPressed: () {
                                      setState(() {
                                        _showSocialLinks = !_showSocialLinks;
                                      });
                                    },
                                    icon: Icon(_showSocialLinks ? Icons.keyboard_arrow_up : Icons.link),
                                    label: Text(_showSocialLinks ? "Hide Social Links" : "Add Social Media Links"),
                                    style: OutlinedButton.styleFrom(
                                      foregroundColor: Colors.black87,
                                      side: const BorderSide(color: Colors.black26),
                                      padding: const EdgeInsets.symmetric(vertical: 12),
                                    ),
                                  ),
                                ),

                                // Social Fields (Visible only if toggled)
                                if (_showSocialLinks) ...[
                                  Container(
                                    margin: const EdgeInsets.only(top: 10),
                                    padding: const EdgeInsets.all(10),
                                    decoration: BoxDecoration(
                                        color: Colors.white54,
                                        borderRadius: BorderRadius.circular(10),
                                        border: Border.all(color: Colors.black12)
                                    ),
                                    child: Column(
                                      children: [
                                        _buildSocialMediaField(label: 'Facebook', controller: _facebookController, hintText: 'fb.com/user'),
                                        const SizedBox(height: 10),
                                        _buildSocialMediaField(label: 'Instagram', controller: _instagramController, hintText: '@username'),
                                        const SizedBox(height: 10),
                                        _buildSocialMediaField(label: 'WhatsApp', controller: _whatsappController, hintText: '+91...', keyboardType: TextInputType.phone),
                                      ],
                                    ),
                                  )
                                ],
                              ],

                              const SizedBox(height: 30),

                              // SUBMIT BUTTON
                              SizedBox(
                                width: double.infinity,
                                height: 50,
                                child: ElevatedButton(
                                  onPressed: _saveAndContinue,
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: const Color(0xFFFFDB1D),
                                    foregroundColor: Colors.black87,
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                    elevation: 1,
                                  ),
                                  child: Text(
                                    widget.isFullAccess ? 'Save Changes' : 'Save & Continue',
                                    style: const TextStyle(
                                      fontSize: 18,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(height: 5.0),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  // --- HELPER WIDGETS ---

  Widget _buildLabel(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 5.0, top: 10.0),
      child: Text(
        text,
        style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600, color: Colors.black87),
      ),
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String hintText,
    TextInputType keyboardType = TextInputType.text,
    String? Function(String?)? validator,
    int maxLines = 1,
  }) {
    return TextFormField(
      controller: controller,
      keyboardType: keyboardType,
      validator: validator,
      maxLines: maxLines,
      cursorColor: const Color(0xFFFFD700),
      decoration: InputDecoration(
        hintText: hintText,
        filled: true,
        fillColor: Colors.grey[50],
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
        enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide(color: Colors.grey[300]!, width: 1.0)),
        focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: Color(0xFFFFD700), width: 2.0)),
        errorBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: Colors.red, width: 1.5)),
        focusedErrorBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: Colors.red, width: 2.0)),
        contentPadding: const EdgeInsets.symmetric(horizontal: 15, vertical: 12),
      ),
    );
  }

  // Helper for Media Buttons (Photos/Videos)
  Widget _buildMediaButton({required IconData icon, required String label, required VoidCallback onTap}) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Colors.grey[300]!),
        ),
        child: Column(
          children: [
            Icon(icon, color: const Color(0xFFB88A00)),
            const SizedBox(height: 5),
            Text(label, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600)),
          ],
        ),
      ),
    );
  }

  Widget _buildSocialMediaField({
    required String label,
    required TextEditingController controller,
    required String hintText,
    TextInputType keyboardType = TextInputType.url,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500)),
        const SizedBox(height: 4),
        SizedBox(
          height: 45,
          child: TextFormField(
            controller: controller,
            keyboardType: keyboardType,
            cursorColor: const Color(0xFFFFD700),
            decoration: InputDecoration(
              hintText: hintText,
              filled: true,
              fillColor: Colors.white,
              enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: BorderSide(color: Colors.grey[300]!)),
              focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: const BorderSide(color: Color(0xFFFFD700))),
              contentPadding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
            ),
          ),
        ),
      ],
    );
  }
}