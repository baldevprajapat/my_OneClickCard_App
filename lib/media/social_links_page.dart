import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:visiting_card/SnackbarPro/app_snackbar.dart';
import 'package:visiting_card/services/api_service.dart';

// एक मॉडल क्लास जो सोशल लिंक की जानकारी रखती है।
class SocialLink {
  final String? id;
  final String label;
  final IconData icon;
  String url;
  String originalUrl;
  final TextEditingController controller;
  final String cardId; // change

  SocialLink({
    this.id,
    required this.label,
    required this.icon,
    required this.url,
    required this.originalUrl,
    required this.controller,
    required this.cardId,
  });
}
// Enum helper
enum ContentTypes { success, failure, warning, info }

class SocialLinksPage extends StatefulWidget {
  final String? selectedCardId; // 🔴 CHANGE
  final List<dynamic>? apiLinks;
  final VoidCallback onRefresh;


  const SocialLinksPage({
    super.key,
    required this.selectedCardId, // 🔴 CHANGE
    this.apiLinks,
    required this.onRefresh,
  });

  @override
  State<SocialLinksPage> createState() => _SocialLinksPageState();
}

class _SocialLinksPageState extends State<SocialLinksPage> {
  // Manage all social links in a list)
  late List<SocialLink> socialLinks;
  List<SocialLink> _filteredLinks = []; // 🔴 CHANGE


  // new link add and control
  final newLabelController = TextEditingController();
  final newLinkController = TextEditingController();
  String? selectedNewIconLabel; // ड्रॉपडाउन के लिए चयनित लेबल
  bool _isSaving = false;


  // Available social media options for adding new links
  // adding new links in list
  final Map<String, IconData> availableIcons = {
    'YouTube'.tr(): FontAwesomeIcons.youtube,
    'Snapchat'.tr(): FontAwesomeIcons.snapchat,
    'Website'.tr(): FontAwesomeIcons.link,
    'LinkedIn'.tr(): FontAwesomeIcons.linkedin,
    'Twitter'.tr(): FontAwesomeIcons.twitter,
    'Facebook'.tr(): FontAwesomeIcons.facebook,
    'Instagram'.tr(): FontAwesomeIcons.squareInstagram,
    'Whatsapp'.tr(): FontAwesomeIcons.squareWhatsapp,
    'Telegram'.tr(): FontAwesomeIcons.telegram,
  };

  @override
  void initState() {
    super.initState();
    _initializeLinks(); // 🎉 CHANGE: Moved logic to function
  }

  @override
  void didUpdateWidget(covariant SocialLinksPage oldWidget) {
    super.didUpdateWidget(oldWidget);
    // 🎉 CHANGE: Refresh if card or API data changes
    if (oldWidget.selectedCardId != widget.selectedCardId ||
        oldWidget.apiLinks != widget.apiLinks) {
      _initializeLinks();
    }
  }

  // 🎉 CHANGE: Logic to merge Default links with API links
  void _initializeLinks() {
    String currentCardId = widget.selectedCardId ?? '';

    // 1. Create Default Empty Links
    List<SocialLink> defaults = [];

    // 2. Map API Data
    if (widget.apiLinks != null && widget.apiLinks!.isNotEmpty) {
      for (var apiItem in widget.apiLinks!) {
        String platform = apiItem['platform'] ?? '';
        String url = apiItem['url'] ?? '';
        String id = apiItem['id'].toString();

        String matchedLabel = platform;
        IconData matchedIcon = FontAwesomeIcons.link;
        // Case-insensitive check karte hain map keys ke sath
        for (var key in availableIcons.keys) {
          if (key.toLowerCase() == platform.toLowerCase()) {
            matchedLabel = key; // Sahi spelling (Jo Map main hai) use karein
            matchedIcon = availableIcons[key]!;
            break;
          }
        }

        // Check if this platform exists in defaults
        int existingIndex = defaults.indexWhere((l) => l.label.toLowerCase() == platform.toLowerCase());

        if (existingIndex != -1) {
          // Update Default Link
          defaults[existingIndex] = SocialLink(
            id: id,
            // label: defaults[existingIndex].label,
            // icon: defaults[existingIndex].icon,
            label: matchedLabel, // 😎 Updated label use karein
            icon: matchedIcon,
            url: url,
            originalUrl: url,
            controller: TextEditingController(text: url), // Set Text
            cardId: currentCardId,
          );
        } else {
          // Add New Custom Link from API (e.g., YouTube)
          IconData icon = availableIcons[platform] ?? FontAwesomeIcons.link;
          defaults.add(SocialLink(
            id: id,
            // label: platform,
            // icon: icon,
            label: matchedLabel,
            icon: matchedIcon,
            url: url,
            originalUrl: url,
            controller: TextEditingController(text: url),
            cardId: currentCardId,
          ));
        }
      }
    }

    setState(() {
      socialLinks = defaults;
      _filterLinks();
    });
  }

