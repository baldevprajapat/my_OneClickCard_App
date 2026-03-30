// // import 'package:flutter/material.dart';
// // import 'package:font_awesome_flutter/font_awesome_flutter.dart';
// // import 'package:visiting_card/cards/create_card_dialog.dart';
// //
// // class PlanSelectionDialog extends StatelessWidget {
// //   const PlanSelectionDialog({super.key, required this.onCardCreated});
// //   final Function({
// //   required String title,
// //   required String tag1,
// //   required String tag2,
// //   required bool isPremium,
// //   }) onCardCreated;
// //
// //   // plan card functionality add.............
// //   void _openCreateCardDialog(BuildContext context, String planName) {
// //     // 1. वर्तमान डायलॉग (PlanSelectionDialog) को बंद करें
// //     Navigator.of(context).pop();
// //
// //     // 2. नया डायलॉग (CreateCardDialog) खोलें और प्लान पास करें
// //     showDialog(
// //       context: context,
// //       builder: (BuildContext context) {
// //         return CreateCardDialog(
// //           selectedPlan: planName,
// //           onCardCreated: onCardCreated,
// //         );
// //       },
// //     );
// //   }
// //
// //   // फीचर लिस्ट आइटम बनाने के लिए सहायक विजेट
// //   Widget _buildFeatureItem(String text) {
// //     return Padding(
// //       padding: const EdgeInsets.symmetric(vertical: 4.0),
// //       child: Row(
// //         crossAxisAlignment: CrossAxisAlignment.start,
// //         children: [
// //           const Icon(
// //             Icons.check_circle,
// //             color: Colors.green, // चेक मार्क के लिए हरा रंग
// //             size: 18,
// //           ),
// //           const SizedBox(width: 8),
// //           Expanded(
// //             child: Text(
// //               text,
// //               style: const TextStyle(
// //                 fontSize: 14.5,
// //                 color: Colors.black87,
// //               ),
// //             ),
// //           ),
// //         ],
// //       ),
// //     );
// //   }
// //
// //   // plan card widget
// //   Widget _buildPlanCard({
// //     required BuildContext context,
// //     required String title,
// //     required String price,
// //     required bool isPopular,
// //     required IconData icon,
// //     required Color iconColor,
// //     required Color iconBackgroundColor, // New parameter for icon background
// //     required Color borderColor,
// //     required List<String> features,
// //     Color? backgroundColor,
// //     Gradient? backgroundGradient,
// //   }) {
// //     assert(backgroundColor == null || backgroundGradient == null,
// //     'Cannot provide both a color and a gradient');
// //
// //     return InkWell(
// //       onTap: () => _openCreateCardDialog(context, title),
// //       borderRadius: BorderRadius.circular(15),
// //       child: Container(
// //         margin: const EdgeInsets.only(bottom: 15),
// //         decoration: BoxDecoration(
// //           color: backgroundColor,
// //           gradient: backgroundGradient,
// //           borderRadius: BorderRadius.circular(15),
// //           border: Border.all(
// //             color: borderColor,
// //             // <<-- लॉजिक को कलर की बजाय 'isPopular' पर आधारित किया गया है
// //             width: isPopular ? 2 : 1,
// //           ),
// //           boxShadow: [
// //             BoxShadow(
// //               color: Colors.grey.withOpacity(0.2),
// //               spreadRadius: 1,
// //               blurRadius: 2,
// //               offset: const Offset(0, 2),
// //             ),
// //           ],
// //         ),
// //         child: Padding(
// //           padding: const EdgeInsets.all(15.0),
// //           child: Column(
// //             crossAxisAlignment: CrossAxisAlignment.start,
// //             children: [
// //               Row(
// //                 mainAxisAlignment: MainAxisAlignment.spaceBetween,
// //                 children: [
// //                   Expanded( // To prevent potential overflow
// //                     child: Row(
// //                       children: [
// //                         Container(
// //                           padding: const EdgeInsets.all(8),
// //                           decoration: BoxDecoration(
// //                             color: iconBackgroundColor,
// //                             borderRadius: BorderRadius.circular(8),
// //                           ),
// //                           child: Icon(icon, size: 24, color: iconColor),
// //                         ),
// //                         const SizedBox(width: 12),
// //                         Column(
// //                           crossAxisAlignment: CrossAxisAlignment.start,
// //                           children: [
// //                             Text(
// //                               title,
// //                               style: const TextStyle(
// //                                 fontSize: 18,
// //                                 fontWeight: FontWeight.bold,
// //                                 color: Colors.black87,
// //                               ),
// //                             ),
// //                             Text(
// //                               price,
// //                               style: TextStyle(
// //                                 fontSize: 15,
// //                                 fontWeight: FontWeight.w600,
// //                                 color: const Color(0xFFFFD927),
// //                               ),
// //                             ),
// //                           ],
// //                         ),
// //                       ],
// //                     ),
// //                   ),
// //                   if (isPopular)
// //                     Container(
// //                       padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
// //                       decoration: BoxDecoration(
// //                         color: const Color(0xFFFBE94B),
// //                         borderRadius: BorderRadius.circular(20),
// //                       ),
// //                       child: const Text(
// //                         'Popular',
// //                         style: TextStyle(
// //                           fontSize: 12,
// //                           fontWeight: FontWeight.bold,
// //                           color: Colors.black87,
// //                         ),
// //                       ),
// //                     ),
// //                 ],
// //               ),
// //               const SizedBox(height: 10),
// //
// //               ...features.map(_buildFeatureItem),
// //
// //             ],
// //           ),
// //         ),
// //       ),
// //     );
// //   }
// //
// //   @override
// //   Widget build(BuildContext context) {
// //     return AlertDialog(
// //       backgroundColor: const Color(0xFFF0F0F0),
// //       contentPadding: const EdgeInsets.all(0),
// //       shape: RoundedRectangleBorder(
// //         borderRadius: BorderRadius.circular(12),
// //       ),
// //       content: SingleChildScrollView(
// //         child: Container(
// //           width: MediaQuery.of(context).size.width * 0.9,
// //           padding: const EdgeInsets.fromLTRB(15, 15, 15, 15),
// //           child: Column(
// //             mainAxisSize: MainAxisSize.min,
// //             children: [
// //               Row(
// //                 mainAxisAlignment: MainAxisAlignment.spaceBetween,
// //                 children: [
// //                   const Text(
// //                     'Choose Your Plan',
// //                     style: TextStyle(
// //                       fontSize: 20,
// //                       fontWeight: FontWeight.bold,
// //                       color: Colors.black87,
// //                     ),
// //                   ),
// //                   IconButton(
// //                     icon: const Icon(Icons.close, color: Colors.black54),
// //                     onPressed: () {
// //                       Navigator.of(context).pop();
// //                     },
// //                   ),
// //                 ],
// //               ),
// //               const SizedBox(height: 5),
// //
// //               // basic plan card
// //               _buildPlanCard(
// //                 context: context,
// //                 title: 'Basic',
// //                 price: 'Free',
// //                 isPopular: false,
// //                 icon: Icons.star_border_rounded,
// //                 iconColor: Colors.grey.shade800,
// //                 iconBackgroundColor: Colors.grey.shade200,
// //                 borderColor: const Color(0xFFFDD62E),
// //                 features: const [
// //                   '1 Card only',
// //                   'Limited Media (5 images)',
// //                   'Basic Templates (3)',
// //                   'Basic Analytics',
// //                   'QR Code sharing',
// //                 ],
// //                 // basic card color
// //                 backgroundColor: Colors.white,
// //               ),
// //
// //               // premium plan card
// //               _buildPlanCard(
// //                 context: context,
// //                 title: 'Premium',
// //                 price: '₹299/month',
// //                 isPopular: true,
// //                 icon: FontAwesomeIcons.crown,
// //                 iconColor: const Color(0xFF1E1D1D),
// //                 iconBackgroundColor: const Color(0xFFFBD24B),
// //                 borderColor: const Color(0xFFF8DC6D),
// //                 features: const [
// //                   'Multiple Cards (Unlimited)',
// //                   'Unlimited Media',
// //                   'Premium Templates (15+)',
// //                   'Advanced Insights',
// //                   'Custom Branding',
// //                 ],
// //                 backgroundGradient: const LinearGradient(
// //                   colors: [
// //                     Color(0xFFFFFEFB),
// //                     Color(0xFFFBEFBA),
// //                   ],
// //                   begin: Alignment.topCenter,
// //                   end: Alignment.bottomCenter,
// //                 ),
// //               ),
// //             ],
// //           ),
// //         ),
// //       ),
// //     );
// //   }
// // }
//
// import 'package:flutter/material.dart';
// import 'package:font_awesome_flutter/font_awesome_flutter.dart';
//
// // 1. Data Model for Plans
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
// class PlanSelectionDialog extends StatelessWidget {
//   const PlanSelectionDialog({super.key, required this.onCardCreated});
//
//   final Function({
//   required String title,
//   required String tag1,
//   required String tag2,
//   required bool isPremium,
//   }) onCardCreated;
//
//   // 2. Define the Plans Data List
//   static List<PlanModel> get plans => [
//     // --- 1. Basic Plan (₹149) ---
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
//       primaryColor: const Color(0xFF607D8B), // Blue Grey
//       icon: Icons.credit_card,
//       backgroundGradient: const LinearGradient(
//         colors: [Color(0xFFFFFFFF), Color(0xFFECEFF1)],
//         begin: Alignment.topCenter,
//         end: Alignment.bottomCenter,
//       ),
//     ),
//
//     // --- 2. Advance Plan (₹349) ---
//     PlanModel(
//       title: 'Advance',
//       price: '₹349',
//       features: [
//         '3 Cards',
//         '5 Photos Allowed',
//         '5 Videos Allowed',
//         'Custom Theme Builder',
//         'Enquiry & Feedback Tool',
//       ],
//       primaryColor: const Color(0xFF009688), // Teal
//       icon: FontAwesomeIcons.rocket,
//       backgroundGradient: const LinearGradient(
//         colors: [Color(0xFFE0F2F1), Color(0xFFB2DFDB)],
//         begin: Alignment.topCenter,
//         end: Alignment.bottomCenter,
//       ),
//     ),
//
//     // --- 3. Premium Plan (₹449) ---
//     PlanModel(
//       title: 'Premium',
//       price: '₹449',
//       features: [
//         'Multiple Cards Support',
//         'Unlimited Media Upload',
//         'Custom Branding (Logo)',
//         'Custom Theme Builder',
//         'Enquiry & Feedback Tool',
//       ],
//       primaryColor: const Color(0xFF673AB7), // Deep Purple
//       icon: FontAwesomeIcons.diamond,
//       isPopular: true,
//       badgeText: 'Most Popular',
//       backgroundGradient: const LinearGradient(
//         colors: [Color(0xFFEDE7F6), Color(0xFFD1C4E9)],
//         begin: Alignment.topCenter,
//         end: Alignment.bottomCenter,
//       ),
//     ),
//
//     // --- 4. Platinum Plan (₹649) ---
//     PlanModel(
//       title: 'Platinum',
//       price: '₹649',
//       features: [
//         'Multiple Cards',
//         'Unlimited Media Upload',
//         'Custom Branding',
//         'Custom Theme Builder',
//         'Enquiry & Feedback',
//         'Accept Payments (Gateway)',
//       ],
//       primaryColor: const Color(0xFFFF6F00), // Amber/Gold
//       icon: FontAwesomeIcons.crown,
//       badgeText: 'Best Value',
//       isPopular: true,
//       backgroundGradient: const LinearGradient(
//         colors: [Color(0xFFFFF8E1), Color(0xFFFFECB3)],
//         begin: Alignment.topCenter,
//         end: Alignment.bottomCenter,
//       ),
//     ),
//
//     // --- 5. Enterprise Plan (₹799) ---
//     PlanModel(
//       title: 'Enterprise',
//       price: '₹799',
//       features: [
//         'Team Identity Cards',
//         'Multiple Team Cards',
//         'Unlimited Media Upload',
//         'Custom Branding',
//         'Custom Theme Builder',
//         'Enquiry & Feedback',
//       ],
//       primaryColor: const Color(0xFF1565C0), // Corporate Blue
//       icon: FontAwesomeIcons.building,
//       backgroundGradient: const LinearGradient(
//         colors: [Color(0xFFE3F2FD), Color(0xFFBBDEFB)],
//         begin: Alignment.topCenter,
//         end: Alignment.bottomCenter,
//       ),
//     ),
//   ];
//
//   // ✨ NEW FUNCTION: Ye naya function add kiya hai
//   // Ye plan select karte hi parent screen ko data bhejega aur card banayega
//   void _handlePlanSelection(BuildContext context, PlanModel plan) {
//     // Determine details based on plan
//     bool isPremium = plan.title != 'Basic';
//     String tag1 = plan.title;
//     String tag2 = plan.isPopular ? "Popular" : "";
//
//     // Call the parent function
//     onCardCreated(
//       title: "My Business Card (${plan.title})",
//       tag1: tag1,
//       tag2: tag2,
//       isPremium: isPremium,
//     );
//   }
//
//   // 4. Helper Widget: Feature List Item
//   Widget _buildFeatureItem(String text) {
//     return Padding(
//       padding: const EdgeInsets.symmetric(vertical: 4.0),
//       child: Row(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           const Padding(
//             padding: EdgeInsets.only(top: 2),
//             child: Icon(
//               Icons.check_circle_rounded,
//               color: Color(0xFF4CAF50), // Standard Green for check
//               size: 16,
//             ),
//           ),
//           const SizedBox(width: 8.0),
//           Expanded(
//             child: Text(
//               text,
//               style: const TextStyle(
//                 fontSize: 14,
//                 color: Colors.black87,
//                 height: 1.2,
//               ),
//             ),
//           ),
//         ],
//       ),
//     );
//   }
//
//   // 5. Main Card Widget Builder
//   Widget _buildPlanCard(BuildContext context, PlanModel plan) {
//     return Container(
//       margin: const EdgeInsets.only(bottom: 20),
//       decoration: BoxDecoration(
//         gradient: plan.backgroundGradient ??
//             LinearGradient(
//               colors: [Colors.white, Colors.grey.shade100],
//             ),
//         borderRadius: BorderRadius.circular(15),
//         border: Border.all(
//           color: plan.isPopular
//               ? plan.primaryColor
//               : Colors.grey.withOpacity(0.3),
//           width: plan.isPopular ? 1.5 : 1,
//         ),
//         boxShadow: [
//           BoxShadow(
//             color: Colors.grey.withOpacity(0.15),
//             spreadRadius: 1,
//             blurRadius: 8.0,
//             offset: const Offset(0, 1),
//           ),
//         ],
//       ),
//       child: Stack(
//         children: [
//           Padding(
//             padding: const EdgeInsets.all(15.0),
//             child: Column(
//               crossAxisAlignment: CrossAxisAlignment.start,
//               children: [
//                 // Header: Icon, Title, Price
//                 Row(
//                   crossAxisAlignment: CrossAxisAlignment.start,
//                   children: [
//                     Container(
//                       padding: const EdgeInsets.all(10),
//                       decoration: BoxDecoration(
//                         color: Colors.white,
//                         shape: BoxShape.circle,
//                         boxShadow: [
//                           BoxShadow(
//                             color: Colors.black.withOpacity(0.05),
//                             blurRadius: 5,
//                           )
//                         ],
//                       ),
//                       child:
//                       Icon(plan.icon, size: 24, color: plan.primaryColor),
//                     ),
//                     const SizedBox(width: 15),
//                     Expanded(
//                       child: Column(
//                         crossAxisAlignment: CrossAxisAlignment.start,
//                         children: [
//                           Text(
//                             plan.title,
//                             style: const TextStyle(
//                               fontSize: 18,
//                               fontWeight: FontWeight.bold,
//                               color: Colors.black87,
//                             ),
//                           ),
//                           const SizedBox(height: 4),
//                           RichText(
//                             text: TextSpan(
//                               children: [
//                                 TextSpan(
//                                   text: plan.price,
//                                   style: TextStyle(
//                                     fontSize: 20,
//                                     fontWeight: FontWeight.w800,
//                                     color: plan.primaryColor,
//                                   ),
//                                 ),
//                                 if (plan.subPrice.isNotEmpty)
//                                   TextSpan(
//                                     text: " / ${plan.subPrice}",
//                                     style: const TextStyle(
//                                       fontSize: 12,
//                                       color: Colors.black54,
//                                     ),
//                                   ),
//                               ],
//                             ),
//                           ),
//                         ],
//                       ),
//                     ),
//                   ],
//                 ),
//                 const SizedBox(height: 15),
//                 const Divider(height: 1, color: Colors.black12),
//                 const SizedBox(height: 15),
//                 // Features List
//                 ...plan.features.map(_buildFeatureItem),
//                 const SizedBox(height: 15),
//
//                 // Select Button (This is the ONLY place to click now)
//                 SizedBox(
//                   width: double.infinity,
//                   child: ElevatedButton(
//
//                     // ✨ CHANGE: Yahan par purana function hata kar naya lagaya hai
//                     onPressed: () => _handlePlanSelection(context, plan),
//
//                     style: ElevatedButton.styleFrom(
//                       backgroundColor: plan.primaryColor,
//                       foregroundColor: Colors.white,
//                       elevation: 1.5,
//                       padding: const EdgeInsets.symmetric(vertical: 1),
//                       shape: RoundedRectangleBorder(
//                         borderRadius: BorderRadius.circular(8),
//                       ),
//                     ),
//                     child: const Text(
//                       "Choose Plan",
//                       style: TextStyle(fontWeight: FontWeight.bold),
//                     ),
//                   ),
//                 )
//               ],
//             ),
//           ),
//           // Badge for Popular/Best Value
//           if (plan.isPopular && plan.badgeText != null)
//             Positioned(
//               top: 0,
//               right: 0,
//               child: Container(
//                 padding:
//                 const EdgeInsets.symmetric(horizontal: 8.0, vertical: 4.0),
//                 decoration: BoxDecoration(
//                   color: plan.primaryColor,
//                   borderRadius: const BorderRadius.only(
//                     topRight: Radius.circular(13),
//                     bottomLeft: Radius.circular(13),
//                   ),
//                 ),
//                 child: Text(
//                   plan.badgeText!,
//                   style: const TextStyle(
//                     fontSize: 10.5,
//                     fontWeight: FontWeight.bold,
//                     color: Colors.white,
//                   ),
//                 ),
//               ),
//             ),
//         ],
//       ),
//     );
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     return AlertDialog(
//       backgroundColor: const Color(0xFFF5F7FA), // Soft background
//       contentPadding: EdgeInsets.zero,
//       shape: RoundedRectangleBorder(
//         borderRadius: BorderRadius.circular(20),
//       ),
//       content: SizedBox(
//         width: MediaQuery.of(context).size.width * 0.9,
//         // Height constraint to prevent overflow on small screens
//         height: MediaQuery.of(context).size.height * 0.85,
//         child: Column(
//           children: [
//             // Header Section
//             Padding(
//               padding: const EdgeInsets.fromLTRB(20, 20, 20, 10),
//               child: Row(
//                 mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                 children: [
//                   const Column(
//                     crossAxisAlignment: CrossAxisAlignment.start,
//                     children: [
//                       Text(
//                         'Select Plan',
//                         style: TextStyle(
//                           fontSize: 22,
//                           fontWeight: FontWeight.bold,
//                           color: Colors.black87,
//                         ),
//                       ),
//                       Text(
//                         'Choose the best for you',
//                         style: TextStyle(
//                           fontSize: 13,
//                           color: Colors.black54,
//                         ),
//                       ),
//                     ],
//                   ),
//                   IconButton(
//                     icon: Container(
//                       padding: const EdgeInsets.all(4),
//                       decoration: BoxDecoration(
//                         color: Colors.grey.shade200,
//                         shape: BoxShape.circle,
//                       ),
//                       child: const Icon(Icons.close, size: 20),
//                     ),
//                     color: Colors.black54,
//                     onPressed: () => Navigator.of(context).pop(),
//                   ),
//                 ],
//               ),
//             ),
//             const Divider(),
//             // Scrollable List of Plans
//             Expanded(
//               child: ListView.builder(
//                 padding: const EdgeInsets.all(20),
//                 itemCount: plans.length,
//                 itemBuilder: (context, index) {
//                   return _buildPlanCard(context, plans[index]);
//                 },
//               ),
//             ),
//           ],
//         ),
//       ),
//     );
//   }
// }