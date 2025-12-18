import 'dart:io'; // Required for File handling
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart'; // Import Image Picker

class profileForm extends StatefulWidget {
  final Color initialColor;

  const profileForm({
    super.key,
    this.initialColor = const Color(0xFFFFD600),
  });

  @override
  State<profileForm> createState() => _profileFormState();
}

class _profileFormState extends State<profileForm> {
  final _formKey = GlobalKey<FormState>();

  final TextEditingController nameController = TextEditingController();
  final TextEditingController jobController = TextEditingController();
  final TextEditingController businessController = TextEditingController();
  final TextEditingController emailController = TextEditingController();

  // 1. Variable to hold the selected image file
  File? _selectedImage;

  // 2. Image Picker instance
  final ImagePicker _picker = ImagePicker();

  // 3. Function to pick image
  Future<void> _pickImage(ImageSource source) async {
    try {
      final XFile? pickedFile = await _picker.pickImage(
        source: source,
        maxWidth: 600, // Optimize image size
        imageQuality: 85,
      );

      if (pickedFile != null) {
        setState(() {
          _selectedImage = File(pickedFile.path);
        });
      }
    } catch (e) {
      debugPrint("Error picking image: $e");
    }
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
        insetPadding: const EdgeInsets.all(15), // Margin around the dialog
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
                      style: TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                        color: Colors.black87,
                      ),
                    ),
                    // cross icon press to redirect home screen
                    IconButton(
                      onPressed: () => Navigator.pushReplacementNamed(context, "/home"),
                      icon: const Icon(Icons.close, color: Colors.grey),
                    )
                  ],
                ),
                const SizedBox(height: 20),

                // Profile Image Picker UI
                _buildProfileImagePicker(themeColor),

                const SizedBox(height: 20),

                // Form Fields
                _buildModernTextField(
                  controller: nameController,
                  label: "Full Name",
                  icon: Icons.person_rounded,
                  themeColor: themeColor,
                  validator: (value) => (value == null || value.isEmpty)
                      ? 'Name is required'
                      : null,
                ),

                _buildModernTextField(
                  controller: jobController,
                  label: "Job Title",
                  icon: Icons.work_rounded,
                  themeColor: themeColor,
                  validator: (value) =>
                      value!.isEmpty ? 'Job Title is required' : null,
                ),

                _buildModernTextField(
                  controller: businessController,
                  label: "Business Name",
                  icon: Icons.business_rounded,
                  themeColor: themeColor,
                  validator: (value) =>
                      value!.isEmpty ? 'Business Name is required' : null,
                ),

                _buildModernTextField(
                  controller: emailController,
                  label: "Email Address",
                  icon: Icons.email_rounded,
                  themeColor: themeColor,
                  keyboardType: TextInputType.emailAddress,
                  validator: (value) {
                    if (value == null || value.isEmpty)
                      return 'Email is required';
                    final emailRegex =
                        RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$');
                    return !emailRegex.hasMatch(value) ? 'Invalid email' : null;
                  },
                ),

                const SizedBox(height: 15),

                // Save Button
                ElevatedButton(
                  onPressed: () {
                    if (_formKey.currentState!.validate()) {
                      // Return data map including the file path
                      final data = {
                        'name': nameController.text.trim(),
                        'job': jobController.text.trim(),
                        'business': businessController.text.trim(),
                        'email': emailController.text.trim(),
                        // Return the File object or null
                        'imageFile': _selectedImage,
                      };
                      Navigator.pushReplacementNamed(context, "/home");
                    }
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: themeColor,
                    foregroundColor: themeColor.computeLuminance() > 0.5
                        ? Colors.black
                        : Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12)),
                    elevation: 1,
                  ),
                  child: const Text("Save Profile",
                      style:
                          TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // --- UI Components ---

  // A- Updated Widget: Click anywhere on the image to open options
  Widget _buildProfileImagePicker(Color themeColor) {
    return Center(
      child: Column(
        children: [
          // A- Wrapped the Stack in GestureDetector
          GestureDetector(
            onTap: () => _showImageSourceBottomSheet(themeColor),
            child: Stack(
              children: [
                // 1. The Main Profile Image
                Container(
                  width: 100, // Slightly larger for better touch area
                  height: 100,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: Colors.grey[200],
                    border: Border.all(color: themeColor, width: 1.5),
                    // Only add image decoration if an image is selected
                    image: _selectedImage != null
                        ? DecorationImage(
                            fit: BoxFit.cover,
                            image: FileImage(_selectedImage!),
                          )
                        : null,
                  ),
                  // If no image is selected, show the person icon as child
                  child: _selectedImage == null
                      ? Icon(Icons.person_rounded,
                          size: 60, color: Colors.black54)
                      : null,
                ),

                // 2. The Camera Icon Badge
                Positioned(
                  bottom: 0,
                  right: 0,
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
                      color: themeColor.computeLuminance() > 0.5
                          ? Colors.black54
                          : Colors.white,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 10),
          const Text(
            "Tap image to change",
            style: TextStyle(color: Colors.grey, fontSize: 12),
          )
        ],
      ),
    );
  }

  // 4. Bottom Sheet to choose between Camera and Gallery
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
              const Text("Select Your Image",
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              const SizedBox(height: 15),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  _buildSourceButton(Icons.camera_alt, "Camera",
                      ImageSource.camera, themeColor),
                  _buildSourceButton(Icons.photo_library, "Gallery",
                      ImageSource.gallery, themeColor),
                ],
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildSourceButton(
      IconData icon, String label, ImageSource source, Color color) {
    return InkWell(
      onTap: () {
       // Navigator.pushReplacementNamed(context, "/home"); // Close the bottom sheet
        _pickImage(source); // Call the picker logic
      },
      child: Column(
        children: [
          CircleAvatar(
            radius: 30,
            backgroundColor: color.withOpacity(0.1),
            child: Icon(icon, color: color, size: 30),
          ),
          const SizedBox(height: 8),
          Text(label,
              style:
                  const TextStyle(fontSize: 14, fontWeight: FontWeight.w500)),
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
          contentPadding:
              const EdgeInsets.symmetric(vertical: 14, horizontal: 12),
          filled: true,
          fillColor: Colors.grey[50],
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide(color: Colors.grey[200]!),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide(color: themeColor, width: 1),
          ),
          errorBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: Colors.redAccent),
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
