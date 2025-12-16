// import 'dart:io';
// import 'package:flutter/material.dart';
// import 'package:flutter/services.dart';
// import 'package:flutter_colorpicker/flutter_colorpicker.dart';
// import 'package:image_picker/image_picker.dart';
// import 'package:visiting_card/About%20&%20Services/about_group.dart';
// import 'package:visiting_card/About%20&%20Services/content_preview_screen.dart';
// import 'package:visiting_card/About%20&%20Services/service_group.dart';
//
// class CompleteProfileScreen extends StatefulWidget {
//   final bool isFullAccess;
//   final Function(Map<String, dynamic>)? onCardCreated;
//   final Map<String, dynamic>? existingData;
//
//   const CompleteProfileScreen({
//     super.key,
//     this.isFullAccess = true,
//     this.onCardCreated,
//     this.existingData,
//   });
//
//   @override
//   State<CompleteProfileScreen> createState() => _CompleteProfileScreenState();
// }
//
// class _CompleteProfileScreenState extends State<CompleteProfileScreen> {
//   // --- WIZARD STATE ---
//   int _currentStep = 0;
//   final _step1FormKey = GlobalKey<FormState>();
//   final _step2FormKey = GlobalKey<FormState>();
//   // Step 3 doesn't strictly need a form key if we validate manually, but good practice
//   // final _step3FormKey = GlobalKey<FormState>();
//
//   // --- CONTENT FORM STATE (For Step 3) ---
//   final List<AboutGroup> aboutGroups = [AboutGroup()];
//   final List<ServiceGroup> serviceGroups = [ServiceGroup()];
//
//   // Helper to split text into list
//   List<String> _toList(String input) {
//     return input
//         .split('\n')
//         .map((e) => e.trim())
//         .where((e) => e.isNotEmpty)
//         .toList();
//   }
//
//   // --- EXISTING VARIABLES ---
//   final ImagePicker _picker = ImagePicker();
//   File? _businessLogo;
//   // ✨ NEW: Owner Image Variable
//   File? _ownerImage;
//   List<XFile>? _galleryPhotos;
//   File? _galleryVideo;
//
//   final TextEditingController _fullNameController = TextEditingController();
//   final TextEditingController _jobTitleController = TextEditingController();
//   final TextEditingController _companyController = TextEditingController();
//   final TextEditingController _taglineController = TextEditingController();
//   final TextEditingController _emailController = TextEditingController();
//   final TextEditingController _mobileController = TextEditingController();
//   final TextEditingController _addressController = TextEditingController();
//   final TextEditingController _facebookController = TextEditingController();
//   final TextEditingController _instagramController = TextEditingController();
//   final TextEditingController _whatsappController = TextEditingController();
//
//   Color _primaryColor = Colors.black;
//   Color _secondaryColor = const Color(0xFFFFD700);
//   final List<Color> _cardColors = [
//     Colors.white, Colors.black, const Color(0xFF1A237E), const Color(0xFFB71C1C),
//     const Color(0xFF004D40), const Color(0xFFFFD700), const Color(0xFF6A1B9A), const Color(0xFFE65100),
//   ];
//   bool _showSocialLinks = false;
//
//   @override
//   void initState() {
//     super.initState();
//     if (widget.existingData != null) {
//       final data = widget.existingData!;
//       _fullNameController.text = data['fullName'] ?? '';
//       _jobTitleController.text = data['jobTitle'] ?? '';
//       _companyController.text = data['business'] ?? '';
//       _taglineController.text = data['tagline'] ?? '';
//       _emailController.text = data['email'] ?? '';
//       if (widget.isFullAccess) {
//         _mobileController.text = data['mobile'] ?? '';
//         _addressController.text = data['address'] ?? '';
//         _facebookController.text = data['facebook'] ?? '';
//         _instagramController.text = data['instagram'] ?? '';
//         _whatsappController.text = data['whatsapp'] ?? '';
//         if (data['businessLogoPath'] != null) _businessLogo = File(data['businessLogoPath']);
//         // Note: Re-populating dynamic about/service groups from existing data requires parsing logic
//         // which isn't in the provided CardData model yet.
//       }
//     }
//   }
//
//   @override
//   void dispose() {
//     // Dispose content group controllers
//     for (var g in aboutGroups) g.dispose();
//     for (var g in serviceGroups) g.dispose();
//
//     _fullNameController.dispose();
//     _jobTitleController.dispose();
//     _companyController.dispose();
//     _taglineController.dispose();
//     _emailController.dispose();
//     _mobileController.dispose();
//     _addressController.dispose();
//     _facebookController.dispose();
//     _instagramController.dispose();
//     _whatsappController.dispose();
//     super.dispose();
//   }
//
//   // ... (Keep existing helper methods: _pickbusinessLogo, _pickCardPhotos, _pickCardVideo) ...
//
//
//   // 1. business logo Photo
//   Future<void> _pickbusinessLogo() async {
//     try {
//       final XFile? pickedFile = await _picker.pickImage(source: ImageSource.gallery);
//       if (pickedFile != null) setState(() => _businessLogo = File(pickedFile.path));
//     } catch (e) {
//       debugPrint('Error: $e');
//     }
//   }
//
//   //Owner Image Picker Function
//   Future<void> _pickOwnerImage() async {
//     try {
//       final XFile? pickedFile = await _picker.pickImage(source: ImageSource.gallery);
//       if (pickedFile != null) setState(() => _ownerImage = File(pickedFile.path));
//     } catch (e) {
//       debugPrint('Error: $e');
//     }
//   }
//
//   // 2. Multiple Photos Picker (Gallery)
//   Future<void> _pickCardPhotos() async {
//     try {
//       final List<XFile> images = await _picker.pickMultiImage();
//       if (images.isNotEmpty) {
//         setState(() => _galleryPhotos = images);
//         ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('${images.length} Photos Selected')));
//       }
//     } catch (e) {
//       debugPrint('Error: $e');
//     }
//   }
//
//   // 3. Video Picker (Gallery)
//   Future<void> _pickCardVideo() async {
//     try {
//       final XFile? video = await _picker.pickVideo(source: ImageSource.gallery);
//       if (video != null) {
//         setState(() => _galleryVideo = File(video.path));
//         ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Video Selected Successfully')));
//       }
//     } catch (e) {
//       debugPrint('Error: $e');
//     }
//   }
//
//   // --- SUBMIT FORM FUNCTION (UPDATED) ---
//   void _submitForm() {
//     if (_step2FormKey.currentState!.validate()) {
//
//       // About Data (String only, so usually safe, but adding cast is safer)
//       final aboutData = aboutGroups
//           .map((g) => {
//         "heading": g.headingController.text.trim(),
//         "content": g.contentController.text.trim(),
//       })
//           .where((g) => (g["heading"] as String).isNotEmpty || (g["content"] as String).isNotEmpty)
//           .toList();
//
//       // Services Data (Mixed String & List, requires casting!)
//       final servicesData = serviceGroups
//           .map((g) => {
//         "heading": g.headingController.text.trim(),
//         "items": _toList(g.itemsController.text),
//       })
//       // ✨ FIX: (g["heading"] as String) likha taaki dart ko pata chale ye String hai
//           .where((g) => (g["heading"] as String).isNotEmpty)
//           .toList();
//
//       final profileData = {
//         'fullName': _fullNameController.text,
//         'jobTitle': _jobTitleController.text,
//         'business': _companyController.text,
//         'tagline': _taglineController.text,
//         'email': _emailController.text,
//         'businessLogoPath': _businessLogo?.path,
//         // ✨ NEW: Save Owner Image Path
//         'ownerImagePath': _ownerImage?.path,
//         'isPremium': widget.isFullAccess,
//         if (widget.isFullAccess) ...{
//           'mobile': _mobileController.text,
//           'address': _addressController.text,
//           'primaryColor': _primaryColor.value.toString(),
//           'secondaryColor': _secondaryColor.value.toString(),
//           'galleryImages': _galleryPhotos?.map((e) => e.path).toList(),
//           'videoPath': _galleryVideo?.path,
//           'facebook': _facebookController.text,
//           'instagram': _instagramController.text,
//           'whatsapp': _whatsappController.text,
//           'aboutGroups': aboutData,
//           'serviceGroups': servicesData,
//         }
//       };
//
//       widget.onCardCreated?.call(profileData);
//       Navigator.pop(context);
//     }
//   }
//
//   // --- PREVIEW CONTENT FUNCTION (UPDATED) ---
//   void _previewContent() {
//     final aboutData = aboutGroups
//         .map((g) => {
//       "heading": g.headingController.text.trim(),
//       "content": g.contentController.text.trim(),
//     })
//         .where((g) => (g["heading"] as String).isNotEmpty || (g["content"] as String).isNotEmpty)
//         .toList();
//
//     final servicesData = serviceGroups
//         .map((g) => {
//       "heading": g.headingController.text.trim(),
//       "items": _toList(g.itemsController.text),
//     })
//     // ✨ FIX: (g["heading"] as String) add kiya
//         .where((g) => (g["heading"] as String).isNotEmpty)
//         .toList();
//
//     Navigator.push(
//       context,
//       MaterialPageRoute(
//         builder: (_) => ContentPreviewScreen(
//           businessName: _companyController.text,
//           address: _addressController.text,
//           mobile: _mobileController.text,
//           email: _emailController.text,
//           aboutGroups: aboutData,
//           serviceGroups: servicesData,
//
//           // ✨ NEW: Pass selected colors to preview
//           websiteBackgroundColor: _primaryColor,
//           websiteAccentColor: _secondaryColor,
//
//           // ✨ NEW: Pass Image to Preview
//           ownerImage: _ownerImage,
//         ),
//       ),
//     );
//   }
//
//   // ✨ NEW: Helper Widget for Owner Image Button
//   Widget _buildOwnerImageButton() {
//     return Center(
//       child: GestureDetector(
//         onTap: _pickOwnerImage,
//         child: Column(
//           children: [
//             Container(
//               height: 100,
//               width: 100,
//               decoration: BoxDecoration(
//                 color: Colors.grey[200],
//                 shape: BoxShape.circle,
//                 border: Border.all(color: _secondaryColor, width: 2),
//                 image: _ownerImage != null
//                     ? DecorationImage(image: FileImage(_ownerImage!), fit: BoxFit.cover)
//                     : null,
//               ),
//               child: _ownerImage == null
//                   ? Icon(Icons.add_a_photo, size: 30, color: Colors.grey[600])
//                   : null,
//             ),
//             const SizedBox(height: 8),
//             const Text("Upload Owner Photo", style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.black87)),
//           ],
//         ),
//       ),
//     );
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       body: Container(
//         decoration: const BoxDecoration(
//           image: DecorationImage(image: AssetImage('assets/background-bg.jpg'), fit: BoxFit.cover),
//         ),
//         child: SafeArea(
//           child: Column(
//             children: [
//               Padding(
//                 padding: const EdgeInsets.symmetric(vertical: 20),
//                 child: Text(
//                   widget.isFullAccess ? 'Edit Card & Website' : 'Create Profile',
//                   style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Colors.black87),
//                 ),
//               ),
//
//               Expanded(
//                 child: Container(
//                   margin: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
//                   decoration: BoxDecoration(
//                     color: Colors.white.withOpacity(0.95),
//                     borderRadius: BorderRadius.circular(20),
//                     boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 10)],
//                   ),
//                   child: Theme(
//                     data: Theme.of(context).copyWith(colorScheme: const ColorScheme.light(primary: Color(0xFFB88A00))),
//                     child: Stepper(
//                       type: StepperType.horizontal,
//                       currentStep: _currentStep,
//                       elevation: 0,
//
//                       controlsBuilder: (context, details) {
//                         // Check for Last Step (Index 2)
//                         final isLastStep = _currentStep == 2;
//                         return Padding(
//                           padding: const EdgeInsets.only(top: 30.0),
//                           child: Row(
//                             children: [
//                               if (_currentStep != 0)
//                                 Expanded(
//                                   child: OutlinedButton(
//                                     onPressed: details.onStepCancel,
//                                     style: OutlinedButton.styleFrom(
//                                       padding: const EdgeInsets.symmetric(vertical: 15),
//                                       side: const BorderSide(color: Colors.black54),
//                                       shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
//                                     ),
//                                     child: const Text("BACK", style: TextStyle(color: Colors.black87)),
//                                   ),
//                                 ),
//
//                               if (_currentStep != 0) const SizedBox(width: 15),
//
//                               Expanded(
//                                 child: ElevatedButton(
//                                   onPressed: details.onStepContinue,
//                                   style: ElevatedButton.styleFrom(
//                                     padding: const EdgeInsets.symmetric(vertical: 15),
//                                     backgroundColor: const Color(0xFFFFDB1D),
//                                     foregroundColor: Colors.black,
//                                     shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
//                                   ),
//                                   child: Text(
//                                     isLastStep ? "FINISH & SAVE" : "NEXT STEP",
//                                     style: const TextStyle(fontWeight: FontWeight.bold),
//                                   ),
//                                 ),
//                               ),
//                             ],
//                           ),
//                         );
//                       },
//
//                       onStepContinue: () {
//                         if (_currentStep == 0) {
//                           if (_step1FormKey.currentState!.validate()) setState(() => _currentStep = 1);
//                         } else if (_currentStep == 1) {
//                           if (_step2FormKey.currentState!.validate()) setState(() => _currentStep = 2);
//                         } else {
//                           _submitForm();
//                         }
//                       },
//                       onStepCancel: () {
//                         if (_currentStep > 0) setState(() => _currentStep -= 1);
//                       },
//
//                       steps: [
//                         // --- STEP 1: PERSONAL ---
//                         Step(
//                           state: _currentStep > 0 ? StepState.complete : StepState.indexed,
//                           isActive: _currentStep >= 0,
//                           title: const Text("Info"),
//                           content: Form(
//                             key: _step1FormKey,
//                             child: Column(
//                               children: [
//                                 _buildProfileHeader(),
//                                 const SizedBox(height: 20),
//                                 _buildLabel('Owner Name *'),
//                                 _buildTextField(_fullNameController, 'Enter Name', (v) => v!.isEmpty ? 'Required' : null),
//
//                                 if (widget.isFullAccess) ...[
//                                   _buildLabel('Mobile Number'),
//                                   _buildNumberField(_mobileController, 'Enter Mobile Number', (val) {
//                                     if (val == null || val.isEmpty) return 'Required';
//                                     if (val.length != 10) return 'Must be exactly 10 digits';
//                                     return null;
//                                   }),
//                                 ],
//
//                                 _buildLabel('Job Title'),
//                                 _buildTextField(_jobTitleController, 'Job Title', null),
//                                 _buildLabel('Business Name'),
//                                 _buildTextField(_companyController, 'Business tagline', null),
//                                 _buildLabel('Business Tagline'),
//                                 _buildTextField(_taglineController, 'Your Business Tagline', null),
//                                 _buildLabel('Email *'),
//                                 _buildTextField(_emailController, 'john@mail.com', (v) => !v!.contains('@') ? 'Invalid' : null),
//
//                                 if (widget.isFullAccess) ...[
//                                   _buildLabel('Address'),
//                                   _buildTextField(_addressController, '123 Street, City', null, TextInputType.streetAddress, 2),
//                                 ]
//                               ],
//                             ),
//                           ),
//                         ),
//
//                         // --- STEP 2: BRANDING & MEDIA ---
//                         Step(
//                           state: _currentStep > 1 ? StepState.complete : StepState.indexed,
//                           isActive: _currentStep >= 1,
//                           title: const Text("Branding"),
//                           content: Form(
//                             key: _step2FormKey,
//                             child: Column(
//                               crossAxisAlignment: CrossAxisAlignment.start,
//                               children: [
//                                 const Text("Colors & Media", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
//                                 const SizedBox(height: 10),
//
//                                 _buildColorPicker("Primary Color", _primaryColor, (c) => setState(() => _primaryColor = c)),
//                                 const SizedBox(height: 10),
//                                 _buildColorPicker("Secondary Color", _secondaryColor, (c) => setState(() => _secondaryColor = c)),
//
//                                 const SizedBox(height: 20),
//                                 const Divider(),
//
//                                 Row(
//                                   children: [
//                                     Expanded(
//                                       child: _buildMediaButton(
//                                           icon: Icons.image,
//                                           label: _galleryPhotos == null ? 'Add Photos' : '${_galleryPhotos!.length} Photos',
//                                           isSelected: _galleryPhotos != null,
//                                           onTap: _pickCardPhotos
//                                       ),
//                                     ),
//                                     const SizedBox(width: 15),
//                                     Expanded(
//                                       child: _buildMediaButton(
//                                           icon: Icons.video_collection,
//                                           label: _galleryVideo == null ? 'Add Video' : 'Video Added',
//                                           isSelected: _galleryVideo != null,
//                                           onTap: _pickCardVideo
//                                       ),
//                                     ),
//                                   ],
//                                 ),
//
//                                 const SizedBox(height: 20),
//
//                                 OutlinedButton.icon(
//                                   onPressed: () => setState(() => _showSocialLinks = !_showSocialLinks),
//                                   icon: Icon(_showSocialLinks ? Icons.keyboard_arrow_up : Icons.link),
//                                   label: Text(_showSocialLinks ? "Hide Social Links" : "Add Social Media Links"),
//                                   style: OutlinedButton.styleFrom(minimumSize: const Size(double.infinity, 45), foregroundColor: Colors.black87),
//                                 ),
//
//                                 if (_showSocialLinks) ...[
//                                   const SizedBox(height: 10),
//                                   _buildSocialField('Facebook URL', _facebookController, Icons.facebook, Colors.blue[800]!),
//                                   _buildSocialField('Instagram Handle', _instagramController, Icons.camera_alt, Colors.pink),
//                                   _buildNumberField(_whatsappController, 'WhatsApp Number', (val) {
//                                     if (val!.isNotEmpty && val.length != 10) return 'Must be 10 digits';
//                                     return null;
//                                   }, icon: Icons.message, iconColor: Colors.green),
//                                 ]
//                               ],
//                             ),
//                           ),
//                         ),
//
//                         // --- STEP 3: WEBSITE CONTENT (NEW) ---
//                         Step(
//                           state: _currentStep == 2 ? StepState.editing : StepState.indexed,
//                           isActive: _currentStep >= 2,
//                           title: const Text("Content"),
//                           content: Column(
//                             crossAxisAlignment: CrossAxisAlignment.start,
//                             children: [
//                               // --- ABOUT SECTION ---
//                               const Text("About Section", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
//                               const SizedBox(height: 8),
//                               // ✨ NEW: Added Owner Image Button Here (Top of About)
//                               _buildOwnerImageButton(),
//                               const SizedBox(height: 8),
//                               ...List.generate(aboutGroups.length, (index) {
//                                 final group = aboutGroups[index];
//                                 return Card(
//                                   color: Colors.grey[50],
//                                   margin: const EdgeInsets.only(bottom: 12),
//                                   child: Padding(
//                                     padding: const EdgeInsets.all(12),
//                                     child: Column(
//                                       children: [
//                                         _buildTextField(group.headingController, "Heading (e.g. Our Journey)", null),
//                                         const SizedBox(height: 8),
//                                         _buildTextField(group.contentController, "Content description...", null, TextInputType.multiline, 3),
//                                         if (aboutGroups.length > 1)
//                                           Align(
//                                             alignment: Alignment.centerRight,
//                                             child: TextButton(
//                                               onPressed: () => setState(() => aboutGroups.removeAt(index)),
//                                               child: const Text("Remove", style: TextStyle(color: Colors.red)),
//                                             ),
//                                           ),
//                                       ],
//                                     ),
//                                   ),
//                                 );
//                               }),
//                               TextButton.icon(
//                                 onPressed: () => setState(() => aboutGroups.add(AboutGroup())),
//                                 icon: const Icon(Icons.add),
//                                 label: const Text("Add Another Section"),
//                               ),
//
//                               const Divider(height: 30),
//
//                               // --- SERVICES SECTION ---
//                               const Text("Services Section", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
//                               const SizedBox(height: 8),
//                               ...List.generate(serviceGroups.length, (index) {
//                                 final group = serviceGroups[index];
//                                 return Card(
//                                   color: Colors.grey[50],
//                                   margin: const EdgeInsets.only(bottom: 12),
//                                   child: Padding(
//                                     padding: const EdgeInsets.all(12),
//                                     child: Column(
//                                       children: [
//                                         _buildTextField(group.headingController, "Category (e.g. For Men)", null),
//                                         const SizedBox(height: 8),
//                                         _buildTextField(group.itemsController, "Items (one per line)", null, TextInputType.multiline, 3),
//                                         if (serviceGroups.length > 1)
//                                           Align(
//                                             alignment: Alignment.centerRight,
//                                             child: TextButton(
//                                               onPressed: () => setState(() => serviceGroups.removeAt(index)),
//                                               child: const Text("Remove", style: TextStyle(color: Colors.red)),
//                                             ),
//                                           ),
//                                       ],
//                                     ),
//                                   ),
//                                 );
//                               }),
//                               TextButton.icon(
//                                 onPressed: () => setState(() => serviceGroups.add(ServiceGroup())),
//                                 icon: const Icon(Icons.add),
//                                 label: const Text("Add Service Category"),
//                               ),
//
//                               const SizedBox(height: 20),
//
//                               // PREVIEW BUTTON
//                               SizedBox(
//                                 width: double.infinity,
//                                 child: ElevatedButton.icon(
//                                   onPressed: _previewContent,
//                                   icon: const Icon(Icons.visibility),
//                                   label: const Text("PREVIEW WEBSITE"),
//                                   style: ElevatedButton.styleFrom(
//                                     backgroundColor: Colors.black87,
//                                     foregroundColor: Colors.white,
//                                   ),
//                                 ),
//                               ),
//                             ],
//                           ),
//                         ),
//                       ],
//                     ),
//                   ),
//                 ),
//               ),
//             ],
//           ),
//         ),
//       ),
//     );
//   }
//
//   // --- HELPER WIDGETS (Keep as is) ---
//   Widget _buildProfileHeader() {
//     return GestureDetector(
//       onTap: _pickbusinessLogo,
//       child: Column(
//         mainAxisSize: MainAxisSize.min,
//         children: [
//           Stack(
//             alignment: Alignment.center,
//             children: [
//               CircleAvatar(
//                 radius: 45,
//                 backgroundColor: const Color(0xFFFFD700),
//                 backgroundImage:
//                 _businessLogo != null ? FileImage(_businessLogo!) : null,
//                 child: _businessLogo == null
//                     ? const Icon(
//                   Icons.business_rounded,
//                   size: 45,
//                   color: Colors.black87,
//                 )
//                     : null,
//               ),
//               Positioned(
//                 right: 0,
//                 bottom: 0,
//                 child: Container(
//                   padding: const EdgeInsets.all(6),
//                   decoration: const BoxDecoration(
//                     color: Colors.white,
//                     shape: BoxShape.circle,
//                     boxShadow: [
//                       BoxShadow(
//                         blurRadius: 3,
//                         color: Colors.black26,
//                       ),
//                     ],
//                   ),
//                   child: const Icon(
//                     Icons.camera_alt,
//                     size: 18,
//                     color: Colors.black87,
//                   ),
//                 ),
//               ),
//             ],
//           ),
//
//           const SizedBox(height: 8.0),
//
//           const Text(
//             "Business logo",
//             style: TextStyle(
//               fontSize: 14,
//               fontWeight: FontWeight.w500,
//               color: Colors.black87,
//             ),
//           ),
//         ],
//       ),
//     );
//   }
//
//   // ✨ NEW: Advanced Color Picker Widget
//   Widget _buildColorPicker(String title, Color currentColor, Function(Color) onColorChanged) {
//     return Column(
//       crossAxisAlignment: CrossAxisAlignment.start,
//       children: [
//         Padding(
//           padding: const EdgeInsets.symmetric(vertical: 8),
//           child: Text(title, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14)),
//         ),
//         GestureDetector(
//           onTap: () {
//             // ✨ Show Color Picker Dialog
//             showDialog(
//               context: context,
//               builder: (context) {
//                 Color tempColor = currentColor;
//                 return AlertDialog(
//                   title: const Text('Pick a color'),
//                   content: SingleChildScrollView(
//                     child: ColorPicker(
//                       pickerColor: currentColor,
//                       onColorChanged: (color) => tempColor = color,
//                       enableAlpha: false,
//                       displayThumbColor: true,
//                       paletteType: PaletteType.hsvWithHue,
//                     ),
//                   ),
//                   actions: [
//                     TextButton(
//                       child: const Text('Select'),
//                       onPressed: () {
//                         onColorChanged(tempColor); // Save color
//                         Navigator.of(context).pop();
//                       },
//                     ),
//                   ],
//                 );
//               },
//             );
//           },
//           child: Container(
//             padding: const EdgeInsets.all(12),
//             decoration: BoxDecoration(
//               color: Colors.white,
//               borderRadius: BorderRadius.circular(10),
//               border: Border.all(color: Colors.grey.shade300),
//             ),
//             child: Row(
//               children: [
//                 // Color Circle Preview
//                 Container(
//                   width: 40,
//                   height: 40,
//                   decoration: BoxDecoration(
//                       color: currentColor,
//                       shape: BoxShape.circle,
//                       border: Border.all(color: Colors.grey.shade300),
//                       boxShadow: [
//                         BoxShadow(color: currentColor.withOpacity(0.4), blurRadius: 4, offset: const Offset(0, 2))
//                       ]
//                   ),
//                 ),
//                 const SizedBox(width: 15),
//                 // Text
//                 Expanded(
//                   child: Text(
//                     "Tap to change color",
//                     style: TextStyle(color: Colors.grey[700], fontWeight: FontWeight.w500),
//                   ),
//                 ),
//                 const Icon(Icons.color_lens_outlined, color: Colors.grey),
//               ],
//             ),
//           ),
//         ),
//       ],
//     );
//   }
//
//   Widget _buildLabel(String text) => Padding(padding: const EdgeInsets.only(top: 10, bottom: 5), child: Align(alignment: Alignment.centerLeft, child: Text(text, style: const TextStyle(fontWeight: FontWeight.w600))));
//
//   Widget _buildTextField(TextEditingController controller, String hint, String? Function(String?)? validator, [TextInputType type = TextInputType.text, int lines = 1]) {
//     return TextFormField(
//       controller: controller,
//       keyboardType: type,
//       maxLines: lines,
//       validator: validator,
//       decoration: InputDecoration(
//         hintText: hint,
//         filled: true,
//         fillColor: Colors.grey[100],
//         contentPadding: const EdgeInsets.symmetric(horizontal: 15, vertical: 12),
//         border: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: BorderSide.none),
//       ),
//     );
//   }
//
//   Widget _buildNumberField(TextEditingController controller, String hint, String? Function(String?)? validator, {IconData? icon, Color? iconColor}) {
//     return TextFormField(
//       controller: controller,
//       keyboardType: TextInputType.phone,
//       maxLength: 10,
//       validator: validator,
//       inputFormatters: [FilteringTextInputFormatter.digitsOnly],
//       decoration: InputDecoration(
//         prefixIcon: icon != null ? Icon(icon, color: iconColor) : const Icon(Icons.phone, color: Colors.grey),
//         hintText: hint,
//         counterText: "",
//         filled: true,
//         fillColor: Colors.grey[100],
//         contentPadding: const EdgeInsets.symmetric(horizontal: 15, vertical: 12),
//         border: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: BorderSide.none),
//       ),
//     );
//   }
//
//   Widget _buildMediaButton({required IconData icon, required String label, required VoidCallback onTap, bool isSelected = false}) {
//     return InkWell(
//       onTap: onTap,
//       child: Container(
//         padding: const EdgeInsets.symmetric(vertical: 12),
//         decoration: BoxDecoration(
//             color: isSelected ? const Color(0xFFFFF4D6) : Colors.transparent,
//             border: Border.all(color: isSelected ? const Color(0xFFB88A00) : Colors.grey[300]!),
//             borderRadius: BorderRadius.circular(10)
//         ),
//         child: Column(children: [
//           Icon(icon, color: const Color(0xFFB88A00)),
//           const SizedBox(height: 5),
//           Text(label, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold))
//         ]),
//       ),
//     );
//   }
//
//   Widget _buildSocialField(String label, TextEditingController controller, IconData icon, Color color) {
//     return Padding(
//       padding: const EdgeInsets.only(top: 10.0),
//       child: TextFormField(
//         controller: controller,
//         decoration: InputDecoration(
//           prefixIcon: Padding(
//             padding: const EdgeInsets.all(12.0),
//             child: Icon(icon, color: color, size: 24),
//           ),
//           labelText: label,
//           filled: true,
//           fillColor: Colors.white,
//           border: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: BorderSide(color: Colors.grey.shade300)),
//           enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: BorderSide(color: Colors.grey.shade300)),
//           contentPadding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
//         ),
//       ),
//     );
//   }
// }


import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_colorpicker/flutter_colorpicker.dart';
import 'package:image_picker/image_picker.dart';
import 'package:visiting_card/About%20&%20Services/about_group.dart';
import 'package:visiting_card/About%20&%20Services/content_preview_screen.dart';
import 'package:visiting_card/About%20&%20Services/service_group.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';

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

class _CompleteProfileScreenState extends State<CompleteProfileScreen> {
  // --- WIZARD STATE ---
  int _currentStep = 0;
  final _step1FormKey = GlobalKey<FormState>();
  final _step2FormKey = GlobalKey<FormState>();

  // --- CONTENT FORM STATE (For Step 3) ---
  final List<AboutGroup> aboutGroups = [AboutGroup()];
  final List<ServiceGroup> serviceGroups = [ServiceGroup()];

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
  List<XFile>? _galleryPhotos;
  File? _galleryVideo;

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

  @override
  void initState() {
    super.initState();
    if (widget.existingData != null) {
      final data = widget.existingData!;
      // Load Personal
      _fullNameController.text = data['fullName'] ?? '';
      _jobTitleController.text = data['jobTitle'] ?? '';
      _mobileController.text = data['mobile'] ?? '';

      // Load Business
      _companyController.text = data['business'] ?? '';
      _taglineController.text = data['tagline'] ?? '';
      _emailController.text = data['email'] ?? '';
      _addressController.text = data['address'] ?? '';
      _facebookController.text = data['facebook'] ?? '';
      _instagramController.text = data['instagram'] ?? '';
      _whatsappController.text = data['whatsapp'] ?? '';

      if (data['businessLogoPath'] != null) _businessLogo = File(data['businessLogoPath']);
      if (data['ownerImagePath'] != null) _ownerImage = File(data['ownerImagePath']);

      if (data['primaryColor'] != null) _primaryColor = Color(int.parse(data['primaryColor']));
      if (data['secondaryColor'] != null) _secondaryColor = Color(int.parse(data['secondaryColor']));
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
  }

  // --- PICKER FUNCTIONS ---
  Future<void> _pickbusinessLogo() async {
    try {
      final XFile? pickedFile = await _picker.pickImage(source: ImageSource.gallery);
      if (pickedFile != null) setState(() => _businessLogo = File(pickedFile.path));
    } catch (e) { debugPrint('Error: $e'); }
  }

  Future<void> _pickOwnerImage() async {
    try {
      final XFile? pickedFile = await _picker.pickImage(source: ImageSource.gallery);
      if (pickedFile != null) setState(() => _ownerImage = File(pickedFile.path));
    } catch (e) { debugPrint('Error: $e'); }
  }

  Future<void> _pickCardPhotos() async {
    try {
      final List<XFile> images = await _picker.pickMultiImage();
      if (images.isNotEmpty) {
        setState(() => _galleryPhotos = images);
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('${images.length} Photos Selected')));
      }
    } catch (e) { debugPrint('Error: $e'); }
  }

  Future<void> _pickCardVideo() async {
    try {
      final XFile? video = await _picker.pickVideo(source: ImageSource.gallery);
      if (video != null) {
        setState(() => _galleryVideo = File(video.path));
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Video Selected Successfully')));
      }
    } catch (e) { debugPrint('Error: $e'); }
  }

  // --- SUBMIT FORM FUNCTION ---
  void _submitForm() {
    final aboutData = aboutGroups
        .map((g) => {
      "heading": g.headingController.text.trim(),
      "content": g.contentController.text.trim(),
    })
        .where((g) => (g["heading"] as String).isNotEmpty || (g["content"] as String).isNotEmpty)
        .toList();

    final servicesData = serviceGroups
        .map((g) => {
      "heading": g.headingController.text.trim(),
      "items": _toList(g.itemsController.text),
    })
        .where((g) => (g["heading"] as String).isNotEmpty)
        .toList();

    final profileData = {
      // Step 1
      'fullName': _fullNameController.text,
      'jobTitle': _jobTitleController.text,
      'mobile': _mobileController.text,
      'ownerImagePath': _ownerImage?.path,
      // Step 2
      'business': _companyController.text,
      'tagline': _taglineController.text,
      'email': _emailController.text,
      'address': _addressController.text,
      'businessLogoPath': _businessLogo?.path,
      'primaryColor': _primaryColor.value.toString(),
      'secondaryColor': _secondaryColor.value.toString(),
      'galleryImages': _galleryPhotos?.map((e) => e.path).toList(),
      'videoPath': _galleryVideo?.path,
      'facebook': _facebookController.text,
      'instagram': _instagramController.text,
      'whatsapp': _whatsappController.text,
      // Step 3
      'aboutGroups': aboutData,
      'serviceGroups': servicesData,
      'isPremium': widget.isFullAccess,
    };

    widget.onCardCreated?.call(profileData);
    Navigator.pop(context);
  }

  // --- PREVIEW FUNCTION ---
  void _previewContent() {
    final aboutData = aboutGroups
        .map((g) => {
      "heading": g.headingController.text.trim(),
      "content": g.contentController.text.trim(),
    })
        .where((g) => (g["heading"] as String).isNotEmpty || (g["content"] as String).isNotEmpty)
        .toList();

    final servicesData = serviceGroups
        .map((g) => {
      "heading": g.headingController.text.trim(),
      "items": _toList(g.itemsController.text),
    })
        .where((g) => (g["heading"] as String).isNotEmpty)
        .toList();

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => ContentPreviewScreen(
          businessName: _companyController.text,
          address: _addressController.text,
          mobile: _mobileController.text,
          email: _emailController.text,
          aboutGroups: aboutData,
          serviceGroups: servicesData,
          websiteBackgroundColor: _primaryColor,
          websiteAccentColor: _secondaryColor,
          ownerImage: _ownerImage,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          image: DecorationImage(image: AssetImage('assets/background-bg.jpg'), fit: BoxFit.cover),
        ),
        child: SafeArea(
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 20),
                child: Text(
                  widget.isFullAccess ? 'Edit Profile' : 'Create Profile',
                  style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Colors.black87),
                ),
              ),

              Expanded(
                child: Container(
                  margin: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.95),
                    borderRadius: BorderRadius.circular(20),
                    boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 10)],
                  ),
                  child: Theme(
                    data: Theme.of(context).copyWith(
                      colorScheme: const ColorScheme.light(primary: Color(0xFFB88A00)),
                    ),
                    child: Stepper(
                      type: StepperType.horizontal,
                      physics: const ClampingScrollPhysics(), // Prevents bounce/overflow issues
                      currentStep: _currentStep,
                      elevation: 0,

                      controlsBuilder: (context, details) {
                        final isLastStep = _currentStep == 2;
                        return Padding(
                          padding: const EdgeInsets.only(top: 30.0),
                          child: Row(
                            children: [
                              if (_currentStep != 0)
                                Expanded(
                                  child: OutlinedButton(
                                    onPressed: details.onStepCancel,
                                    style: OutlinedButton.styleFrom(
                                      padding: const EdgeInsets.symmetric(vertical: 15),
                                      side: const BorderSide(color: Colors.black54),
                                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                                    ),
                                    child: const Text("BACK", style: TextStyle(color: Colors.black87)),
                                  ),
                                ),

                              if (_currentStep != 0) const SizedBox(width: 15),

                              Expanded(
                                child: ElevatedButton(
                                  onPressed: details.onStepContinue,
                                  style: ElevatedButton.styleFrom(
                                    padding: const EdgeInsets.symmetric(vertical: 15),
                                    backgroundColor: const Color(0xFFFFDB1D),
                                    foregroundColor: Colors.black,
                                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                                  ),
                                  child: Text(
                                    isLastStep ? "FINISH & SAVE" : "NEXT STEP",
                                    style: const TextStyle(fontWeight: FontWeight.bold),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        );
                      },

                      onStepContinue: () {
                        if (_currentStep == 0) {
                          if (_step1FormKey.currentState!.validate()) setState(() => _currentStep = 1);
                        } else if (_currentStep == 1) {
                          if (_step2FormKey.currentState!.validate()) setState(() => _currentStep = 2);
                        } else {
                          _submitForm();
                        }
                      },
                      onStepCancel: () {
                        if (_currentStep > 0) setState(() => _currentStep -= 1);
                      },

                      steps: [
                        // --- STEP 1: PERSONAL (Owner Info) ---
                        Step(
                          state: _currentStep > 0 ? StepState.complete : StepState.indexed,
                          isActive: _currentStep >= 0,
                          // ✨ Small font to prevent overflow
                          title: const Text("Personal", style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.bold)),
                          content: Form(
                            key: _step1FormKey,
                            child: Column(
                              children: [
                                const SizedBox(height: 5),
                                _buildOwnerImageButton(),
                                const SizedBox(height: 15),

                                _buildLabel('Owner Name *'),
                                _buildTextField(_fullNameController, 'Enter Name', (v) => v!.isEmpty ? 'Required' : null),

                                _buildLabel('Job Title'),
                                _buildTextField(_jobTitleController, 'Job Title', null),

                                if (widget.isFullAccess) ...[
                                  _buildLabel('Mobile Number'),
                                  _buildNumberField(_mobileController, 'Enter Mobile Number', (val) {
                                    if (val == null || val.isEmpty) return 'Required';
                                    if (val.length != 10) return 'Must be exactly 10 digits';
                                    return null;
                                  }),
                                ],
                              ],
                            ),
                          ),
                        ),

                        // --- STEP 2: BUSINESS (Updated Order: Logo -> Info -> Colors -> Social) ---
                        Step(
                          state: _currentStep > 1 ? StepState.complete : StepState.indexed,
                          isActive: _currentStep >= 1,
                          // ✨ Small font to prevent overflow
                          title: const Text("Business", style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
                          content: Form(
                            key: _step2FormKey,
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                // 1. Logo
                                Center(child: _buildBusinessLogoHeader()),
                                const SizedBox(height: 15),

                                // 2. Details
                                _buildLabel('Business Name'),
                                _buildTextField(_companyController, 'Tech Solutions', (v) => v!.isEmpty ? 'Required' : null),

                                _buildLabel('Business Tagline'),
                                _buildTextField(_taglineController, 'Your Tagline', null),

                                _buildLabel('Email'),
                                _buildTextField(_emailController, 'business@mail.com', (v) => v!.isNotEmpty && !v.contains('@') ? 'Invalid' : null),

                                if (widget.isFullAccess) ...[
                                  _buildLabel('Address'),
                                  _buildTextField(_addressController, '123 Street, City', null, TextInputType.streetAddress, 2),
                                ],

                                const SizedBox(height: 15),
                                const Divider(),
                                const SizedBox(height: 12),
                                const Text("Theme & Media", style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                                const SizedBox(height: 8.0),

                                // 3. Colors & Media
                                _buildColorPicker("Primary Color", _primaryColor, (c) => setState(() => _primaryColor = c)),
                                const SizedBox(height: 10),
                                _buildColorPicker("Secondary Color", _secondaryColor, (c) => setState(() => _secondaryColor = c)),

                                const SizedBox(height: 15),

                                Row(
                                  children: [
                                    Expanded(
                                      child: _buildMediaButton(
                                          icon: Icons.image,
                                          label: _galleryPhotos == null ? 'Add Photos' : '${_galleryPhotos!.length} Photos',
                                          isSelected: _galleryPhotos != null,
                                          onTap: _pickCardPhotos
                                      ),
                                    ),
                                    const SizedBox(width: 15),
                                    Expanded(
                                      child: _buildMediaButton(
                                          icon: Icons.video_collection,
                                          label: _galleryVideo == null ? 'Add Video' : 'Video Added',
                                          isSelected: _galleryVideo != null,
                                          onTap: _pickCardVideo
                                      ),
                                    ),
                                  ],
                                ),

                                const SizedBox(height: 15),
                                const Divider(),
                                const SizedBox(height: 15),
                                const Text("Social Links", style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                                const SizedBox(height: 8.0),
                                // 4. Social Links (Moved to Bottom)
                                OutlinedButton.icon(
                                  onPressed: () => setState(() => _showSocialLinks = !_showSocialLinks),
                                  icon: Icon(_showSocialLinks ? Icons.keyboard_arrow_up : Icons.link),
                                  label: Text(_showSocialLinks ? "Hide Social Links" : "Add Social Media Links"),
                                  style: OutlinedButton.styleFrom(minimumSize: const Size(double.infinity, 45), foregroundColor: Colors.black87),
                                ),

                                if (_showSocialLinks) ...[
                                  const SizedBox(height: 10),
                                  _buildSocialField('Facebook URL', _facebookController, FontAwesomeIcons.facebook, const Color(0xFF1877F2)),
                                  _buildSocialField('Instagram Handle', _instagramController, FontAwesomeIcons.instagram, const Color(0xFFE4405F)),
                                  const SizedBox(height: 15),
                                  _buildNumberField(
                                      _whatsappController,
                                      'WhatsApp Number',
                                          (val) {
                                        if (val!.isNotEmpty && val.length != 10) return 'Must be 10 digits';
                                        return null;
                                      },
                                      icon: FontAwesomeIcons.whatsapp, // ✨ CHANGE: Icon
                                      iconColor: const Color(0xFF25D366) // ✨ CHANGE: Original WhatsApp Green
                                  ),
                                ],
                              ],
                            ),
                          ),
                        ),

                        // --- STEP 3: CONTENT (About & Services) ---
                        Step(
                          state: _currentStep == 2 ? StepState.editing : StepState.indexed,
                          isActive: _currentStep >= 2,
                          // ✨ Small font to prevent overflow
                          title: const Text("Content", style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
                          content: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text("About Section", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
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
                                        _buildTextField(group.headingController, "Heading (e.g. Our Journey)", null),
                                        const SizedBox(height: 8),
                                        _buildTextField(group.contentController, "Content description...", null, TextInputType.multiline, 3),
                                        if (aboutGroups.length > 1)
                                          Align(
                                            alignment: Alignment.centerRight,
                                            child: TextButton(
                                              onPressed: () => setState(() => aboutGroups.removeAt(index)),
                                              child: const Text("Remove", style: TextStyle(color: Colors.red)),
                                            ),
                                          ),
                                      ],
                                    ),
                                  ),
                                );
                              }),
                              TextButton.icon(
                                onPressed: () => setState(() => aboutGroups.add(AboutGroup())),
                                icon: const Icon(Icons.add),
                                label: const Text("Add Another Section"),
                              ),

                              const Divider(height: 30),

                              const Text("Services Section", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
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
                                        _buildTextField(group.headingController, "Category (e.g. For Men)", null),
                                        const SizedBox(height: 8),
                                        _buildTextField(group.itemsController, "Items (one per line)", null, TextInputType.multiline, 3),
                                        if (serviceGroups.length > 1)
                                          Align(
                                            alignment: Alignment.centerRight,
                                            child: TextButton(
                                              onPressed: () => setState(() => serviceGroups.removeAt(index)),
                                              child: const Text("Remove", style: TextStyle(color: Colors.red)),
                                            ),
                                          ),
                                      ],
                                    ),
                                  ),
                                );
                              }),
                              TextButton.icon(
                                onPressed: () => setState(() => serviceGroups.add(ServiceGroup())),
                                icon: const Icon(Icons.add),
                                label: const Text("Add Service Category"),
                              ),

                              const SizedBox(height: 20),

                              SizedBox(
                                width: double.infinity,
                                child: ElevatedButton.icon(
                                  onPressed: _previewContent,
                                  icon: const Icon(Icons.visibility),
                                  label: const Text("PREVIEW WEBSITE"),
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: Colors.black87,
                                    foregroundColor: Colors.white,
                                  ),
                                ),
                              ),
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
      ),
    );
  }

  // --- HELPER WIDGETS ---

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
                    ? DecorationImage(image: FileImage(_ownerImage!), fit: BoxFit.cover)
                    : null,
              ),
              child: _ownerImage == null
                  ? Icon(Icons.person_add, size: 35, color: Colors.grey[600])
                  : null,
            ),
            const SizedBox(height: 8),
            const Text("Upload Owner Photo", style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.black87)),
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
                backgroundImage:
                _businessLogo != null ? FileImage(_businessLogo!) : null,
                child: _businessLogo == null
                    ? const Icon(
                  Icons.business_rounded,
                  size: 45,
                  color: Colors.black87,
                )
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
                      BoxShadow(
                        blurRadius: 3,
                        color: Colors.black26,
                      ),
                    ],
                  ),
                  child: const Icon(
                    Icons.camera_alt,
                    size: 18,
                    color: Colors.black87,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8.0),
          const Text(
            "Business Logo",
            style: TextStyle(fontSize: 14, fontWeight: FontWeight.w500, color: Colors.grey),
          ),
        ],
      ),
    );
  }

  Widget _buildColorPicker(String title, Color currentColor, Function(Color) onColorChanged) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 8),
          child: Text(title, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14)),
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
                        BoxShadow(color: currentColor.withOpacity(0.4), blurRadius: 4, offset: const Offset(0, 2))
                      ]
                  ),
                ),
                const SizedBox(width: 15),
                Expanded(
                  child: Text(
                    "Tap to change color",
                    style: TextStyle(color: Colors.grey[700], fontWeight: FontWeight.w500),
                  ),
                ),
                const Icon(Icons.color_lens_outlined, color: Colors.grey),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildLabel(String text) => Padding(padding: const EdgeInsets.only(top: 10, bottom: 5), child: Align(alignment: Alignment.centerLeft, child: Text(text, style: const TextStyle(fontWeight: FontWeight.w600))));

  Widget _buildTextField(TextEditingController controller, String hint, String? Function(String?)? validator, [TextInputType type = TextInputType.text, int lines = 1]) {
    return TextFormField(
      controller: controller,
      keyboardType: type,
      maxLines: lines,
      validator: validator,
      decoration: InputDecoration(
        hintText: hint,
        filled: true,
        fillColor: Colors.grey[100],
        contentPadding: const EdgeInsets.symmetric(horizontal: 15, vertical: 12),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: BorderSide.none),
      ),
    );
  }

  Widget _buildNumberField(TextEditingController controller, String hint, String? Function(String?)? validator, {IconData? icon, Color? iconColor}) {
    return TextFormField(
      controller: controller,
      keyboardType: TextInputType.phone,
      maxLength: 10,
      validator: validator,
      inputFormatters: [FilteringTextInputFormatter.digitsOnly],
      decoration: InputDecoration(
        prefixIcon: icon != null ? Icon(icon, color: iconColor) : const Icon(Icons.phone, color: Colors.grey),
        hintText: hint,
        counterText: "",
        filled: true,
        fillColor: Colors.grey[100],
        contentPadding: const EdgeInsets.symmetric(horizontal: 15, vertical: 12),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: BorderSide.none),
      ),
    );
  }

  Widget _buildMediaButton({required IconData icon, required String label, required VoidCallback onTap, bool isSelected = false}) {
    return InkWell(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
            color: isSelected ? const Color(0xFFFFF4D6) : Colors.transparent,
            border: Border.all(color: isSelected ? const Color(0xFFB88A00) : Colors.grey[300]!),
            borderRadius: BorderRadius.circular(10)
        ),
        child: Column(children: [
          Icon(icon, color: const Color(0xFFB88A00)),
          const SizedBox(height: 5),
          Text(label, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold))
        ]),
      ),
    );
  }

  Widget _buildSocialField(String label, TextEditingController controller, IconData icon, Color color) {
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
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: BorderSide(color: Colors.grey.shade300)),
          enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: BorderSide(color: Colors.grey.shade300)),
          contentPadding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
        ),
      ),
    );
  }
}