// import 'dart:io';
// import 'package:flutter/material.dart';
// import 'package:flutter/services.dart';
// import 'package:flutter_colorpicker/flutter_colorpicker.dart';
// import 'package:image_picker/image_picker.dart';
// import 'package:font_awesome_flutter/font_awesome_flutter.dart';
// import 'package:visiting_card/About%20&%20Services/about_group.dart';
// import 'package:visiting_card/About%20&%20Services/content_preview_screen.dart';
// import 'package:visiting_card/About%20&%20Services/service_group.dart';
//
// // --- 1. DATA MODEL FOR PLANS ---
// class PlanModel {
//   final String title;
//   final String price;
//   final String subPrice;
//   final List<String> features;
//   final Color primaryColor;
//   final IconData icon;
//   final Gradient? backgroundGradient;
//   final bool isPopular;
//   final String? badgeText;
//
//   PlanModel({
//     required this.title,
//     required this.price,
//     this.subPrice = "",
//     required this.features,
//     required this.primaryColor,
//     required this.icon,
//     this.backgroundGradient,
//     this.isPopular = false,
//     this.badgeText,
//   });
// }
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
//
//   // Form Keys for Validation
//   final _step1FormKey = GlobalKey<FormState>(); // Personal
//   final _step2FormKey = GlobalKey<FormState>(); // Business Details
//   final _step3FormKey = GlobalKey<FormState>(); // Theme & Media (New)
//
//   // --- CONTENT FORM STATE (For Step 4) ---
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
//   // --- VARIABLES ---
//   final ImagePicker _picker = ImagePicker();
//   File? _businessLogo;
//   File? _ownerImage;
//   List<XFile>? _galleryPhotos;
//   File? _galleryVideo;
//
//   // Controllers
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
//
//   bool _showSocialLinks = false;
//
//   @override
//   void initState() {
//     super.initState();
//     if (widget.existingData != null) {
//       final data = widget.existingData!;
//       _fullNameController.text = data['fullName'] ?? '';
//       _jobTitleController.text = data['jobTitle'] ?? '';
//       _mobileController.text = data['mobile'] ?? '';
//       _companyController.text = data['business'] ?? '';
//       _taglineController.text = data['tagline'] ?? '';
//       _emailController.text = data['email'] ?? '';
//       _addressController.text = data['address'] ?? '';
//       _facebookController.text = data['facebook'] ?? '';
//       _instagramController.text = data['instagram'] ?? '';
//       _whatsappController.text = data['whatsapp'] ?? '';
//
//       if (data['businessLogoPath'] != null) _businessLogo = File(data['businessLogoPath']);
//       if (data['ownerImagePath'] != null) _ownerImage = File(data['ownerImagePath']);
//
//       if (data['primaryColor'] != null) _primaryColor = Color(int.parse(data['primaryColor']));
//       if (data['secondaryColor'] != null) _secondaryColor = Color(int.parse(data['secondaryColor']));
//     }
//   }
//
//   @override
//   void dispose() {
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
//   // --- PICKER FUNCTIONS ---
//   Future<void> _pickbusinessLogo() async {
//     try {
//       final XFile? pickedFile = await _picker.pickImage(source: ImageSource.gallery);
//       if (pickedFile != null) setState(() => _businessLogo = File(pickedFile.path));
//     } catch (e) { debugPrint('Error: $e'); }
//   }
//
//   Future<void> _pickOwnerImage() async {
//     try {
//       final XFile? pickedFile = await _picker.pickImage(source: ImageSource.gallery);
//       if (pickedFile != null) setState(() => _ownerImage = File(pickedFile.path));
//     } catch (e) { debugPrint('Error: $e'); }
//   }
//
//   Future<void> _pickCardPhotos() async {
//     try {
//       final List<XFile> images = await _picker.pickMultiImage();
//       if (images.isNotEmpty) {
//         setState(() => _galleryPhotos = images);
//         ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('${images.length} Photos Selected')));
//       }
//     } catch (e) { debugPrint('Error: $e'); }
//   }
//
//   Future<void> _pickCardVideo() async {
//     try {
//       final XFile? video = await _picker.pickVideo(source: ImageSource.gallery);
//       if (video != null) {
//         setState(() => _galleryVideo = File(video.path));
//         ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Video Selected Successfully')));
//       }
//     } catch (e) { debugPrint('Error: $e'); }
//   }
//
//   // --- FINAL SUBMIT FUNCTION ---
//   void _finalSubmit(PlanModel selectedPlan) {
//     // 1. Gather Content Data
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
//         .where((g) => (g["heading"] as String).isNotEmpty)
//         .toList();
//
//     // 2. Determine Plan Details
//     bool isPremium = selectedPlan.title != 'Basic';
//     String tag1 = selectedPlan.title;
//     String tag2 = selectedPlan.isPopular ? "Popular" : "";
//
//     // 3. Prepare Final Data Map
//     final profileData = {
//       'cardTitle': "My Business Card (${selectedPlan.title})",
//       'tag1': tag1,
//       'tag2': tag2,
//       'isPremium': isPremium,
//       // Step 1: Personal
//       'fullName': _fullNameController.text,
//       'jobTitle': _jobTitleController.text,
//       'mobile': _mobileController.text,
//       'ownerImagePath': _ownerImage?.path,
//       // Step 2: Business
//       'business': _companyController.text,
//       'tagline': _taglineController.text,
//       'email': _emailController.text,
//       'address': _addressController.text,
//       'businessLogoPath': _businessLogo?.path,
//       // Step 3: Theme & Media
//       'primaryColor': _primaryColor.value.toString(),
//       'secondaryColor': _secondaryColor.value.toString(),
//       'galleryImages': _galleryPhotos?.map((e) => e.path).toList(),
//       'videoPath': _galleryVideo?.path,
//       'facebook': _facebookController.text,
//       'instagram': _instagramController.text,
//       'whatsapp': _whatsappController.text,
//       // Step 4: Content
//       'aboutGroups': aboutData,
//       'serviceGroups': servicesData,
//     };
//
//     // 4. Send Data to Parent & Close Screen
//     widget.onCardCreated?.call(profileData);
//     Navigator.pop(context);
//   }
//
//   // --- PREVIEW FUNCTION ---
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
//           websiteBackgroundColor: _primaryColor,
//           websiteAccentColor: _secondaryColor,
//           ownerImage: _ownerImage,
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
//                 padding: const EdgeInsets.symmetric(vertical: 15),
//                 child: Text(
//                   widget.isFullAccess ? 'Card Form' : 'Card Form',
//                   style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Colors.black87),
//                 ),
//               ),
//
//               Expanded(
//                 child: Container(
//                   margin: const EdgeInsets.symmetric(horizontal: 8.0, vertical: 5.0),
//                   decoration: BoxDecoration(
//                     color: Colors.white.withOpacity(0.95),
//                     borderRadius: BorderRadius.circular(20),
//                     boxShadow: [BoxShadow(color: Colors.black26, blurRadius: 8.0)],
//                   ),
//                   child: Theme(
//                     data: Theme.of(context).copyWith(
//                       colorScheme: const ColorScheme.light(primary: Color(
//                           0xFFAF9440)),
//                     ),
//                     child: Stepper(
//                       onStepTapped: (index) => setState(() => _currentStep = index),
//                       stepIconMargin: const EdgeInsets.only(right: 4),
//                       type: StepperType.horizontal,
//                       physics: const ClampingScrollPhysics(),
//                       currentStep: _currentStep,
//                       elevation: 0,
//
//                       // Controls (Back/Next Buttons)
//                       controlsBuilder: (context, details) {
//                         // Plan Step is now Index 4
//                         if (_currentStep == 4) {
//                           return Padding(
//                             padding: const EdgeInsets.only(top: 10.0),
//                             child: OutlinedButton(
//                               onPressed: details.onStepCancel,
//                               style: OutlinedButton.styleFrom(
//                                 minimumSize: const Size(double.infinity, 45),
//                                 side: const BorderSide(color: Colors.black54),
//                               ),
//                               child: const Text("BACK TO CONTENT", style: TextStyle(color: Colors.black87)),
//                             ),
//                           );
//                         }
//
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
//                                     // Step 3 (Content) Next -> Select Plan
//                                     _currentStep == 3 ? "SELECT PLAN" : "NEXT STEP",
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
//                           // Personal
//                           if (_step1FormKey.currentState!.validate()) setState(() => _currentStep = 1);
//                         } else if (_currentStep == 1) {
//                           // Business
//                           if (_step2FormKey.currentState!.validate()) setState(() => _currentStep = 2);
//                         } else if (_currentStep == 2) {
//                           // Theme & Media
//                           if (_step3FormKey.currentState!.validate()) setState(() => _currentStep = 3);
//                         } else if (_currentStep == 3) {
//                           // Content -> Plans
//                           setState(() => _currentStep = 4);
//                         }
//                       },
//                       onStepCancel: () {
//                         if (_currentStep > 0) setState(() => _currentStep -= 1);
//                       },
//
//                       steps: [
//                         // --- STEP 0: PERSONAL ---
//                         Step(
//                           state: _currentStep > 0 ? StepState.complete : StepState.indexed,
//                           isActive: _currentStep >= 0,
//                           title: const Text("Personal", style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold)),
//                           content: Form(
//                             key: _step1FormKey,
//                             child: Column(
//                               children: [
//                                 const SizedBox(height: 10),
//                                 _buildOwnerImageButton(),
//                                 const SizedBox(height: 20),
//                                 _buildLabel('Owner Name *'),
//                                 _buildTextField(_fullNameController, 'Enter Name', (v) => v!.isEmpty ? 'Required' : null),
//                                 _buildLabel('Job Title'),
//                                 _buildTextField(_jobTitleController, 'Job Title', null),
//                                 if (widget.isFullAccess) ...[
//                                   _buildLabel('Mobile Number'),
//                                   _buildNumberField(_mobileController, 'Enter Mobile Number', (val) {
//                                     if (val == null || val.isEmpty) return 'Required';
//                                     if (val.length != 10) return 'Must be exactly 10 digits';
//                                     return null;
//                                   }),
//                                 ],
//                               ],
//                             ),
//                           ),
//                         ),
//
//                         // --- STEP 1: BUSINESS (Cleaned Up) ---
//                         Step(
//                           state: _currentStep > 1 ? StepState.complete : StepState.indexed,
//                           isActive: _currentStep >= 1,
//                           title: const Text("Business", style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold)),
//                           content: Form(
//                             key: _step2FormKey,
//                             child: Column(
//                               crossAxisAlignment: CrossAxisAlignment.start,
//                               children: [
//                                 Center(child: _buildBusinessLogoHeader()),
//                                 const SizedBox(height: 15),
//                                 _buildLabel('Business Name'),
//                                 _buildTextField(_companyController, 'Tech Solutions', (v) => v!.isEmpty ? 'Required' : null),
//                                 _buildLabel('Business Tagline'),
//                                 _buildTextField(_taglineController, 'Your Tagline', null),
//                                 _buildLabel('Email'),
//                                 _buildTextField(_emailController, 'business@mail.com', (v) => v!.isNotEmpty && !v.contains('@') ? 'Invalid' : null),
//                                 if (widget.isFullAccess) ...[
//                                   _buildLabel('Address'),
//                                   _buildTextField(_addressController, '123 Street, City', null, TextInputType.streetAddress, 2),
//                                 ],
//                                 // Removed Theme, Media & Social from here
//                               ],
//                             ),
//                           ),
//                         ),
//
//                         // --- STEP 2: THEME & MEDIA (New Step) ---
//                         Step(
//                           state: _currentStep > 2 ? StepState.complete : StepState.indexed,
//                           isActive: _currentStep >= 2,
//                           title: const Text("Theme", style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold)),
//                           content: Form(
//                             key: _step3FormKey,
//                             child: Column(
//                               crossAxisAlignment: CrossAxisAlignment.start,
//                               children: [
//                                 const Text("Card Appearance", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
//                                 const SizedBox(height: 10),
//                                 _buildColorPicker("Primary Color", _primaryColor, (c) => setState(() => _primaryColor = c)),
//                                 const SizedBox(height: 10),
//                                 _buildColorPicker("Secondary Color", _secondaryColor, (c) => setState(() => _secondaryColor = c)),
//                                 const SizedBox(height: 20),
//                                 const Divider(),
//                                 const SizedBox(height: 10),
//                                 const Text("Gallery & Video", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
//                                 const SizedBox(height: 10),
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
//                                 const SizedBox(height: 20),
//                                 const Divider(),
//                                 const SizedBox(height: 10),
//                                 const Text("Social Links", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
//                                 const SizedBox(height: 10),
//                                 OutlinedButton.icon(
//                                   onPressed: () => setState(() => _showSocialLinks = !_showSocialLinks),
//                                   icon: Icon(_showSocialLinks ? Icons.keyboard_arrow_up : Icons.link),
//                                   label: Text(_showSocialLinks ? "Hide Social Links" : "Add Social Media Links"),
//                                   style: OutlinedButton.styleFrom(minimumSize: const Size(double.infinity, 45), foregroundColor: Colors.black87),
//                                 ),
//                                 if (_showSocialLinks) ...[
//                                   const SizedBox(height: 10),
//                                   _buildSocialField('Facebook URL', _facebookController, FontAwesomeIcons.facebook, const Color(0xFF1877F2)),
//                                   _buildSocialField('Instagram Handle', _instagramController, FontAwesomeIcons.instagram, const Color(0xFFE4405F)),
//                                   const SizedBox(height: 15),
//                                   _buildNumberField(_whatsappController, 'WhatsApp Number', (val) {
//                                     if (val!.isNotEmpty && val.length != 10) return 'Must be 10 digits';
//                                     return null;
//                                   }, icon: FontAwesomeIcons.whatsapp, iconColor: const Color(0xFF25D366)),
//                                 ],
//                               ],
//                             ),
//                           ),
//                         ),
//
//                         // --- STEP 3: CONTENT ---
//                         Step(
//                           state: _currentStep > 3 ? StepState.complete : StepState.indexed,
//                           isActive: _currentStep >= 3,
//                           title: const Text("Content", style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold)),
//                           content: Column(
//                             crossAxisAlignment: CrossAxisAlignment.start,
//                             children: [
//                               const Text("About Section", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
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
//                               const Divider(height: 30),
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
//                               const SizedBox(height: 20),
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
//
//                         // --- STEP 4: PLANS ---
//                         Step(
//                           state: _currentStep == 4 ? StepState.editing : StepState.indexed,
//                           isActive: _currentStep >= 4,
//                           title: const Text("Plans", style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold)),
//                           content: Column(
//                             crossAxisAlignment: CrossAxisAlignment.start,
//                             children: [
//                               const Text("Choose Your Plan", style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
//                               const Text("Select the best plan to publish your card", style: TextStyle(color: Colors.grey)),
//                               const SizedBox(height: 20),
//
//                               // Render Plan Cards Directly
//                               ..._PlanSelectionWidget.plans.map((plan) {
//                                 return _PlanSelectionWidget._buildPlanCard(
//                                     context,
//                                     plan,
//                                         () => _finalSubmit(plan) // Pass Submit Function
//                                 );
//                               }),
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
//   // --- HELPER WIDGETS ---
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
//                   ? Icon(Icons.person_add, size: 35, color: Colors.grey[600])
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
//   Widget _buildBusinessLogoHeader() {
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
//           const SizedBox(height: 8.0),
//           const Text(
//             "Business Logo",
//             style: TextStyle(fontSize: 14, fontWeight: FontWeight.w500, color: Colors.grey),
//           ),
//         ],
//       ),
//     );
//   }
//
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
//                         onColorChanged(tempColor);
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
//
// // --- PLAN SELECTION WIDGET ---
// class _PlanSelectionWidget {
//   static List<PlanModel> get plans => [
//     // --- 1. Basic Plan ---
//     PlanModel(
//       title: 'Basic',
//       price: '₹149',
//       features: [
//         '1 Card Only',
//         '3 Photos Allowed',
//         '1 Video Allowed',
//         'Standard Theme Colors',
//         'Google Map Link',
//         'WhatsApp Share Link',
//       ],
//       primaryColor: const Color(0xFF607D8B),
//       icon: Icons.credit_card,
//       backgroundGradient: const LinearGradient(
//         colors: [Color(0xFFFFFFFF), Color(0xFFECEFF1)],
//         begin: Alignment.topCenter,
//         end: Alignment.bottomCenter,
//       ),
//     ),
//     // --- 2. Advance Plan ---
//     PlanModel(
//       title: 'Advance',
//       price: '₹349',
//       features: [
//         '3 Cards',
//         '5 Photos Allowed',
//         'Custom Theme Builder',
//         'Enquiry & Feedback Tool',
//       ],
//       primaryColor: const Color(0xFF009688),
//       icon: FontAwesomeIcons.rocket,
//       backgroundGradient: const LinearGradient(
//         colors: [Color(0xFFE0F2F1), Color(0xFFB2DFDB)],
//         begin: Alignment.topCenter,
//         end: Alignment.bottomCenter,
//       ),
//     ),
//     // --- 3. Premium Plan ---
//     PlanModel(
//       title: 'Premium',
//       price: '₹449',
//       features: [
//         'Multiple Cards Support',
//         'Unlimited Media',
//         'Custom Branding (Logo)',
//         'Custom Theme Builder',
//       ],
//       primaryColor: const Color(0xFF673AB7),
//       icon: FontAwesomeIcons.diamond,
//       isPopular: true,
//       badgeText: 'Most Popular',
//       backgroundGradient: const LinearGradient(
//         colors: [Color(0xFFEDE7F6), Color(0xFFD1C4E9)],
//         begin: Alignment.topCenter,
//         end: Alignment.bottomCenter,
//       ),
//     ),
//     // --- 4. Platinum Plan ---
//     PlanModel(
//       title: 'Platinum',
//       price: '₹649',
//       features: [
//         'Multiple Cards',
//         'Unlimited Media',
//         'Custom Branding',
//         'Accept Payments (Gateway)',
//       ],
//       primaryColor: const Color(0xFFFF6F00),
//       icon: FontAwesomeIcons.crown,
//       badgeText: 'Best Value',
//       isPopular: true,
//       backgroundGradient: const LinearGradient(
//         colors: [Color(0xFFFFF8E1), Color(0xFFFFECB3)],
//         begin: Alignment.topCenter,
//         end: Alignment.bottomCenter,
//       ),
//     ),
//   ];
//
//   static Widget _buildFeatureItem(String text) {
//     return Padding(
//       padding: const EdgeInsets.symmetric(vertical: 4.0),
//       child: Row(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           const Padding(
//             padding: EdgeInsets.only(top: 2),
//             child: Icon(Icons.check_circle_rounded, color: Color(0xFF4CAF50), size: 16),
//           ),
//           const SizedBox(width: 8.0),
//           Expanded(
//             child: Text(text, style: const TextStyle(fontSize: 14, color: Colors.black87, height: 1.2)),
//           ),
//         ],
//       ),
//     );
//   }
//
//   static Widget _buildPlanCard(BuildContext context, PlanModel plan, VoidCallback onSelect) {
//     return Container(
//       margin: const EdgeInsets.only(bottom: 20),
//       decoration: BoxDecoration(
//         gradient: plan.backgroundGradient ?? const LinearGradient(colors: [Colors.white, Colors.grey]),
//         borderRadius: BorderRadius.circular(15),
//         border: Border.all(
//           color: plan.isPopular ? plan.primaryColor : Colors.grey.withOpacity(0.3),
//           width: plan.isPopular ? 1.5 : 1,
//         ),
//         boxShadow: [
//           BoxShadow(color: Colors.grey.withOpacity(0.15), spreadRadius: 1, blurRadius: 8.0, offset: const Offset(0, 1)),
//         ],
//       ),
//       child: Stack(
//         children: [
//           Padding(
//             padding: const EdgeInsets.all(15.0),
//             child: Column(
//               crossAxisAlignment: CrossAxisAlignment.start,
//               children: [
//                 Row(
//                   crossAxisAlignment: CrossAxisAlignment.start,
//                   children: [
//                     Container(
//                       padding: const EdgeInsets.all(10),
//                       decoration: const BoxDecoration(color: Colors.white, shape: BoxShape.circle),
//                       child: Icon(plan.icon, size: 24, color: plan.primaryColor),
//                     ),
//                     const SizedBox(width: 15),
//                     Expanded(
//                       child: Column(
//                         crossAxisAlignment: CrossAxisAlignment.start,
//                         children: [
//                           Text(plan.title, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.black87)),
//                           const SizedBox(height: 4),
//                           RichText(
//                             text: TextSpan(children: [
//                               TextSpan(text: plan.price, style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800, color: plan.primaryColor)),
//                               if (plan.subPrice.isNotEmpty)
//                                 TextSpan(text: " / ${plan.subPrice}", style: const TextStyle(fontSize: 12, color: Colors.black54)),
//                             ]),
//                           ),
//                         ],
//                       ),
//                     ),
//                   ],
//                 ),
//                 const SizedBox(height: 15),
//                 const Divider(height: 1, color: Colors.black12),
//                 const SizedBox(height: 15),
//                 ...plan.features.map(_buildFeatureItem),
//                 const SizedBox(height: 15),
//                 SizedBox(
//                   width: double.infinity,
//                   child: ElevatedButton(
//                     onPressed: onSelect,
//                     style: ElevatedButton.styleFrom(
//                       backgroundColor: plan.primaryColor,
//                       foregroundColor: Colors.white,
//                       elevation: 1.5,
//                       padding: const EdgeInsets.symmetric(vertical: 1),
//                       shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
//                     ),
//                     child: const Text("CHOOSE PLAN", style: TextStyle(fontWeight: FontWeight.bold)),
//                   ),
//                 )
//               ],
//             ),
//           ),
//           if (plan.isPopular && plan.badgeText != null)
//             Positioned(
//               top: 0,
//               right: 0,
//               child: Container(
//                 padding: const EdgeInsets.symmetric(horizontal: 8.0, vertical: 4.0),
//                 decoration: BoxDecoration(
//                   color: plan.primaryColor,
//                   borderRadius: const BorderRadius.only(topRight: Radius.circular(13), bottomLeft: Radius.circular(13)),
//                 ),
//                 child: Text(plan.badgeText!, style: const TextStyle(fontSize: 10.5, fontWeight: FontWeight.bold, color: Colors.white)),
//               ),
//             ),
//         ],
//       ),
//     );
//   }
// }

