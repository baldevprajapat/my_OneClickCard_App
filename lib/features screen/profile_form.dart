import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_colorpicker/flutter_colorpicker.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:image_picker/image_picker.dart';
import 'package:shared_preferences/shared_preferences.dart'; // Token lene ke liye
import 'package:visiting_card/services/api_service.dart'; // Apni ApiService file import karein

class profileForm extends StatefulWidget {
  final Color initialColor;

  const profileForm({
    super.key,
    this.initialColor = const Color(0xFFFFD600),
  });

  @override
  State<profileForm> createState() => _profileFormState();
}
enum ContentType {success, failure, warning, info}

class _profileFormState extends State<profileForm> {
  final _formKey = GlobalKey<FormState>();

  final TextEditingController nameController = TextEditingController();
  final TextEditingController jobController = TextEditingController();
  final TextEditingController businessController = TextEditingController();
  final TextEditingController emailController = TextEditingController();

  File? _selectedImage;
  final ImagePicker _picker = ImagePicker();

  // ✅ NEW: API Service Instance & Loading State
  final ApiService _apiService = ApiService();
  bool _isLoading = false;

  Future<void> _pickImage(ImageSource source) async {
    try {
      final XFile? pickedFile = await _picker.pickImage(
        source: source,
        maxWidth: 600,
        imageQuality: 85,
      );
      if (pickedFile != null) {
        setState(() {
          _selectedImage = File(pickedFile.path);
        });
        Navigator.pop(context); // Close bottom sheet automatically
      }
    } catch (e) {
      debugPrint("Error picking image: $e");
    }
  }

