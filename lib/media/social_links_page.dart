import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';

// एक मॉडल क्लास जो सोशल लिंक की जानकारी रखती है।
class SocialLink {
  final String label;
  final IconData icon;
  String url;
  final TextEditingController controller;

  SocialLink({
    required this.label,
    required this.icon,
    required this.url,
    required this.controller,
  });
}

// this page are open social media links and use in input
// functionality
class SocialLinksPage extends StatefulWidget {
  const SocialLinksPage({super.key});

  @override
  State<SocialLinksPage> createState() => _SocialLinksPageState();
}

class _SocialLinksPageState extends State<SocialLinksPage> {
  // Manage all social links in a list)
  late List<SocialLink> socialLinks;

  // new link add and control
  final newLabelController = TextEditingController();
  final newLinkController = TextEditingController();
  String? selectedNewIconLabel; // ड्रॉपडाउन के लिए चयनित लेबल

  // Available social media options for adding new links
  // adding new links in list
  final Map<String, IconData> availableIcons = {
    'YouTube'.tr(): FontAwesomeIcons.youtube,
    'Snapchat'.tr(): FontAwesomeIcons.snapchat,
    'Pinterest'.tr(): FontAwesomeIcons.pinterest,
    'Website'.tr(): FontAwesomeIcons.link,
    'LinkedIn'.tr(): FontAwesomeIcons.linkedin,
    'Twitter'.tr(): FontAwesomeIcons.twitter,
  };