import 'dart:convert'; // 🔥 API CHANGE: For JSON
import 'package:http/http.dart' as http; // 🔥 API CHANGE: For Network Requests
import 'package:shared_preferences/shared_preferences.dart'; // 🔥 API CHANGE: For Token
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_colorpicker/flutter_colorpicker.dart';
import 'package:image_picker/image_picker.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart'; // ✨ Essential for Icons
import 'package:visiting_card/About%20&%20Services/about_group.dart';
import 'package:visiting_card/About%20&%20Services/content_preview_screen.dart';
import 'package:visiting_card/About%20&%20Services/service_group.dart';
import 'package:visiting_card/services/api_service.dart'; // ✅ Ye line zaroori hai

// --- 1. DATA MODEL FOR PLANS ---
class PlanModel {
  final String id; // 🔥 API CHANGE: Added ID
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
    required this.id, // 🔥 API CHANGE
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
  State<CompleteProfileScreen> createState() => _CompleteProfileScreenState ();
}

class _CompleteProfileScreenState extends State<CompleteProfileScreen> {
  // --- WIZARD STATE ---
  int _currentStep = 0;
  bool _isLoading = false; // 🔥 API CHANGE: Loading state variable

  // ✅ NEW: Ye line copy-paste karein (Isi ki wajah se error hai)
  final ApiService _apiService = ApiService();

