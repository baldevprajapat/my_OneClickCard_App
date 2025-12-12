import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:io';
import 'package:visiting_card/media/social_links_page.dart';
import 'package:visiting_card/media/video_section.dart';


// डेटा को व्यवस्थित रखने के लिए एक छोटा सा मॉडल क्लास
class MediaItem {
  final String id;
  String title;
  final DateTime date;
  final File? imageFile; // चुनी गई इमेज फाइल को स्टोर करने के लिए

  MediaItem({required this.id, required this.title, required this.date, this.imageFile});
}

class MediaUploadsScreen extends StatefulWidget {
  const MediaUploadsScreen({super.key});

  @override
  State<MediaUploadsScreen> createState() => _MediaUploadsScreenState();
}

class _MediaUploadsScreenState extends State<MediaUploadsScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  // इमेज डेटा को मैनेज करने के लिए एक लिस्ट
  final List<MediaItem> _images = [];
  List<MediaItem> _filteredImages = []; // सर्च के लिए फिल्टर्ड लिस्ट
  final ImagePicker _picker = ImagePicker(); // ImagePicker का एक इंस्टेंस बनाएं

  // एक काउंटर ताकि नई इमेज का नाम अलग हो
  int _newImageCounter = 1;

  // सर्च कंट्रोलर
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    // स्क्रीन शुरू होने पर कुछ डमी डेटा डालें
    _loadInitialImages();
    // सर्च के लिए लिसनर जोड़ें
    _searchController.addListener(_filterImages);
  }

  void _loadInitialImages() { // डमी डेटा लोड करता है
    setState(() {
      _images.addAll([
        MediaItem(id: '1', title: 'Profile Photo', date: DateTime(2024, 1, 15)),
        MediaItem(id: '2', title: 'Office Photo', date: DateTime(2024, 1, 14)),
      ]);
      _filteredImages = List.from(_images); // शुरुआत में फिल्टर्ड लिस्ट पूरी लिस्ट के बराबर होती है
    });
  }

  void _filterImages() { // सर्च के आधार पर इमेज फिल्टर करता है
    final query = _searchController.text.toLowerCase();
    setState(() {
      _filteredImages = _images.where((item) {
        return item.title.toLowerCase().contains(query);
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
    // यह फंक्शन ग्रिड में एक नई इमेज जोड़ता है।
    final XFile? pickedFile = await _picker.pickImage(source: ImageSource.gallery);

    if (pickedFile != null) {
      final newImage = MediaItem(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        title: 'New Image $_newImageCounter',
        date: DateTime.now(),
        imageFile: File(pickedFile.path), // XFile को File में बदलें
      );
      setState(() {
        _images.insert(0, newImage); // नई इमेज को सबसे ऊपर जोड़ें
        _filterImages(); // फिल्टर को अपडेट करें
        _newImageCounter++;
      });
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('New image added!',style: TextStyle(color: Colors.green,),)),
        );
      }
    } else {
      // यूजर ने इमेज चुनना कैंसिल कर दिया
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Image selection cancelled.',style: TextStyle(color: Colors.red),),),
          );
      }
    }
  }

  void _editImage(String id) async {
    // यहाँ आप एक डायलॉग या नई स्क्रीन खोलकर इमेज का नाम बदल सकते हैं।
    final item = _images.firstWhere((img) => img.id == id);
    final TextEditingController titleController = TextEditingController(text: item.title);

    final String? newTitle = await showDialog<String>(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
          backgroundColor: Colors.white,
          elevation: 2,
          shadowColor: Colors.orangeAccent,
          title: const Text('Edit Image Title',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w600,
              color: Color(0xFFFFC533),
            ),),
          content: TextField(
            controller: titleController,
            autofocus: true,
            decoration: const InputDecoration(hintText: 'Enter new title'),
          ),
          actions: <Widget>[
            TextButton(
              child: const Text('Cancel',style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
              ),),
              onPressed: () {
                Navigator.of(context).pop(); // डायलॉग बंद करें बिना कोई बदलाव किए
              },
            ),
            TextButton(
              child: const Text('Save',style: TextStyle(
                color: Color(0xFFFFC533),
                fontSize: 16,
                fontWeight: FontWeight.w600,
              )),
              onPressed: () {
                Navigator.of(context).pop(titleController.text); // नया नाम वापस भेजें
              },
            ),
          ],
        );
      },
    );

    if (newTitle != null && newTitle.isNotEmpty && newTitle != item.title) {
      setState(() {
        item.title = newTitle;
      });
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Image title updated to "$newTitle"')),
        );
      }
    }
    // उदाहरण: _showEditDialog(item);
  }

  void _deleteImage(String id) {
    // delete a image to show popup screen
    showDialog(
      context: context,
      builder: (BuildContext ctx) {
        return AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
          backgroundColor: Colors.white,
          elevation: 2,
          shadowColor: Colors.orangeAccent,
          title: const Text('Confirm Deletion',style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.w600,
            color: Color(0xFFFFC533),
          ),),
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
              onPressed: () {
                setState(() {
                  _images.removeWhere((item) => item.id == id);
                  _filterImages(); // फिल्टर को अपडेट करें
                });
                Navigator.of(ctx).pop();
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Image deleted!', style: TextStyle(
                    color:Colors.red,
                  ))),
                );
              },
            ),
          ],
        );
      },
    );
  }

  // --- UI बिल्डर मेथड्स ---

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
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
              _buildTabBar(),
              const SizedBox(height: 15),
              Expanded(
                child: TabBarView(
                  controller: _tabController,
                  children: [
                    _buildImagesTab(), // Images Tab
                    VideoUploadsSection(), // video section
                    SocialLinksPage(),
                  ],
                ),
              ),
            ],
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
        prefixIcon: const Icon(Icons.search_rounded, color: Colors.black54, size: 25,),
        filled: true,
        fillColor: Colors.grey[200],
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Colors.black26, width: 0.8),
        ),
        focusedBorder:OutlineInputBorder(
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
          Tab(child: Row(mainAxisAlignment: MainAxisAlignment.center,
              children: [Icon(Icons.image_outlined, size: 20),
                SizedBox(width: 5),
                Text('Images'.tr(),
                  style: TextStyle(fontSize: 12,fontWeight: FontWeight.bold)),
              ])),
          Tab(child: Row(mainAxisAlignment: MainAxisAlignment.center,
              children: [Icon(Icons.videocam_outlined, size: 20),
                SizedBox(width: 5),
                Text('Videos'.tr(),
                  style: TextStyle(fontSize: 12,fontWeight: FontWeight.bold)),
              ])),
          Tab(child: Row(mainAxisAlignment: MainAxisAlignment.center,
              children: [Icon(Icons.add_link_sharp, size: 21),
                SizedBox(width: 5),
                Text('Social'.tr(),
                  style: TextStyle(fontSize: 12,fontWeight: FontWeight.bold)),
              ])),
        ],
      ),
    );
  }

  Widget _buildImagesTab() {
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
              icon: const Icon(Icons.add, size: 20, color: Colors.black,),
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
          child: GridView.builder(
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              crossAxisSpacing: 16,
              mainAxisSpacing: 16,
              childAspectRatio: 0.8,
            ),
            itemCount: _filteredImages.length, // फिल्टर्ड लिस्ट का उपयोग करें
            itemBuilder: (context, index) {
              final item = _filteredImages[index]; // फिल्टर्ड लिस्ट से आइटम लें
              return _buildImageCard(item);
            },
          ),
        ),
      ],
    );
  }

  Widget _buildImageCard(MediaItem item) {
    // डेट को 'yyyy-MM-dd' फॉर्मेट में बदलने के लिए
    String formattedDate = "${item.date.year}-${item.date.month.toString().padLeft(2, '0')}-${item.date.day.toString().padLeft(2, '0')}";

    return Card(
      color: Colors.white,
      elevation: 2.5,
      shadowColor:  Colors.orangeAccent,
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
                        if (item.imageFile != null) {
                          _showImageDialog(context, item.imageFile!);
                        }
                      },
                      child: item.imageFile != null
                          ? ClipRRect( // इमेज को कंटेनर के borderRadius के अनुसार क्लिप करें
                              borderRadius: BorderRadius.circular(8.0),
                              child: Image.file(item.imageFile!,
                                  fit: BoxFit.cover, width: double.infinity, height: double.infinity),
                            )
                          : const Center(
                        child: Icon(Icons.image_outlined, size: 50, color: Colors.grey,),
                      ),
                    )
                  ),
                  Positioned(
                    top: 4,
                    right: 4,
                    child: Row(
                      children: [
                        _buildActionButton(Icons.edit, () => _editImage(item.id)),
                        const SizedBox(width: 4),
                        _buildActionButton(Icons.delete, () => _deleteImage(item.id)),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 8),
            Text(item.title, style: const TextStyle(fontWeight: FontWeight.bold)),
            const SizedBox(height: 4),
            Text(formattedDate, style: TextStyle(color: Colors.grey[600], fontSize: 12)),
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
        child: Icon(icon, size: 18, color: icon == Icons.delete ? Colors.red : Colors.black87),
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
  void _showImageDialog(BuildContext context, File imageFile) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return Dialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
          backgroundColor: Colors.white,
          elevation: 2,
          shadowColor: Colors.orangeAccent,
          child: Stack(
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                child: Image.file(imageFile, fit: BoxFit.contain),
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
                    child: const Icon(Icons.close_rounded, color: Colors.white, size: 20),
                  ),
                ),
              ),
            ],
          )
        );
      },
    );
  }


}