  @override
  void initState() {
    super.initState();
    // default link intialization
    socialLinks = [
      SocialLink(
        label: 'Facebook'.tr(),
        icon: FontAwesomeIcons.facebook,
        url: '',
        controller:  TextEditingController(),
      ),
      SocialLink(
        label: 'Instagram'.tr(),
        icon: FontAwesomeIcons.squareInstagram,
        url: '',
        controller:  TextEditingController(),
      ),
      SocialLink(
        label: 'Whatsapp'.tr(),
        icon: FontAwesomeIcons.squareWhatsapp,
        url: '',
        controller:  TextEditingController(),
      ),
      SocialLink(
        label: 'Telegram'.tr(),
        icon: FontAwesomeIcons.telegram,
        url: '',
        controller:  TextEditingController(),
      ),
    ];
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
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Invalid URL: $url')),
        );
      }
      return;
    }

    // LaunchMode.externalApplication का उपयोग करें ताकि लिंक ब्राउज़र या ऐप में खुले।
    if (!await launchUrl(uri, mode: LaunchMode.externalApplication)) {
      // अगर लिंक ओपन नहीं हो पाता है तो यूज़र को मैसेज दिखाएं।
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Sorry link, are not open : $url')),
        );
      }
    }
  }

  // ✅ Now this builds correct link based on latest user input every time
  String _getFormattedUrl(SocialLink link) {
    final input = link.controller.text.trim();

    if (input.isEmpty) return '';

    switch (link.label) {
      case 'Whatsapp':
        final phone = input.replaceAll(RegExp(r'[^\d]'), '');
        return 'https://wa.me/$phone';
      case 'Telegram':
        final username = input.startsWith('@') ? input.substring(1) : input;
        return 'https://t.me/$username';
      case 'Facebook':
        if (input.startsWith('http')) return input;
        return 'https://facebook.com/$input';
      case 'Instagram':
        if (input.startsWith('http')) return input;
        return 'https://instagram.com/$input';
      default:
        if (input.startsWith('http') || input.startsWith('www')) {
          return input;
        } else if (availableIcons.containsKey(link.label)) {
          return 'https://${link.label.toLowerCase()}.com/$input';
        } else {
          return 'https://$input';
        }
    }
  }

  // links save function............
  void _saveLinks() {
    for (var link in socialLinks) {
      link.url = _getFormattedUrl(link);
      debugPrint('Saved ${link.label}: ${link.url}');
    }

    // snackbar..............
    ScaffoldMessenger.of(context).showSnackBar(
       SnackBar(
         content: Row(
           children: [
             Icon(Icons.check_circle_outline_rounded, color: Colors.green),
             SizedBox(width: 8),
             Text("links are saved!".tr(),
                 style: TextStyle(
                   color: Colors.green,
                   fontSize: 16,
                   fontWeight: FontWeight.w600,
                 )),
           ],
         ),
        backgroundColor:  Color(0x3FFFD700),
        elevation: 0,
        behavior: SnackBarBehavior.floating,
        //margin: const EdgeInsets.all(16),
         margin: const EdgeInsets.symmetric(horizontal: 15, vertical: 70),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(10),
        ),
         duration: const Duration(seconds: 1),
       ),
    );
  }

  /// सोशल मीडिया इनपुट फ़ील्ड के लिए एक रियूज़ेबल विजेट।
  Widget _buildSocialLinkField(SocialLink link) {
    final formattedUrl = _getFormattedUrl(link);

    // // WhatsApp और Telegram के लिए डीप लिंक लॉजिक
    // if (link.label == 'Whatsapp') {
    //   // फ़ोन नंबर से केवल अंक निकालें और wa.me लिंक बनाएं
    //   String phoneNumber = link.controller.text.replaceAll(RegExp(r'[^\d]'), '');
    //   fullLink = 'https://wa.me/$phoneNumber';
    // } else if (link.label == 'Telegram') {
    //   // यूज़रनेम से @ हटाकर t.me लिंक बनाएं
    //   String username = link.controller.text.startsWith('@') ? link.controller.text.substring(1) : link.controller.text;
    //   fullLink = 'https://t.me/$username';
    // } else if (link.label == 'Facebook' && !link.controller.text.startsWith('http')) {
    //   // अगर यूज़रनेम डाला है तो उसे लिंक में बदलें
    //   fullLink = 'https://facebook.com/${link.controller.text}';
    // }
    // // अन्य सोशल मीडिया के लिए, अगर http से शुरू नहीं होता है तो उसे प्रीपेंड करें
    // else if (!link.controller.text.startsWith('http') &&
    //     !link.controller.text.startsWith('www.') &&
    //     link.label != 'Whatsapp' && // WhatsApp पहले से हैंडल है
    //     link.label != 'Telegram') { // Telegram पहले से हैंडल है
    //   // यह अनुमान लगाता है कि यह एक डोमेन या यूज़रनेम हो सकता है
    //   // आप इसे और विशिष्ट बना सकते हैं यदि आवश्यक हो
    //   if (availableIcons.containsKey(link.label) && link.label != 'Website') {
    //     fullLink = 'https://${link.label.toLowerCase()}.com/${link.controller.text}';
    //   }
    // }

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
          onTap: formattedUrl.isNotEmpty
              ? () => _launchUrl(formattedUrl)
              : null,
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
                        onPressed: formattedUrl.isNotEmpty
                            ? () => _launchUrl(formattedUrl)
                            : null,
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
                // remove button only new links allows
              if (!['Facebook', 'Instagram', 'Whatsapp', 'Telegram'].contains(link.label))
                Positioned(
                  top: 0,
                  right: 0,
                  child: IconButton(
                    icon: const Icon(Icons.delete_forever, color: Colors.red, size: 22),
                    onPressed: () {
                      setState(() {
                        link.controller.dispose();
                        socialLinks.removeWhere((item) => item.label == link.label);
                      });
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text('${link.label} link are removed')),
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
                  child: Text('Cancel'.tr(), style: TextStyle(color: Colors.grey)),
                  onPressed: () {
                    Navigator.of(context).pop();
                  },
                ),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.yellow.shade700,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                  ),
                  child: Text('Adds'.tr(), style: TextStyle(color: Colors.black)),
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
  void _addNewLink() {
    if (newLabelController.text.isEmpty || newLinkController.text.isEmpty || selectedNewIconLabel == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please fill all fields')),
      );
      return;
    }

    final newIcon = availableIcons[selectedNewIconLabel] ?? FontAwesomeIcons.link;
    final newLabel = newLabelController.text.trim();
    final newLink = newLinkController.text.trim();

    setState(() {
      socialLinks.add(
        SocialLink(
          label: newLabel,
          icon: newIcon,
          url: newLink,
          controller: TextEditingController(text: newLink),
        ),
      );
    });

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('$newLabel link added')),
    );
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
                itemCount: socialLinks.length,
                itemBuilder: (context, index) {
                  return _buildSocialLinkField(socialLinks[index]);
                },
              ),
            ),

            // Save Button............
            Padding(
              padding: const EdgeInsets.all(1.0),
              child: ElevatedButton(
                onPressed: _saveLinks,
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