  // Form Keys for Validation
  final _step1FormKey = GlobalKey<FormState>(); // Personal
  final _step2FormKey = GlobalKey<FormState>(); // Business Details
  final _step3FormKey = GlobalKey<FormState>(); // Theme & Media

  // --- CHANGE 1: Define Keys for Scrolling Logic ---
  final GlobalKey _socialToggleKey = GlobalKey(); // Key for the Button
  final GlobalKey _socialLinksKey = GlobalKey();  // Key for the Content Box

  // --- CONTENT FORM STATE (For Step 4) ---
  final List<AboutGroup> aboutGroups = [AboutGroup()];
  final List<ServiceGroup> serviceGroups = [ServiceGroup()];

  List<PlanModel> _apiPlans = []; // 🔥 API CHANGE: List to store fetched plans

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
              alignment: 0.0, // Aligns top of links to top of view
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

  @override
  void initState() {
    super.initState();
    _fetchPackages(); // 🔥 API CHANGE: Fetch plans when screen loads

    if (widget.existingData != null) {
      final data = widget.existingData!;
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

      if (data['businessLogoPath'] != null) _businessLogo = File(data['businessLogoPath']);
      if (data['ownerImagePath'] != null) _ownerImage = File(data['ownerImagePath']);

      if (data['primaryColor'] != null) _primaryColor = Color(int.parse(data['primaryColor']));
      if (data['secondaryColor'] != null) _secondaryColor = Color(int.parse(data['secondaryColor']));
    }
  }