  // 🔴 CHANGE: filter social links by selected card
  void _filterLinks() {
    setState(() {
      _filteredLinks = socialLinks.where((link) {
        return widget.selectedCardId == null
            ? true
            : link.cardId == widget.selectedCardId;
      }).toList();
    });
  }


  @override
  void dispose() {
    // all controller are dispose
    for (var link in socialLinks) {
      link.controller.dispose();
    }
    newLabelController.dispose();
    newLinkController.dispose();
    super.dispose();
  }

  // Url launch function
  Future<void> _launchUrl(String url) async {
    Uri uri;
    try {
      uri = Uri.parse(url);
    } catch (e) {
      if (mounted) {
        AppSnackBar.show(
          context,
          message: 'Invalid URL: $url',
          type: ContentType.failure,
        );
      }
      return;
    }

    // LaunchMode.externalApplication का उपयोग करें ताकि लिंक ब्राउज़र या ऐप में खुले।
    if (!await launchUrl(uri, mode: LaunchMode.externalApplication)) {
      // अगर लिंक ओपन नहीं हो पाता है तो यूज़र को मैसेज दिखाएं।
      if (mounted) {
        AppSnackBar.show(
          context,
          message: 'Sorry link, are not open : $url',
          type: ContentType.failure,
        );
      }
    }
  }

  // ✅ Now this builds correct link based on latest user input every time
  String _getFormattedUrl(SocialLink link) {
    final input = link.controller.text.trim();

    if (input.isEmpty) return '';

    String labelLower = link.label.toLowerCase();

    if (labelLower == 'whatsapp') {
      // Agar pehle se link hai to wahi return karo
      if (input.startsWith('http') || input.contains('wa.me')) return input;
      // Agar sirf number hai, to digits nikal kar link banao
      final phone = input.replaceAll(RegExp(r'[^\d]'), '');
      return 'https://wa.me/$phone';
    }
    else if (labelLower == 'telegram') {
      // Telegram Logic Added Here
      if (input.startsWith('http') || input.contains('t.me')) return input;
      // Agar username hai (@ hatakar)
      String cleanInput = input.replaceAll('@', '').trim();
      return 'https://t.me/$cleanInput';
    }
    else if (labelLower == 'facebook') {
      if (input.startsWith('http')) return input;
      return 'https://facebook.com/$input';
    }
    else if (labelLower == 'instagram') {
      if (input.startsWith('http')) return input;
      return 'https://instagram.com/$input';
    }
    else if (labelLower == 'youtube') {
      if (input.startsWith('http')) return input;
      return 'https://youtube.com/$input';
    }
    else if (labelLower == 'twitter') {
      if (input.startsWith('http')) return input;
      return 'https://twitter.com/$input';
    }

    // Default logic for Website etc.
    if (input.startsWith('http') || input.startsWith('www')) {
      return input.startsWith('www') ? 'https://$input' : input;
    } else {
      // Check if custom platform name matches standard domains
      if (availableIcons.containsKey(link.label)) {
        return 'https://${link.label.toLowerCase()}.com/$input';
      }
      return 'https://$input';
    }
  }
  //   switch (link.label) {
  //     case 'Whatsapp':
  //       final phone = input.replaceAll(RegExp(r'[^\d]'), '');
  //       return 'https://wa.me/$phone';
  //     case 'Facebook':
  //       if (input.startsWith('http')) return input;
  //       return 'https://facebook.com/$input';
  //     case 'Instagram':
  //       if (input.startsWith('http')) return input;
  //       return 'https://instagram.com/$input';
  //     default:
  //       if (input.startsWith('http') || input.startsWith('www')) {
  //         return input;
  //       } else if (availableIcons.containsKey(link.label)) {
  //         return 'https://${link.label.toLowerCase()}.com/$input';
  //       } else {
  //         return 'https://$input';
  //       }
  //   }
  // }

