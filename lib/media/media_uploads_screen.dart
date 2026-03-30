import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:lottie/lottie.dart';
import 'package:visiting_card/SnackbarPro/app_snackbar.dart';
import 'dart:io';
import 'package:visiting_card/media/social_links_page.dart';
import 'package:visiting_card/media/video_section.dart';
import 'package:visiting_card/services/api_service.dart';

// डेटा को व्यवस्थित रखने के लिए एक छोटा सा मॉडल क्लास
class MediaItem {
  final String id;
  final String cardId;
  String title;
  final DateTime date;
  final File? imageFile; // चुनी गई इमेज फाइल को स्टोर करने के लिए
  final String? imageUrl; // Server URL (Existing Image)

  MediaItem(
      {required this.id,
      required this.cardId,
      required this.title,
      required this.date,
      this.imageFile,
      this.imageUrl});

  // Factory to create from API JSON
  factory MediaItem.fromJson(Map<String, dynamic> json, String currentCardId) {
    return MediaItem(
      id: json['id'].toString(),
      cardId: currentCardId,
      title: json['title'] ?? 'Untitled',
      date: DateTime.parse(json['created_at']), // API date format parse karein
      imageUrl: json['image_path'], // API se URL
      imageFile: null,
    );
  }
}

// 🔴 CHANGE: Card dropdown model (ICON REMOVED)
class CardItem {
  final String id;
  final String title;
  final String subdomain;
  final String lottiePath;

  CardItem({
    required this.id,
    required this.title,
    required this.subdomain,
    required this.lottiePath,
  });
  // Factory constructor to parse JSON
  factory CardItem.fromJson(Map<String, dynamic> json) {
    return CardItem(
      id: json['id'].toString(),
      title: json['business_name'] ?? 'Untitled Card',
      subdomain: json['subdomain'] ?? '',
      lottiePath:
          'assets/icons/Talent Search.json', // Default icon for all API cards
    );
  }
}

class MediaUploadsScreen extends StatefulWidget {
  const MediaUploadsScreen({super.key});

  @override
  State<MediaUploadsScreen> createState() => _MediaUploadsScreenState();
}

class _MediaUploadsScreenState extends State<MediaUploadsScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  // 🔴 CHANGE: Cards list (JSON animation)
  List<CardItem> _cards = [];
  bool _isLoadingCards = true;
  bool _isLoadingMedia = false;
  bool _isUploading = false;

// 🔴 CHANGE: Selected card
  CardItem? _selectedCard;