  // 🔥 API CHANGE START: Fetch Packages Function
  // -----------------------------------------------------------
  Future<void> _fetchPackages() async {
    const String url = "http://oneclickcard.in/api/endpoints/packages/get_package.php";
    try {
      final response = await http.get(Uri.parse(url));

      if (response.statusCode == 200) {
        final jsonResponse = json.decode(response.body);

        if (jsonResponse['status'] == true) {
          List<dynamic> data = jsonResponse['data']; // Assuming 'data' holds the array

          setState(() {
            _apiPlans = data.map((item) {
              // Map API Data to PlanModel
              // Logic to assign Colors/Icons based on Plan Name/Price (Optional customization)
              Color pColor = Colors.blue;
              IconData pIcon = FontAwesomeIcons.box;

              String titleLower = item['package_name'].toString().toLowerCase();
              if(titleLower.contains('basic')) { pColor = const Color(0xFF607D8B); pIcon = Icons.credit_card; }
              else if(titleLower.contains('advance')) { pColor = const Color(0xFF009688); pIcon = FontAwesomeIcons.rocket; }
              else if(titleLower.contains('premium')) { pColor = const Color(0xFF673AB7); pIcon = FontAwesomeIcons.diamond; }
              else if(titleLower.contains('platinum')) { pColor = const Color(0xFFFF6F00); pIcon = FontAwesomeIcons.crown; }

              return PlanModel(
                id: item['id'].toString(),
                title: item['package_name'],
                price: "₹${item['price']}", // Assuming currency is INR
                subPrice: item['duration'] ?? "Yearly",
                features: (item['description'] as String).split(','), // Assuming CSV string
                primaryColor: pColor,
                icon: pIcon,
                isPopular: titleLower.contains('premium') || titleLower.contains('platinum'),
                badgeText: titleLower.contains('premium') ? 'Most Popular' : null,
              );
            }).toList();
          });
        }
      }
    } catch (e) {
      debugPrint("Error fetching packages: $e");
      // Fallback to static plans if API fails
      setState(() {
        _apiPlans = _PlanSelectionWidget.plans;
      });
    }
  }
  // -----------------------------------------------------------
  // 🔥 API CHANGE END
  // ----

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