  // ✅ NEW: Save Profile Function
  void _saveProfile() async {
    if (_formKey.currentState!.validate()) {

      // 1. Keyboard Hide karein
      FocusScope.of(context).unfocus();

      // 2. Loading Start
      setState(() {
        _isLoading = true;
      });

      // 3. Get User Token (Stored locally from Login/OTP screen)
      SharedPreferences prefs = await SharedPreferences.getInstance();
      String? token = prefs.getString('auth_token'); // Ensure ye key login time save hui ho

      // ✅ CHANGED: Debugging ke liye Token print karein
      debugPrint("🔍 PROFILE FORM TOKEN: $token");

      if (token == null) {
        setState(() => _isLoading = false);
        showProSnackBar(
          context,
          message: "Session Expired. Please Login Again.",
          type: ContentType.failure,
        );

        // ✅ CHANGED: Agar token nahi hai to Login screen par bhejein
        Future.delayed(const Duration(seconds: 1), () {
          Navigator.pushNamedAndRemoveUntil(context, '/login', (route) => false);
          });
        return;
      }

      // 4. Call API
      final response = await _apiService.createProfile(
        token: token,
        name: nameController.text.trim(),
        jobTitle: jobController.text.trim(),
        businessName: businessController.text.trim(),
        email: emailController.text.trim(),
        imageFile: _selectedImage,
      );

      // 5. Loading Stop
      setState(() {
        _isLoading = false;
      });

      // 6. Handle Response
      if (response['status'] == true || response['status'] == 'success') {
        // Success
        showProSnackBar(
          context,
          message: response['message'] ?? "Profile Created!",
          type: ContentType.success,
        );
        Navigator.pushReplacementNamed(context, "/home");
      } else {
        // Error
       showProSnackBar(context,
           message: response['message'] ?? "Failed to save profile",
           type: ContentType.failure);
      }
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

  @override
  Widget build(BuildContext context) {
    final Color themeColor = widget.initialColor;

    return Container(
      decoration: const BoxDecoration(
        image: DecorationImage(
            image: AssetImage('assets/background-bg.jpg'), fit: BoxFit.cover),
      ),
      child: Dialog(
        insetPadding: const EdgeInsets.all(15),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        backgroundColor: Colors.white,
        elevation: 5,
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
          child: Form(
            key: _formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Header
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      "Profile Detail",
                      style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Colors.black87),
                    ),
                    IconButton(
                      onPressed: () => Navigator.pushReplacementNamed(context, "/home"),
                      icon: const Icon(Icons.close, color: Colors.black54),
                    )
                  ],
                ),
                const SizedBox(height: 20),

                _buildProfileImagePicker(themeColor),

                const SizedBox(height: 20),

                // Form Fields
                _buildModernTextField(
                  controller: nameController,
                  label: "Full Name",
                  icon: Icons.person_rounded,
                  themeColor: themeColor,
                  validator: (value) => (value == null || value.isEmpty) ? 'Name is required' : null,
                ),

                _buildModernTextField(
                  controller: jobController,
                  label: "Job Title",
                  icon: Icons.work_rounded,
                  themeColor: themeColor,
                  validator: (value) => value!.isEmpty ? 'Job Title is required' : null,
                ),

                _buildModernTextField(
                  controller: businessController,
                  label: "Business Name",
                  icon: Icons.business_rounded,
                  themeColor: themeColor,
                  validator: (value) => value!.isEmpty ? 'Business Name is required' : null,
                ),

                _buildModernTextField(
                  controller: emailController,
                  label: "Email Address",
                  icon: Icons.email_rounded,
                  themeColor: themeColor,
                  keyboardType: TextInputType.emailAddress,
                  validator: (value) {
                    if (value == null || value.isEmpty) return 'Email is required';
                    final emailRegex = RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$');
                    return !emailRegex.hasMatch(value) ? 'Invalid email' : null;
                  },
                ),

                const SizedBox(height: 15),

                // ✅ UPDATED: Save Button with Loader
                ElevatedButton(
                  onPressed: _isLoading ? null : _saveProfile, // Disable if loading
                  style: ElevatedButton.styleFrom(
                    backgroundColor: themeColor,
                    foregroundColor: themeColor.computeLuminance() > 0.5 ? Colors.black : Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    elevation: 1,
                  ),
                  child: _isLoading
                      ? const SizedBox(
                      height: 20, width: 20,
                      child: CircularProgressIndicator(strokeWidth: 2, color: Colors.black)
                  )
                      : const Text("Save Profile", style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // ... (Baaki ke widgets same rahenge: _buildProfileImagePicker, _showImageSourceBottomSheet, etc.)

  // NOTE: Paste your existing _buildProfileImagePicker, _showImageSourceBottomSheet,
  // and _buildModernTextField functions here exactly as they were.

  Widget _buildProfileImagePicker(Color themeColor) {
    return Center(
      child: Column(
        children: [
          GestureDetector(
            onTap: () => _showImageSourceBottomSheet(themeColor),
            child: Stack(
              children: [
                  Container(
                  width: 100,
                  height: 100,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: Colors.grey[200],
                    border: Border.all(color: themeColor, width: 1.5),
                    image: _selectedImage != null
                        ? DecorationImage(
                      fit: BoxFit.cover,
                      image: FileImage(_selectedImage!),
                    )
                        : null,
                  ),
                  child: _selectedImage == null
                      ? const Icon(Icons.person_rounded, size: 60, color: Colors.black54)
                      : null,
                ),
                Positioned(
                  bottom: 0, right: 0,
                  child: Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: themeColor,
                      shape: BoxShape.circle,
                      border: Border.all(color: Colors.white, width: 2),
                    ),
                    child: Icon(
                      Icons.camera_alt_rounded,
                      size: 15,
                      color: themeColor.computeLuminance() > 0.5 ? Colors.black54 : Colors.white,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 10),
          const Text("Tap image to change", style: TextStyle(color: Colors.grey, fontSize: 12))
        ],
      ),
    );
  }

  void _showImageSourceBottomSheet(Color themeColor) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (BuildContext context) {
        return Container(
          padding: const EdgeInsets.all(20),
          height: 200,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text("Select Your Image", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              const SizedBox(height: 15),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  _buildSourceButton(Icons.camera_alt, "Camera", ImageSource.camera, themeColor),
                  _buildSourceButton(Icons.photo_library, "Gallery", ImageSource.gallery, themeColor),
                ],
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildSourceButton(IconData icon, String label, ImageSource source, Color color) {
    return InkWell(
      onTap: () {
        _pickImage(source);
      },
      child: Column(
        children: [
          CircleAvatar(
            radius: 30,
            backgroundColor: color.withOpacity(0.1),
            child: Icon(icon, color: color, size: 30),
          ),
          const SizedBox(height: 8),
          Text(label, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500)),
        ],
      ),
    );
  }

  Widget _buildModernTextField({
    required TextEditingController controller,
    required String label,
    required IconData icon,
    required Color themeColor,
    String? Function(String?)? validator,
    TextInputType keyboardType = TextInputType.text,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: TextFormField(
        controller: controller,
        validator: validator,
        keyboardType: keyboardType,
        style: const TextStyle(fontWeight: FontWeight.w500, fontSize: 14),
        decoration: InputDecoration(
          labelText: label,
          hintText: "Enter $label",
          prefixIcon: Icon(icon, color: Colors.grey[600], size: 22),
          contentPadding: const EdgeInsets.symmetric(vertical: 14, horizontal: 12),
          filled: true,
          fillColor: Colors.grey[50],
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide(color: Colors.grey[300]!, width: 1),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide(color: themeColor, width: 1.5),
          ),
          errorBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: Colors.redAccent, width: 1),
          ),
          focusedErrorBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: Colors.redAccent, width: 1.5),
          ),
        ),
      ),
    );
  }
}