// 🔴 CHANGE: Dropdown animation state
  bool _isDropdownOpen = false;

  // इमेज डेटा को मैनेज करने के लिए एक लिस्ट
  final List<MediaItem> _images = [];
  List<MediaItem> _filteredImages = []; // सर्च के लिए फिल्टर्ड लिस्ट
  final ImagePicker _picker = ImagePicker(); // ImagePicker का एक इंस्टेंस बनाएं
  List<dynamic> _apiVideos = [];
  List<dynamic> _apiSocialLinks = [];

  // एक काउंटर ताकि नई इमेज का नाम अलग हो
  int _newImageCounter = 1;

  // सर्च कंट्रोलर
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);

    _fetchCardsFromApi();
    // स्क्रीन शुरू होने पर कुछ डमी डेटा डालें
    _loadInitialImages();
    // सर्च के लिए लिसनर जोड़ें
    _searchController.addListener(_filterImages);
  }

  Future<void> _fetchCardsFromApi() async {
    setState(() {
      _isLoadingCards = true;
    });

    final response = await ApiService.fetchUserCards();

    if (mounted) {
      setState(() {
        _isLoadingCards = false;
        if (response['status'] == true && response['data'] != null) {
          List<dynamic> data = response['data'];
          _cards = data.map((json) => CardItem.fromJson(json)).toList();

          // Optional: Auto-select first card if available
          if (_cards.isNotEmpty) {
            _selectedCard = _cards[0];
            _fetchMediaForCard(_selectedCard!.id);
          }
        } else {
          AppSnackBar.show(
            context,
            message: response['message'] ?? 'Failed to load cards',
            type: ContentType.failure,
          );

        }
      });
    }
  }

  // 🔴 CHANGE: Function to fetch Media (Images) for selected card
  Future<void> _fetchMediaForCard(String cardId) async {
    setState(() {
      _isLoadingMedia = true;
      _images.clear(); // Purana data clear karein
      _filteredImages.clear();
      _apiVideos = [];
      _apiSocialLinks = [];
    });

    final response = await ApiService.fetchCardMedia(cardId);

    if (mounted) {
      setState(() {
        _isLoadingMedia = false;

        if (response['status'] == true && response['data'] != null) {
          // 1. Handle Images
          List<dynamic> imagesData = response['data']['images'] ?? [];
          _images.addAll(imagesData
              .map((json) => MediaItem.fromJson(json, cardId))
              .toList());

          _apiVideos = response['data']['videos'] ?? [];
          _apiSocialLinks = response['data']['social'] ?? [];

          _filterImages(); // Update UI
        } else {
          AppSnackBar.show(
            context,
            message: response['message'] ?? 'Failed to load media',
            type: ContentType.failure,
          );

        }
      });
    }
  }

  void _loadInitialImages() {
    // डमी डेटा लोड करता है
    setState(() {
      _images.addAll([
        // MediaItem(id: '1', title: 'Profile Photo', date: DateTime(2024, 1, 15)),
        // MediaItem(id: '2', title: 'Office Photo', date: DateTime(2024, 1, 14)),
      ]);
      _filteredImages = List.from(
          _images); // शुरुआत में फिल्टर्ड लिस्ट पूरी लिस्ट के बराबर होती है
    });
  }

  void _filterImages() {
    // सर्च के आधार पर इमेज फिल्टर करता है
    final query = _searchController.text.toLowerCase();
    setState(() {
      _filteredImages = _images.where((item) {
        final matchesSearch = item.title.toLowerCase().contains(query);

        final matchesCard =
            _selectedCard == null ? true : item.cardId == _selectedCard!.id;

        return matchesSearch && matchesCard;
      }).toList();
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    _tabController.dispose();
    super.dispose();
  }

  // फंक्शनलिटी मेथड्स

  Future<void> _addImage() async {
    // 🔴 CHANGE: Card selection check
    if (_selectedCard == null) {
      ScaffoldMessenger.of(context).hideCurrentSnackBar();
      AppSnackBar.show(
        context,
        message: 'Please select a card first',
        type: ContentType.warning,
      );

      return;
    }

    // यह फंक्शन ग्रिड में एक नई इमेज जोड़ता है।
    final XFile? pickedFile =
        await _picker.pickImage(source: ImageSource.gallery);

    if (pickedFile != null) {
      setState(() => _isUploading = true); // Show loader

      File file = File(pickedFile.path);

      // Call API
      final response =
          await ApiService.uploadMedia(file, _selectedCard!.id, 'image');

      final newImage = MediaItem(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        cardId: _selectedCard!.id, // 🔴 CHANGE
        title: '${_selectedCard!.title} Image $_newImageCounter', // 🔴 CHANGE
        date: DateTime.now(),
        imageFile: File(pickedFile.path), // XFile को File में बदलें
        imageUrl: null, // No URL yet
      );

      setState(() => _isUploading = false);
      setState(() {
        _images.insert(0, newImage); // नई इमेज को सबसे ऊपर जोड़ें
        _filterImages(); // फिल्टर को अपडेट करें
        _newImageCounter++;
        _filterImages(); // 🔴 CHANGE
      });
      if (response['status'] == true) {
        ScaffoldMessenger.of(context).hideCurrentSnackBar();
        AppSnackBar.show(
          context,
          message: 'Image uploaded successfully!',
          type: ContentType.success,
        );
        // Refresh Data from API to show new image
        _fetchMediaForCard(_selectedCard!.id);
      } else {
        AppSnackBar.show(
          context,
          message: response['message'] ?? 'Upload failed',
          type: ContentType.failure,
        );
      }
    }
  }

  void _editImage(String id) async {
    final item = _images.firstWhere((img) => img.id == id);
    final TextEditingController titleController =
        TextEditingController(text: item.title);

    final String? newTitle = await showDialog<String>(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
          backgroundColor: Colors.white,
          elevation: 2,
          shadowColor: Colors.orangeAccent,
          title: const Text(
            'Edit Image Title',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w600,
              color: Color(0xFFFFC533),
            ),
          ),
          content: TextField(
            controller: titleController,
            autofocus: true,
            decoration: const InputDecoration(hintText: 'Enter new title'),
          ),
          actions: <Widget>[
            TextButton(
              child: const Text(
                'Cancel',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                ),
              ),
              onPressed: () {
                Navigator.of(context)
                    .pop(); // डायलॉग बंद करें बिना कोई बदलाव किए
              },
            ),
            TextButton(
              child: const Text('Save',
                  style: TextStyle(
                    color: Color(0xFFFFC533),
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  )),
              onPressed: () {
                Navigator.of(context)
                    .pop(titleController.text); // नया नाम वापस भेजें
              },
            ),
          ],
        );
      },
    );

    if (newTitle != null && newTitle.isNotEmpty && newTitle != item.title) {

      //Call API
      final response = await ApiService.editMediaTitle(id, 'image', newTitle);

      if (response['status'] == true) {
        setState(() {
          item.title = newTitle;
        });
        ScaffoldMessenger.of(context).hideCurrentSnackBar();
        AppSnackBar.show(
          context,
          message: response['message'] ?? 'Title updated successfully!',
          type: ContentType.success,
        );

      } else {
        ScaffoldMessenger.of(context).hideCurrentSnackBar();
        AppSnackBar.show(
          context,
          message: response['message'] ?? 'Failed to title updated',
          type: ContentType.success,
        );

      }
    }
  }

  void _deleteImage(String id) {
    showDialog(
      context: context,
      builder: (BuildContext ctx) {
        return AlertDialog(
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
          backgroundColor: Colors.white,
          elevation: 2,
          shadowColor: Colors.orangeAccent,
          title: const Text(
            'Confirm Deletion',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w600,
              color: Color(0xFFFFC533),
            ),
          ),
          content: const Text('Are you sure you want to delete this image?'),
          actions: [
            TextButton(
              child: const Text('Cancel'),
              onPressed: () {
                Navigator.of(ctx).pop();
              },
            ),
            TextButton(
              child: const Text('Delete', style: TextStyle(color: Colors.red)),
              onPressed: () async {
                // setState(() {
                //   _images.removeWhere((item) => item.id == id);
                //   _filterImages(); // फिल्टर को अपडेट करें
                // });
                Navigator.of(ctx).pop();
                // 🗑️ CHANGE: Call API
                final response = await ApiService.deleteItem(id, 'image');

                if (response['status'] == true) {
                  setState(() {
                    _images.removeWhere((item) => item.id == id);
                    _filterImages();
                  });
                  ScaffoldMessenger.of(context).hideCurrentSnackBar();
                  AppSnackBar.show(
                    context,
                    message: 'Image deleted!',
                    type: ContentType.success,
                  );

                } else {
                  ScaffoldMessenger.of(context).hideCurrentSnackBar();
                  AppSnackBar.show(
                    context,
                    message: response['message'] ?? 'Failed to delete',
                    type: ContentType.failure,
                  );

                }
              },
            ),
          ],
        );
      },
    );
  }

  // --- UI बिल्डर मेथड्स ---
  // 🔴 CHANGE: Custom animated dropdown with Lottie
  Widget _buildCardDropdown() {
    if (_isLoadingCards) {
      return const Padding(
        padding: EdgeInsets.symmetric(vertical: 10),
        child:
            Center(child: CircularProgressIndicator(color: Color(0xFFFFD700))),
      );
    }
    // 🔴 CHANGE: Handle if no cards found from API
    if (_cards.isEmpty) {
      return Container(
        padding: const EdgeInsets.all(14.0),
        width: double.infinity,
        decoration: BoxDecoration(
          color: Colors.grey[100],
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Colors.grey.shade500),
        ),
        child: const Text(
          "No cards found. Create a card to get started.",
          style: TextStyle(color: Colors.black54, fontSize: 14),
          textAlign: TextAlign.center,
        ),
      );
    }
    return Column(
      children: [
        GestureDetector(
          onTap: () {
            setState(() {
              _isDropdownOpen = !_isDropdownOpen;
            });
          },
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 250),
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10.0),
            decoration: BoxDecoration(
              color: Colors.grey[200],
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: Colors.black26),
            ),
            child: Row(
              children: [
                SizedBox(
                  height: 35,
                  width: 35,
                  child: _selectedCard != null
                      ? Lottie.asset(
                          _selectedCard!.lottiePath,
                          repeat: true,
                          animate: true,
                        )
                      : const Icon(Icons.credit_card_rounded),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    _selectedCard?.title ?? 'Select Card',
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                const Spacer(),
                AnimatedRotation(
                  turns: _isDropdownOpen ? 0.5 : 0,
                  duration: const Duration(milliseconds: 250),
                  child: const Icon(Icons.keyboard_arrow_down),
                ),
              ],
            ),
          ),
        ),
        AnimatedSize(
          reverseDuration: Duration(milliseconds: 250),
          duration: const Duration(milliseconds: 250),
          curve: Curves.easeInOut,
          child: _isDropdownOpen
              ? Container(
                  margin: const EdgeInsets.only(top: 6),
                  padding: const EdgeInsets.all(0),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: Colors.black26),
                  ),
                  child: Column(
                    children: _cards.map((card) {
                      return ListTile(
                        leading: SizedBox(
                          height: 40,
                          width: 40,
                          child: Lottie.asset(
                            card.lottiePath,
                            repeat: false,
                            animate: true,
                          ),
                        ),
                        title: Text(card.title),
                        subtitle: Text(card.subdomain,
                            style: const TextStyle(
                                fontSize: 10, color: Colors.grey)),
                        onTap: () {
                          setState(() {
                            _selectedCard = card;
                            _isDropdownOpen = false;
                            // TODO: Call API here to fetch Images/Videos for this specific card
                            // _fetchImagesForCard(card.id);
                            _fetchMediaForCard(card.id);
                          });
                        },
                      );
                    }).toList(),
                  ),
                )
              : const SizedBox(),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: GestureDetector(
        onTap: () {
          FocusScope.of(context).unfocus();
        },
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 15.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 15),
                _buildHeader(),
                const SizedBox(height: 15),
                _buildSearchBar(),
                const SizedBox(height: 10),
                // 🔴 CHANGE: DROPDOWN (search ke niche, tab bar ke upar)
                _buildCardDropdown(),
                const SizedBox(height: 10),
                _buildTabBar(),
                const SizedBox(height: 15),
                Expanded(
                  child: TabBarView(
                    controller: _tabController,
                    children: [
                      _buildImagesTab(), // Images Tab
                      VideoUploadsSection(
                        selectedCardId: _selectedCard?.id,
                        apiVideos: _apiVideos, // Pass the list here
                        onRefresh: () {
                          if (_selectedCard != null)
                            _fetchMediaForCard(_selectedCard!.id);
                        },
                      ),
                      SocialLinksPage(
                        selectedCardId: _selectedCard?.id,
                        apiLinks: _apiSocialLinks,
                        onRefresh: () {
                          if (_selectedCard != null)
                            _fetchMediaForCard(_selectedCard!.id);
                        },
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Text(
      'Media Uploads'.tr(),
      style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
    );
  }

  Widget _buildSearchBar() {
    return TextField(
      controller: _searchController,
      decoration: InputDecoration(
        contentPadding: const EdgeInsets.symmetric(horizontal: 10),
        hintText: 'Search Media...'.tr(),
        prefixIcon: const Icon(
          Icons.search_rounded,
          color: Colors.black54,
          size: 25,
        ),
        filled: true,
        fillColor: Colors.grey[100],
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: Colors.grey.shade500, width: 0.8),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Color(0xFFFFD700), width: 0.8),
        ),
      ),
    );
  }

  Widget _buildTabBar() {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 2.5, horizontal: 2.5),
      width: 400,
      height: 45,
      decoration: BoxDecoration(
        color: Colors.grey[200],
        borderRadius: BorderRadius.circular(10),
      ),
      child: TabBar(
        dividerHeight: 0, // Divider disabled
        controller: _tabController,
        indicatorSize: TabBarIndicatorSize.tab,
        indicator: BoxDecoration(
          color: Color(0xFFFFDB1D),
          borderRadius: BorderRadius.circular(10),
          boxShadow: [
            BoxShadow(
              color: Colors.grey.withOpacity(0.5),
              spreadRadius: 0,
              blurRadius: 1,
              offset: const Offset(0, 1),
            ),
          ],
          //border: Border.all(color: Colors.amber), // boder color
        ),
        labelColor: Color(0xFF2C2A2A),
        unselectedLabelColor: Colors.grey[600],
        tabs: [
          Tab(
              child:
                  Row(mainAxisAlignment: MainAxisAlignment.center, children: [
            Icon(Icons.image_outlined, size: 20),
            SizedBox(width: 5),
            Text('Images'.tr(),
                style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
          ])),
          Tab(
              child:
                  Row(mainAxisAlignment: MainAxisAlignment.center, children: [
            Icon(Icons.videocam_outlined, size: 20),
            SizedBox(width: 5),
            Text('Videos'.tr(),
                style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
          ])),
          Tab(
              child:
                  Row(mainAxisAlignment: MainAxisAlignment.center, children: [
            Icon(Icons.add_link_sharp, size: 21),
            SizedBox(width: 5),
            Text('Social'.tr(),
                style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
          ])),
        ],
      ),
    );
  }

  Widget _buildImagesTab() {
    // 🔴 CHANGE: Show loader while fetching media
    if (_isUploading) {
      return const Center(
          child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          CircularProgressIndicator(color: Color(0xFFFFD700)),
          SizedBox(height: 10),
          Text("Uploading Image...")
        ],
      ));
    }

    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              '${'Images'.tr()} (${_filteredImages.length})', // फिल्टर्ड लिस्ट की लंबाई दिखाएं
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            ElevatedButton.icon(
              onPressed: _addImage,
              icon: const Icon(
                Icons.add,
                size: 20,
                color: Colors.black,
              ),
              label: Text('Add Image'.tr()),
              style: ElevatedButton.styleFrom(
                backgroundColor: Color(0xFFFFD700),
                foregroundColor: Colors.black,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        Expanded(
          child: _filteredImages.isEmpty
          ? Center(
          child: Text(
          "No images found. Add one!".tr(),
          textAlign: TextAlign.center,
          style: TextStyle(fontSize: 16, color: Colors.grey[600]),
          ),
          )
              :GridView.builder(
            keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
            // ✨ NEW: नीचे थोड़ी पैडिंग दी ताकि आखिरी इमेज कीबोर्ड या स्क्रीन के एकदम नीचे ना चिपके
            padding: const EdgeInsets.only(bottom: 80, top: 5),

            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              crossAxisSpacing: 16,
              mainAxisSpacing: 16,
              childAspectRatio: 0.8,
            ),
            itemCount: _filteredImages.length,
            itemBuilder: (context, index) {
              return _buildImageCard(_filteredImages[index]);
            },
          ),
        ),
      ],
    );
  }

  Widget _buildImageCard(MediaItem item) {
    // डेट को 'yyyy-MM-dd' फॉर्मेट में बदलने के लिए
    String formattedDate =
        "${item.date.year}-${item.date.month.toString().padLeft(2, '0')}-${item.date.day.toString().padLeft(2, '0')}";

    return Card(
      color: Colors.white,
      elevation: 2.5,
      shadowColor: Colors.orangeAccent,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: Color(0xFFFFD700), width: 0.8),
      ),
      child: Padding(
        padding: const EdgeInsets.all(8.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Stack(
                children: [
                  Container(
                      width: double.infinity, // कंटेनर को पूरी चौड़ाई दें
                      height: double.infinity, // कंटेनर को पूरी ऊंचाई दें
                      decoration: BoxDecoration(
                        color: Colors.grey[300],
                        borderRadius: BorderRadius.circular(8),
                      ),
                      // अगर इमेज फाइल है, तो उसे दिखाएं, नहीं तो प्लेसहोल्डर दिखाएं
                      child: GestureDetector(
                        onTap: () {
                          // 🔴 CHANGE: Handle tap for both file and url
                          if (item.imageFile != null) {
                            _showImageDialog(
                                context, FileImage(item.imageFile!));
                          } else if (item.imageUrl != null) {
                            _showImageDialog(
                                context, NetworkImage(item.imageUrl!));
                          }
                        },
                        // 🔴 CHANGE: Logic to show Network Image vs Local File
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(8.0),
                          child: item.imageFile != null
                              ? Image.file(item.imageFile!,
                                  fit: BoxFit.cover,
                                  width: double.infinity,
                                  height: double.infinity)
                              : (item.imageUrl != null
                                  ? Image.network(
                                      item.imageUrl!,
                                      fit: BoxFit.cover,
                                      width: double.infinity,
                                      height: double.infinity,
                                      errorBuilder:
                                          (context, error, stackTrace) =>
                                              const Icon(Icons.error),
                                      loadingBuilder:
                                          (context, child, loadingProgress) {
                                        if (loadingProgress == null)
                                          return child;
                                        return Center(
                                            child: CircularProgressIndicator(
                                                value: loadingProgress
                                                            .expectedTotalBytes !=
                                                        null
                                                    ? loadingProgress
                                                            .cumulativeBytesLoaded /
                                                        loadingProgress
                                                            .expectedTotalBytes!
                                                    : null));
                                      },
                                    )
                                  : const Center(
                                      child: Icon(Icons.image_outlined,
                                          size: 50, color: Colors.grey))),
                        ),
                      )),
                  Positioned(
                    top: 4,
                    right: 4,
                    child: Row(
                      children: [
                        _buildActionButton(
                            Icons.edit, () => _editImage(item.id)),
                        const SizedBox(width: 4),
                        _buildActionButton(
                            Icons.delete, () => _deleteImage(item.id)),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 8),
            Text(item.title,
                style: const TextStyle(fontWeight: FontWeight.bold)),
            const SizedBox(height: 4),
            Text(formattedDate,
                style: TextStyle(color: Colors.grey[600], fontSize: 12)),
          ],
        ),
      ),
    );
  }

  Widget _buildActionButton(IconData icon, VoidCallback onPressed) {
    return InkWell(
      onTap: onPressed,
      child: Container(
        padding: const EdgeInsets.all(4),
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.8),
          shape: BoxShape.circle,
        ),
        child: Icon(icon,
            size: 18,
            color: icon == Icons.delete ? Colors.red : Colors.black87),
      ),
    );
  }

  // Videos और Social टैब के लिए प्लेसहोल्डर
  Widget _buildPlaceholderTab(String title) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.construction, size: 60, color: Colors.grey[400]),
          const SizedBox(height: 16),
          Text(
            '$title section is under development',
            style: TextStyle(fontSize: 18, color: Colors.grey[600]),
          ),
        ],
      ),
    );
  }

  void _showImageDialog(BuildContext context, ImageProvider imageProvider) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return Dialog(
            shape:
                RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
            backgroundColor: Colors.white,
            elevation: 2,
            shadowColor: Colors.orangeAccent,
            child: Stack(
              children: [
                Container(
                  padding: const EdgeInsets.all(12),
                  child: Image(image: imageProvider, fit: BoxFit.contain),
                ),
                Positioned(
                  top: 5,
                  right: 5,
                  child: GestureDetector(
                    onTap: () {
                      Navigator.of(context).pop(); // Dialog ko band karein
                    },
                    child: Container(
                      padding: const EdgeInsets.all(5),
                      decoration: BoxDecoration(
                        color: Color(0xFFFF4949),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(Icons.close_rounded,
                          color: Colors.white, size: 20),
                    ),
                  ),
                ),
              ],
            ));
      },
    );
  }
}