  // --- FINAL SUBMIT FUNCTION ---
  // void _finalSubmit(PlanModel selectedPlan) {
  //   final aboutData = aboutGroups
  //       .map((g) => {
  //     "heading": g.headingController.text.trim(),
  //     "content": g.contentController.text.trim(),
  //   })
  //       .where((g) => (g["heading"] as String).isNotEmpty || (g["content"] as String).isNotEmpty)
  //       .toList();
  //
  //   final servicesData = serviceGroups
  //       .map((g) => {
  //     "heading": g.headingController.text.trim(),
  //     "items": _toList(g.itemsController.text),
  //   })
  //       .where((g) => (g["heading"] as String).isNotEmpty)
  //       .toList();
  //
  //   bool isPremium = selectedPlan.title != 'Basic';
  //   String tag1 = selectedPlan.title;
  //   String tag2 = selectedPlan.isPopular ? "Popular" : "";
  //
  //   final profileData = {
  //     'cardTitle': "My Business Card (${selectedPlan.title})",
  //     'tag1': tag1,
  //     'tag2': tag2,
  //     'isPremium': isPremium,
  //     // Step 1: Personal
  //     'fullName': _fullNameController.text,
  //     'jobTitle': _jobTitleController.text,
  //     'mobile': _mobileController.text,
  //     'ownerImagePath': _ownerImage?.path,
  //     // Step 2: Business
  //     'business': _companyController.text,
  //     'tagline': _taglineController.text,
  //     'email': _emailController.text,
  //     'address': _addressController.text,
  //     'businessLogoPath': _businessLogo?.path,
  //     // Step 3: Theme & Media
  //     'primaryColor': _primaryColor.value.toString(),
  //     'secondaryColor': _secondaryColor.value.toString(),
  //     'galleryImages': _galleryPhotos?.map((e) => e.path).toList(),
  //     'videoPath': _galleryVideo?.path,
  //     'facebook': _facebookController.text,
  //     'instagram': _instagramController.text,
  //     'whatsapp': _whatsappController.text,
  //     // Step 4: Content
  //     'aboutGroups': aboutData,
  //     'serviceGroups': servicesData,
  //   };
  //
  //   widget.onCardCreated?.call(profileData);
  //   Navigator.pop(context);
  // }