  void _showProfessionalSnackBar({required String message, required ContentTypes type}) {
    // Colors based on type
    Color bgColor;
    IconData icon;

    switch (type) {
      case ContentTypes.success:
        bgColor = Colors.green.shade600;
        icon = Icons.check_circle_outline;
        break;
      case ContentTypes.failure:
        bgColor = Colors.red.shade600;
        icon = Icons.error_outline;
        break;
      case ContentTypes.warning:
        bgColor = Colors.orange.shade800;
        icon = Icons.warning_amber_rounded;
        break;
      case ContentTypes.info:
        bgColor = Colors.blueGrey;
        icon = Icons.info_outline;
        break;
    }

    ScaffoldMessenger.of(context).hideCurrentSnackBar(); // Hide previous if any
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            Icon(icon, color: Colors.white),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                message,
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w600,
                  fontSize: 14,
                ),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
        backgroundColor: bgColor,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        margin: const EdgeInsets.symmetric(horizontal: 15, vertical: 20),
        duration: const Duration(seconds: 2),
        elevation: 4,
      ),
    );
  }


  //save link button
  void _saveLinks() async {
    if (widget.selectedCardId == null) return;

    setState(() => _isSaving = true);

    int updatedCount = 0;
    int addedCount = 0;
    int errorCount = 0;

    // To track if we actually tried to save anything
    bool attemptMade = false;

    // snackbar add karna hain .........................................................
    for (var link in socialLinks) {
      String formattedUrl = _getFormattedUrl(link);

      // Skip empty URLs
      if (formattedUrl.isEmpty) continue;

      if (link.id != null) {
        // 👌 CHANGE: Check if URL actually changed
        if (formattedUrl == link.originalUrl) {
          // No change detected, skip API call
          continue;
        }

        attemptMade = true; // We are trying to save something

        final response = await ApiService.updateSocialLink(
            link.id!,
            link.label,
            formattedUrl
        );

        if (response['status'] == true) {
          updatedCount++;
          link.originalUrl = formattedUrl; // Update local state so it matches DB
        } else {
          errorCount++;
        }
      }

      // CASE 2: New Link (No ID) -> Call Add API
      else {
        attemptMade = true;

        final response = await ApiService.addSocialLink(
            widget.selectedCardId!,
            link.label,
            formattedUrl
        );

        if (response['status'] == true) {
          addedCount++;
          link.originalUrl = formattedUrl; // Update local state
        } else {
          errorCount++;
        }
      }
    }

    setState(() => _isSaving = false);

    if (!attemptMade) {
      // Check if there are valid links at all
      bool hasAnyLinks = socialLinks.any((l) => _getFormattedUrl(l).isNotEmpty);

      if (hasAnyLinks) {
        _showProfessionalSnackBar(
          message: 'Your links are already saved.'.tr(),
          type: ContentTypes.success, // or Info
        );
      } else {
        _showProfessionalSnackBar(
          message: 'Enter a link to save.'.tr(),
          type: ContentTypes.info,
        );
      }
      return;
    }

    // 2. Success Scenario
    if ((updatedCount > 0 || addedCount > 0) && errorCount == 0) {
      widget.onRefresh();

      String msg;
      int total = updatedCount + addedCount;
      if (total == 1) {
        msg = '1 link updated successfully!'.tr();
      } else {
        msg = '$total links updated successfully!'.tr();
      }

      _showProfessionalSnackBar(
        message: msg,
        type: ContentTypes.success,
      );
    }
    // 3. Mixed Scenario (Some success, some fail)
    else if ((updatedCount > 0 || addedCount > 0) && errorCount > 0) {
      widget.onRefresh();
      _showProfessionalSnackBar(
        message: 'Saved some, but $errorCount failed.'.tr(),
        type: ContentTypes.warning,
      );
    }
    // 4. Total Failure
    else if (errorCount > 0) {
      _showProfessionalSnackBar(
        message: 'Failed to save changes. Please try again.'.tr(),
        type: ContentTypes.failure,
      );
    }
  }

  // 🗑️ CHANGE: Helper to delete link
  void _deleteLink(SocialLink link) async {
    // Case 1: Link has an ID (Saved on Server)
    if (link.id != null) {
      // Call API
      final response = await ApiService.deleteItem(link.id!, 'social');

      if (response['status'] == true) {
        setState(() {
          socialLinks.removeWhere((item) => item.label == link.label);
          _filterLinks();
        });
        _showProfessionalSnackBar(message: '${link.label} link deleted.', type: ContentTypes.success);
        widget.onRefresh(); // Sync with parent
      } else {
        _showProfessionalSnackBar(message: response['message'] ?? 'Failed to delete', type: ContentTypes.failure);
      }
    }
    // Case 2: Link is Local only (Not saved yet)
    else {
      setState(() {
        link.controller.dispose();
        socialLinks.removeWhere((item) => item.label == link.label);
        _filterLinks();
      });
      _showProfessionalSnackBar(message: '${link.label} link removed locally', type: ContentTypes.info);
    }
  }

  /// सोशल मीडिया इनपुट फ़ील्ड के लिए एक रियूज़ेबल विजेट।
  Widget _buildSocialLinkField(SocialLink link) {
    final formattedUrl = _getFormattedUrl(link);
    bool hasText = link.controller.text.isNotEmpty;
// cards list for social media links
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4.0, horizontal: 2.0),
      child: Card(
        color:  Colors.grey.shade50,
        shadowColor: Colors.white,
        elevation: 3,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        // InkWell से पूरे कार्ड को टैप करने योग्य बनाएं
        child: InkWell(
          onTap: hasText ? () => _launchUrl(_getFormattedUrl(link)) : null,
          borderRadius: BorderRadius.circular(12), // कार्ड के किनारों से मेल खाता है
          child: Stack(
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 13.0, horizontal: 12.0),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    // icons and button color........
                    Container(
                      margin: const EdgeInsets.only(right: 15.0),
                      width: 50,
                      height: 50,
                      decoration: BoxDecoration(
                        color: Color(0xFFFFD700),
                        shape: BoxShape.circle,
                        boxShadow: [
                          BoxShadow(
                            color: const Color(0xFF332B2B),
                            blurRadius: 1,
                            offset: const Offset(0, 1),
                          ),
                        ],
                      ),
                      child: IconButton(
                        icon: Icon(link.icon, size: 35),
                        onPressed: hasText ? () => _launchUrl(_getFormattedUrl(link)) : null,
                      ),
                    ),

                    // text field part............
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            link.label,
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 15,
                              color: Colors.black87,
                            ),
                          ),
                          const SizedBox(height: 3),
                          Container(
                            // light backgroud and corners are rounded.........
                            padding: const EdgeInsets.symmetric(horizontal: 5),
                            decoration: BoxDecoration(
                              color: Colors.grey.shade50,
                              borderRadius: BorderRadius.circular(10),
                              border: Border.all(color: Colors.grey.shade300, width: 1.0),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.orangeAccent.withOpacity(0.25),
                                  spreadRadius: 0.2,
                                  blurRadius: 3,
                                  offset: const Offset(0, 0),
                                ),
                              ],
                            ),
                            child: TextField(
                              controller: link.controller,
                              style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
                              decoration: InputDecoration(
                                hintText: 'Enter ${link.label} link/username',
                                hintStyle: TextStyle(color: Colors.grey.shade500),
                                border: InputBorder.none, // remove default border
                                isDense: true,
                                contentPadding: const EdgeInsets.symmetric(vertical: 8),
                              ),
                              // जब टेक्स्ट फ़ील्ड में कोई बदलाव हो, तो url प्रॉपर्टी को भी अपडेट करें (वैकल्पिक)
                              onChanged: (value) {
                                setState(() {
                                  link.url = value;
                                });
                              },
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
                Positioned(
                  top: 0,
                  right: 0,
                  child: IconButton(
                    icon: const Icon(Icons.delete_forever, color: Colors.red, size: 22),
                    onPressed: () {
                      showDialog(
                          context: context,
                          builder: (ctx) => AlertDialog(
                            title: const Text("Delete Link"),
                            content: Text("Are you sure you want to Delete ${link.label}?"),
                            actions: [
                              TextButton(child: const Text("Cancel"), onPressed: () => Navigator.pop(ctx)),
                              TextButton(
                                  child: const Text("Delete", style: TextStyle(color: Colors.red)),
                                  onPressed: () {
                                    Navigator.pop(ctx);
                                    _deleteLink(link); // Call delete function
                                  }
                              ),
                            ],
                          )
                      );
                    },
                    tooltip: 'Delete ${link.label}',
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  // नया लिंक जोड़ने के लिए डायलॉग दिखाएँ
  void _showAddLinkDialog() {
    newLabelController.clear();
    newLinkController.clear();
    selectedNewIconLabel = availableIcons.keys.first; // डिफ़ॉल्ट रूप से पहला विकल्प चुनें

    showDialog(
      context: context,
      builder: (BuildContext context) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              backgroundColor: Colors.white,
              elevation: 1,
              shadowColor: Color(0xFFFFD700),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
              title: Row(
                children: [
                  Icon(Icons.playlist_add_circle, color:  Color(0xFFFFD700), size: 25,),
                  SizedBox(width: 8),
                  Text('Add New link'.tr(),
                    style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold),
                  ),
                ],
              ),
              content: SingleChildScrollView(
                child: ListBody(
                  children: <Widget>[
                    // social media list dropdown
                    Text('Select Platform:'.tr(), style: TextStyle(fontSize: 14, color: Colors.black54)),
                    const SizedBox(height: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      decoration: BoxDecoration(
                        color: Colors.grey.shade100,
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: Colors.grey.shade300, width: 1.0),
                      ),
                      child: DropdownButtonHideUnderline(
                        child: DropdownButton<String>(
                          isExpanded: true,
                          value: selectedNewIconLabel,
                          icon: const Icon(Icons.arrow_drop_down_circle_outlined, color: Colors.grey),
                          onChanged: (String? newValue) {
                            setDialogState(() {
                              selectedNewIconLabel = newValue;
                              newLabelController.text = newValue!;
                            });
                          },
                          items: availableIcons.keys.map<DropdownMenuItem<String>>((String value) {
                            return DropdownMenuItem<String>(
                              value: value,
                              child: Row(
                                children: [
                                  Icon(availableIcons[value], size: 18),
                                  const SizedBox(width: 10),
                                  Text(value),
                                ],
                              ),
                            );
                          }).toList(),
                        ),
                      ),
                    ),
                    const SizedBox(height: 15),

                    // लेबल इनपुट (अगर प्लेटफ़ॉर्म 'Website' है तो 'Website' ही रहने दें)......
                    Text('Link Lable:'.tr(), style: TextStyle(fontSize: 14, color: Colors.black54)),
                    const SizedBox(height: 8),
                    TextField(
                      controller: newLabelController,
                      enabled: selectedNewIconLabel != 'Website', // अगर Website चुना है तो लेबल एडिटेबल न हो
                      decoration: InputDecoration(
                        hintText: 'Custom Label (e.g., Blog, Shop)',
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                        isDense: true,
                        contentPadding: const EdgeInsets.all(12),
                      ),
                    ),
                    const SizedBox(height: 15),

                    // link input filds
                    Text('URL / Username / Number:'.tr(), style: TextStyle(fontSize: 14, color: Colors.black54)),
                    const SizedBox(height: 8),
                    TextField(
                      controller: newLinkController,
                      decoration: InputDecoration(
                        hintText: 'https://example.com/profile',
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                        isDense: true,
                        contentPadding: const EdgeInsets.all(12),
                      ),
                    ),
                  ],
                ),
              ),
              actions: <Widget>[
                TextButton(
                  child: Text('Cancel'.tr(), style: const TextStyle(color: Colors.grey)),
                  onPressed: () {
                    Navigator.of(context).pop();
                  },
                ),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.yellow.shade700,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                  ),
                  child: Text('Adds'.tr(), style: const TextStyle(color: Colors.black)),
                  onPressed: () {
                    _addNewLink();
                    Navigator.of(context).pop();
                  },
                ),
              ],
            );
          },
        );
      },
    );
  }

  // new inks in adding list............
  void _addNewLink() async {
    if (newLabelController.text.isEmpty || newLinkController.text.isEmpty || selectedNewIconLabel == null) {
      _showProfessionalSnackBar(message: 'Please fill all fields', type: ContentTypes.warning);
      return;
    }

    if (widget.selectedCardId == null) {
      _showProfessionalSnackBar(message: 'Please select a card first', type: ContentTypes.warning);
      return;
    }

    final newIcon = availableIcons[selectedNewIconLabel] ?? FontAwesomeIcons.link;
    final newLabel = newLabelController.text.trim();
    final newLink = newLinkController.text.trim();

    // Call API
    final response = await ApiService.addSocialLink(
        widget.selectedCardId!,
        newLabel,
        newLink
    );

    setState(() {
      socialLinks.add(
        SocialLink(
          label: newLabel,
          icon: newIcon,
          url: newLink,
          originalUrl: newLink,
          controller:
          TextEditingController(text: newLinkController.text.trim()),
          cardId: widget.selectedCardId!,
        ),
      );
      _filterLinks();
    });
    if (response['status'] == true) {
      _showProfessionalSnackBar(message: '$newLabel added successfully!', type: ContentTypes.success);
      widget.onRefresh(); // Refresh list from server
    } else {
      _showProfessionalSnackBar(message: response['message'] ?? 'Failed to add link', type: ContentTypes.failure);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        // social media links are sifted in right hand side
        title: Text(
          'Social media links'.tr(),
          style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: Colors.black87),
        ),
        backgroundColor: Colors.white,
        elevation: 1,
        actions: [
          // right hand side Add Links button..............
          Padding(
            padding: const EdgeInsets.only(right: 0.0, left: 0.0),
            child: ElevatedButton.icon(
              onPressed: _showAddLinkDialog,
              icon: const Icon(Icons.add, size: 20, color: Colors.black),
              label: Text(
                'Add Links'.tr(),
                style: TextStyle(color: Colors.black),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: Color(0xFFFFD700),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
                elevation: 1,
                padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 8),
              ),
            ),
          ),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: ListView.builder(
                padding: const EdgeInsets.only(top: 10.0, bottom: 20.0),
                itemCount:  _filteredLinks.length,
                itemBuilder:(context, index) {
                  return _buildSocialLinkField(_filteredLinks[index]);
                },
              ),
            ),

            // Save Button............
            Padding(
              padding: const EdgeInsets.all(1.0),
              child: ElevatedButton(
                onPressed: _isSaving ? null : _saveLinks, // 😎 CHANGE: Disable if saving
                style: ElevatedButton.styleFrom(
                  backgroundColor:  Color(0xFFFFD700),
                  minimumSize: const Size(double.infinity, 40), // full width
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                  elevation: 1,
                ),
                child: Text(
                  'Save Social Links'.tr(), // Save Social Links
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                    color: Colors.black,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