  // --- PREVIEW FUNCTION ---

  void _finalSubmit(PlanModel selectedPlan) async {
    setState(() => _isLoading = true);

    // 1. Prepare JSON Data
    final aboutData = jsonEncode(aboutGroups.map((g) => {
      "heading": g.headingController.text.trim(),
      "content": g.contentController.text.trim(),
    }).toList());

    final servicesData = jsonEncode(serviceGroups.map((g) => {
      "heading": g.headingController.text.trim(),
      "items": _toList(g.itemsController.text),
    }).toList());

    // 2. Convert XFile list to File list (Gallery)
    List<File>? galleryFiles;
    if (_galleryPhotos != null) {
      galleryFiles = _galleryPhotos!.map((e) => File(e.path)).toList();
    }

    // 3. Get Token
    SharedPreferences prefs = await SharedPreferences.getInstance();
    String? token = prefs.getString('auth_token');

    if (token != null) {
      // 4. Call API Service
      final response = await _apiService.createCard(
        token: token,
        packageId: selectedPlan.id, // API se aaya hua ID
        fullName: _fullNameController.text,
        jobTitle: _jobTitleController.text,
        mobileNumber: _mobileController.text,
        ownerImage: _ownerImage,
        businessName: _companyController.text,
        tagline: _taglineController.text,
        email: _emailController.text,
        address: _addressController.text,
        businessLogo: _businessLogo,
        primaryColor: _primaryColor.value.toString(),
        secondaryColor: _secondaryColor.value.toString(),
        facebookLink: _facebookController.text,
        instagramLink: _instagramController.text,
        whatsappNumber: _whatsappController.text,
        videoFile: _galleryVideo,
        galleryImages: galleryFiles,
        aboutSectionJson: aboutData,
        serviceSectionJson: servicesData,
      );

      setState(() => _isLoading = false);

      if (response['status'] == true) {
        // Success Logic
        widget.onCardCreated?.call(response);
        Navigator.pop(context);
      } else {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(response['message'])));
      }
    }
  }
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
      body: Stack(  // 🔥 API CHANGE: Wrapped in Stack for Loading Overlay
        children:[
          Container(
          decoration: const BoxDecoration(
            image: DecorationImage(image: AssetImage('assets/background-bg.jpg'), fit: BoxFit.cover),
          ),
        
          child: SafeArea(
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 15),
                  child: Text(
                    widget.isFullAccess ? 'Card Form' : 'Card Form',
                    style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Colors.black87),
                  ),
                ),
        
                Expanded(
                  child: Container(
                    margin: const EdgeInsets.symmetric(horizontal: 8.0, vertical: 5.0),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.95),
                      borderRadius: BorderRadius.circular(20),
                      boxShadow: [BoxShadow(color: Colors.black26, blurRadius: 8.0)],
                      // gradient: const LinearGradient(
                      //   colors: [Color(0xFFFFFCF4), Color(0xFFFDE4BB)],
                      //   begin: Alignment.topCenter,
                      //   end: Alignment.bottomCenter,
                      //   stops: [0.5, 1.0],
                      // ),
                    ),
                    child: Theme(
                      data: Theme.of(context).copyWith(
                        colorScheme: const ColorScheme.light(primary: Color(
                            0xFFE8C200),),
                        // Customize canvas color to avoid default stepper background issues
                        canvasColor: Colors.transparent,
                      ),
                      child: Stepper(
                        onStepTapped: (index) => setState(() => _currentStep = index),
                        // ✨ KEY CHANGE: Custom Icon Builder Logic
                        stepIconBuilder: (stepIndex, stepState) {
                          // 1. Define Icons
                          IconData stepIcon;
                          switch (stepIndex) {
                            case 0: stepIcon = FontAwesomeIcons.user; break;
                            case 1: stepIcon = FontAwesomeIcons.building; break;
                            case 2: stepIcon = FontAwesomeIcons.palette; break;
                            case 3: stepIcon = FontAwesomeIcons.fileLines; break;
                            case 4: stepIcon = FontAwesomeIcons.creditCard; break;
                            default: stepIcon = Icons.circle;
                          }
        
                          // 2. Define Colors based on Focus/State
                          Color circleColor;
                          Color iconColor;
        
                          if (_currentStep == stepIndex) {
                            // Selected/Active (Focus)
                            circleColor = const Color(0xFFFFD70B); // Bright Yellow
                            iconColor = Colors.black;
                          } else if (_currentStep > stepIndex) {
                            // Completed
                            circleColor = const Color(0xFFFFD700);
                            iconColor = Colors.white;
                          } else {
                            // Inactive
                            circleColor = Colors.grey.shade300;
                            iconColor = Colors.grey.shade700;
                          }
        
                          // 3. Return the Circle Container
                          return Container(
                            width: 40,
                            height: 40,
                            decoration: BoxDecoration(
                              color: circleColor,
                              shape: BoxShape.circle,
                              boxShadow: _currentStep == stepIndex
                                  ? [BoxShadow(color: Colors.orange.withOpacity(0.5), blurRadius: 6, spreadRadius: 2)]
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
        
                        // Controls (Buttons)
                        controlsBuilder: (context, details) {
                          if (_currentStep == 4) {
                            return Padding(
                              padding: const EdgeInsets.only(top: 10.0),
                              child: OutlinedButton(
                                onPressed: details.onStepCancel,
                                style: OutlinedButton.styleFrom(
                                  minimumSize: const Size(double.infinity, 45),
                                  side: const BorderSide(color: Colors.black54),
                                ),
                                child: const Text("BACK TO CONTENT", style: TextStyle(color: Colors.black87)),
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
                                      _currentStep == 3 ? "SELECT PLAN" : "NEXT STEP",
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
                          } else if (_currentStep == 2) {
                            if (_step3FormKey.currentState!.validate()) setState(() => _currentStep = 3);
                          } else if (_currentStep == 3) {
                            setState(() => _currentStep = 4);
                          }
                        },
                        onStepCancel: () {
                          if (_currentStep > 0) setState(() => _currentStep -= 1);
                        },
        
                        steps: [
                          // --- STEP 0: PERSONAL ---
                          Step(
                            state: _currentStep > 0 ? StepState.complete : StepState.indexed,
                            isActive: _currentStep >= 0,
                            title: const SizedBox.shrink(), // Hides Text Title
                            content: Form(
                              key: _step1FormKey,
                              child: Column(
                                children: [
                                  const SizedBox(height: 10),
                                  _buildOwnerImageButton(),
                                  const SizedBox(height: 20),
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
        
                          // --- STEP 1: BUSINESS ---
                          Step(
                            state: _currentStep > 1 ? StepState.complete : StepState.indexed,
                            isActive: _currentStep >= 1,
                            title: const SizedBox.shrink(), // Hides Text Title
                            content: Form(
                              key: _step2FormKey,
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Center(child: _buildBusinessLogoHeader()),
                                  const SizedBox(height: 15),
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
                                ],
                              ),
                            ),
                          ),
        
                          // --- STEP 2: THEME & MEDIA ---
                          Step(
                            state: _currentStep > 2 ? StepState.complete : StepState.indexed,
                            isActive: _currentStep >= 2,
                            title: const SizedBox.shrink(), // Hides Text Title
                            content: Form(
                              key: _step3FormKey,
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Text("Card Appearance", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                                  const SizedBox(height: 10),
                                  _buildColorPicker("Primary Color", _primaryColor, (c) => setState(() => _primaryColor = c)),
                                  const SizedBox(height: 10),
                                  _buildColorPicker("Secondary Color", _secondaryColor, (c) => setState(() => _secondaryColor = c)),
                                  const SizedBox(height: 20),
                                  const Divider(),
                                  const SizedBox(height: 10),
                                  const Text("Gallery & Video", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                                  const SizedBox(height: 10),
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
                                  const SizedBox(height: 20),
                                  const Divider(),
                                  const SizedBox(height: 10),
                                  const Text("Social Links", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                                  const SizedBox(height: 10),
                                  Container(
                                    key: _socialToggleKey, // Assign Toggle Key here
                                    child: OutlinedButton.icon(
                                      onPressed: _handleSocialToggle, // Call the new function
                                      icon: Icon(_showSocialLinks ? Icons.keyboard_arrow_up : Icons.link),
                                      label: Text(_showSocialLinks ? "Hide Social Links" : "Add Social Media Links"),
                                      style: OutlinedButton.styleFrom(minimumSize: const Size(double.infinity, 45), foregroundColor: Colors.black87),
                                    ),
                                  ),
        
                                  AnimatedCrossFade(
                                    firstChild: const SizedBox(width: double.infinity), // Hidden State (Empty)
                                    secondChild: Column( // Visible State
                                      children: [
                                        const SizedBox(height: 10),
                                        _buildSocialField('Facebook URL', _facebookController, FontAwesomeIcons.facebook, const Color(0xFF1877F2)),
                                        _buildSocialField('Instagram Handle', _instagramController, FontAwesomeIcons.instagram, const Color(0xFFE4405F)),
                                        const SizedBox(height: 15),
                                        _buildNumberField(_whatsappController, 'WhatsApp Number', (val) {
                                          if (val!.isNotEmpty && val.length != 10) return 'Must be 10 digits';
                                          return null;
                                        }, icon: FontAwesomeIcons.whatsapp, iconColor: const Color(0xFF25D366)),
                                      ],
                                    ),
                                    crossFadeState: _showSocialLinks ? CrossFadeState.showSecond : CrossFadeState.showFirst,
                                    duration: const Duration(milliseconds: 700),
                                    sizeCurve: Curves.easeInOutQuart, // Smooth Slide Curve
                                  ),
                                ],
                              ),
                            ),
                          ),
        
                          // --- STEP 3: CONTENT ---
                          Step(
                            state: _currentStep > 3 ? StepState.complete : StepState.indexed,
                            isActive: _currentStep >= 3,
                            title: const SizedBox.shrink(), // Hides Text Title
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
        
                          // --- STEP 4: PLANS ---
                          Step(
                            state: _currentStep == 4 ? StepState.editing : StepState.indexed,
                            isActive: _currentStep >= 4,
                            title: const SizedBox.shrink(), // Hides Text Title
                            content: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text("Choose Your Plan", style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                                const Text("Select the best plan to publish your card", style: TextStyle(color: Colors.grey)),
                                const SizedBox(height: 20),

                                // 🔥 API CHANGE: Show Loader if plans are empty
                                _apiPlans.isEmpty
                                    ? const Center(child: CircularProgressIndicator())
                                    : Column(
                                  children: _apiPlans.map((plan) {
                                    return _PlanSelectionWidget._buildPlanCard(
                                        context,
                                        plan,
                                            () => _finalSubmit(plan) // 🔥 Calls API Submit
                                    );
                                  }).toList(),
                                ),

                                // Render Plan Cards Directly
                                // ..._PlanSelectionWidget.plans.map((plan) {
                                //   return _PlanSelectionWidget._buildPlanCard(
                                //       context,
                                //       plan,
                                //           () => _finalSubmit(plan) // Pass Submit Function
                                //   );
                                // }),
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
          // 🔥 API CHANGE: Full Screen Loading Overlay
          if (_isLoading)
            Container(
              color: Colors.black54,
              child: const Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    CircularProgressIndicator(color: Colors.yellow),
                    SizedBox(height: 15),
                    Text("Creating Card & Uploading Media...", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold))
                  ],
                ),
              ),
            ),
        ],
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

// --- PLAN SELECTION WIDGET ---
class _PlanSelectionWidget {
  static List<PlanModel> get plans => [
    // --- 1. Basic Plan ---
    // PlanModel(id: '1', title: 'Basic', price: '₹149', features: ['1 Card'], primaryColor: Colors.blueGrey, icon: Icons.credit_card),
    // PlanModel(id: '2', title: 'Premium', price: '₹449', features: ['Unlimited'], primaryColor: Colors.deepPurple, icon: FontAwesomeIcons.diamond, isPopular: true),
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
        'WhatsApp Share Link',
      ],
      primaryColor: const Color(0xFF607D8B),
      icon: Icons.credit_card,
      backgroundGradient: const LinearGradient(
        colors: [Color(0xFFFFFFFF), Color(0xFFECEFF1)],
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
      ),
    ),
    // --- 2. Advance Plan ---
    PlanModel(
      id: '2',
      title: 'Advance',
      price: '₹349',
      features: [
        '3 Cards',
        '5 Photos Allowed',
        '5 Videos Allowed',
        'Custom Theme Builder',
        'Enquiry & Feedback Tool',
      ],
      primaryColor: const Color(0xFF009688),
      icon: FontAwesomeIcons.rocket,
      backgroundGradient: const LinearGradient(
        colors: [Color(0xFFE0F2F1), Color(0xFFB2DFDB)],
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
      ),
    ),
    // --- 3. Premium Plan ---
    PlanModel(
      id: '3',
      title: 'Premium',
      price: '₹449',
      features: [
        'Multiple Cards Support',
        'Unlimited Media Upload',
        'Custom Branding (Logo)',
        'Custom Theme Builder',
        'Enquiry & Feedback Tool',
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
    // --- 4. Platinum Plan ---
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
        'Accept Payments (Gateway)',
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
        'Enquiry & Feedback',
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
            child: Icon(Icons.check_circle_rounded, color: Color(0xFF4CAF50), size: 16),
          ),
          const SizedBox(width: 8.0),
          Expanded(
            child: Text(text, style: const TextStyle(fontSize: 14, color: Colors.black87, height: 1.2)),
          ),
        ],
      ),
    );
  }

  static Widget _buildPlanCard(BuildContext context, PlanModel plan, VoidCallback onSelect) {
    return Container(
      margin: const EdgeInsets.only(bottom: 20),
      decoration: BoxDecoration(
        gradient: plan.backgroundGradient ?? const LinearGradient(colors: [Colors.white, Colors.grey]),
        borderRadius: BorderRadius.circular(15),
        border: Border.all(
          color: plan.isPopular ? plan.primaryColor : Colors.grey.withOpacity(0.3),
          width: plan.isPopular ? 1.5 : 1,
        ),
        boxShadow: [
          BoxShadow(color: Colors.grey.withOpacity(0.15), spreadRadius: 1, blurRadius: 8.0, offset: const Offset(0, 1)),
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
                      decoration: const BoxDecoration(color: Colors.white, shape: BoxShape.circle),
                      child: Icon(plan.icon, size: 24, color: plan.primaryColor),
                    ),
                    const SizedBox(width: 15),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(plan.title, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.black87)),
                          const SizedBox(height: 4),
                          RichText(
                            text: TextSpan(children: [
                              TextSpan(text: plan.price, style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800, color: plan.primaryColor)),
                              if (plan.subPrice.isNotEmpty)
                                TextSpan(text: " / ${plan.subPrice}", style: const TextStyle(fontSize: 12, color: Colors.black54)),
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
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                    ),
                    child: const Text("CHOOSE PLAN", style: TextStyle(fontWeight: FontWeight.bold)),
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
                padding: const EdgeInsets.symmetric(horizontal: 8.0, vertical: 4.0),
                decoration: BoxDecoration(
                  color: plan.primaryColor,
                  borderRadius: const BorderRadius.only(topRight: Radius.circular(13), bottomLeft: Radius.circular(13)),
                ),
                child: Text(plan.badgeText!, style: const TextStyle(fontSize: 10.5, fontWeight: FontWeight.bold, color: Colors.white)),
              ),
            ),
        ],
      ),
    );
  }
}