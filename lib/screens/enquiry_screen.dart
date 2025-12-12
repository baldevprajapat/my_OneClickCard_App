import 'package:flutter/material.dart';

class QueryItem {
  final String name;
  final String message;
  final String time;
  final String? avatarUrl;

  QueryItem({
    required this.name,
    required this.message,
    required this.time,
    this.avatarUrl,
  });
}

final List<QueryItem> mockEnquiries = [
  QueryItem(
    name: 'Michael Chen',
    message: 'Is there a way to integrate this with third-party tools? Would love to see more integration options in the future.',
    time: 'Yesterday, 3:45 PM',
    avatarUrl: 'https://placehold.co/100x100/A0C3FF/FFFFFF?text=MC',
  ),
  QueryItem(
    name: 'James Wilson',
    message: 'The app crashes when I try to upload files larger than 10MB. Please fix this issue as soon as possible.',
    time: 'Oct 12, 9:15 AM',
    // avatarUrl: null, // उदाहरण: इमेज न होने पर
    avatarUrl: 'https://placehold.co/100x100/FFB87F/FFFFFF?text=JW',
  ),
  QueryItem(
    name: 'David Brown',
    message: 'I have a question about the pricing plans. Can someone from the sales team reach out to me?',
    time: 'Oct 10, 5:50 PM',
    avatarUrl: null, // उदाहरण: इमेज न होने पर
  ),
];

final List<QueryItem> mockFeedback = [
  QueryItem(
    name: 'Sarah Lee',
    message: 'I love the new dark mode feature! It makes using the app so much easier late at night. Great job!',
    time: 'Oct 14, 10:00 AM',
    avatarUrl: 'https://placehold.co/100x100/B87FFF/FFFFFF?text=SL',
  ),
  QueryItem(
    name: 'Tom Hanks',
    message: 'The UI is clean and intuitive. However, searching for old data is a bit slow. Optimization needed.',
    time: 'Oct 13, 2:30 PM',
    avatarUrl: null, // उदाहरण: इमेज न होने पर
  ),
];

// main screen
class EnquiryFeedbackScreen extends StatefulWidget {
  const EnquiryFeedbackScreen({super.key});

  @override
  State<EnquiryFeedbackScreen> createState() => _EnquiryFeedbackScreenState();
}

class _EnquiryFeedbackScreenState extends State<EnquiryFeedbackScreen> with SingleTickerProviderStateMixin {

  late TabController _tabController;
  String _searchQuery = ''; // सर्च टेक्स्ट को स्टोर करने के लिए

  // Enquiries/Feedback को फिल्टर करने वाला फंक्शन
  List<QueryItem> _getFilteredList(List<QueryItem> originalList) {
    if (_searchQuery.isEmpty) {
      return originalList;
    }
    final query = _searchQuery.toLowerCase();
    return originalList.where((item) {
      return item.name.toLowerCase().contains(query) ||
          item.message.toLowerCase().contains(query);
    }).toList();
  }

  @override
  void initState() {
    super.initState();
    // TabController को 2 टैब के लिए इनिशियलाइज़ (initialize) करें
    _tabController = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  // Search Bar
  Widget _buildSearchBar() {
    return Container(
      padding: const EdgeInsets.only(left: 12.0, right: 12.0, bottom: 8.0),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 0.0),
        margin: const EdgeInsets.symmetric(horizontal: 2.0),
        child: TextField(
          onChanged: (value) {
            // जब भी टेक्स्ट बदलेगा, विजेट री-बिल्ड होगा और लिस्ट फ़िल्टर होगी
            setState(() {
              _searchQuery = value;
            });
          },
          decoration: InputDecoration(
            hintText: 'Search...',
            hintStyle: TextStyle(color: Colors.grey[600]),
           // border: InputBorder.none,
            prefixIcon: Icon(Icons.search, color: Colors.grey[600]),
            // contentPadding को एडजस्ट किया गया है ताकि hint text आइकॉन के साथ संरेखित हो सके
            contentPadding: const EdgeInsets.symmetric(vertical: 12.0),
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
        ),
      ),
    );
  }

  // TabBar
  Widget _buildTabBar() {
    Widget _buildTabLabel(String title, int count) {
      return Tab(
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(title, style: const TextStyle(fontWeight: FontWeight.w600)),
            const SizedBox(width: 6.0),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 7.0, vertical: 2.0),
              decoration: BoxDecoration(
                color: Color(0xFFFFD701),
                borderRadius: BorderRadius.circular(10.0),
              ),
              child: Text(
                count.toString(),
                style: const TextStyle(color: Colors.black87, fontSize: 12, fontWeight: FontWeight.bold),
              ),
            ),
          ],
        ),
      );
    }

    return Container(
      height: 48,
      margin: const EdgeInsets.symmetric(horizontal: 8.0),
      padding: const EdgeInsets.all(3.0),
      decoration: BoxDecoration(
        color: const Color(0xFFEDEDF5),
        borderRadius: BorderRadius.circular(22.0),
      ),
      child: TabBar(
        controller: _tabController, // यहाँ TabController का उपयोग किया गया है
        // Divider को हटाने के लिए dividerColor को transparent सेट किया गया है
        dividerColor: Colors.transparent,
        indicator: BoxDecoration(
          color: Colors.white.withOpacity(0.70),
          borderRadius: BorderRadius.circular(22.0),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 3,
              spreadRadius: 0.2,
              offset: const Offset(1, 1),
            ),
          ],
        ),
        labelColor: Colors.black,
        unselectedLabelColor: Colors.grey[500], // अचयनित टैब के टेक्स्ट का रंग
        labelPadding: EdgeInsets.zero,
        tabs: [
          _buildTabLabel('Enquiries', 5),
          _buildTabLabel('Feedback', 5), // प्रतिक्रिया टैब
        ],
      ),
    );
  }

  // Enquiry/Feedback लिस्ट बनाने वाला फ़ंक्शन
  Widget _buildQueryList(List<QueryItem> items, {required bool showReplyButton}) {
    // ListView.builder TabBarView के अंदर होने के कारण, लिस्ट स्क्रॉल हो जाएगी
    final filteredItems = _getFilteredList(items); // फ़िल्टर की गई लिस्ट का उपयोग करें

    if (filteredItems.isEmpty && _searchQuery.isNotEmpty) {
      return Center(
        child: Text(
          'No results found for "$_searchQuery"',
          style: const TextStyle(color: Colors.grey),
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.only(top: 16.0),
      itemCount: filteredItems.length,
      itemBuilder: (context, index) {
        return _QueryItem(
          item: filteredItems[index],
          showReplyButton: showReplyButton, // बटन दिखाना है या नहीं
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.all(0.0),
      child: ConstrainedBox(
        constraints: const BoxConstraints(
          maxWidth: 700,
        ),
        child: Scaffold( // Scaffold का उपयोग करके AppBar और body को अलग किया गया है
          backgroundColor: const Color(0xFFF5F5F5),
          appBar: AppBar(
            automaticallyImplyLeading: false, // back button
            backgroundColor: const Color(0xFFF5F5F5),
            elevation: 0,
            title: const Text(
              'Enquiry & Feedback',
              style: TextStyle(
                color: Colors.black,
                fontWeight: FontWeight.bold,
                fontSize: 22,
              ),
            ),
            bottom: PreferredSize(
              preferredSize: const Size.fromHeight(60.0),
              child: _buildSearchBar(), //adding searchbar
            ),
          ),
          body: Column(
            children: [
              // 1. TabBar
              const SizedBox(height: 10.0),
              _buildTabBar(),
              // 2. TabBarView (Expanded ताकि यह बची हुई जगह ले ले और लिस्ट को स्क्रॉल करने दे)
              Expanded(
                child: TabBarView(
                  controller: _tabController,
                  children: [
                    // 1. Enquiries List (Send Reply बटन के साथ)
                    _buildQueryList(mockEnquiries, showReplyButton: true),
                    // 2. Feedback List (Send Reply बटन के बिना)
                    _buildQueryList(mockFeedback, showReplyButton: false),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// list cards
class _QueryItem extends StatelessWidget {
  final QueryItem item;
  final bool showReplyButton;

  const _QueryItem({
    required this.item,
    required this.showReplyButton,
  });

  // कार्ड पर टैप करने पर डिटेल डायलॉग दिखाने के लिए फंक्शन
  void _showDetailDialog(BuildContext context, QueryItem item) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          backgroundColor: Colors.white,
          title: Text(item.name, style: const TextStyle(fontWeight: FontWeight.bold)),
          content: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'Received on: ${item.time}',
                  style: TextStyle(color: Colors.grey[600], fontSize: 13),
                ),
                const Divider(),
                // पूरा मैसेज
                Text(
                  item.message,
                  style: const TextStyle(fontSize: 15, height: 1.4),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
              },
              child: const Text('Close'),
            ),
          ],
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15.0)),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final isTablet = MediaQuery.of(context).size.width > 600;

    return GestureDetector(
      onTap: () => _showDetailDialog(context, item), // टैप करने पर डिटेल दिखाएँ
      child: Container(
        margin: EdgeInsets.symmetric(
          horizontal: isTablet ? 32.0 : 16.0,
          vertical: 8.0,
        ),
        padding: const EdgeInsets.all(16.0),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20.0),
          boxShadow: [
            BoxShadow(
              color: Colors.orangeAccent.shade100,
              blurRadius: 4.5,
              spreadRadius: 0.2,
              offset: const Offset(0, 0),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header: Avatar, Name, and Time
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                CircleAvatar(
                  radius: 22.0,
                  backgroundColor: Color(0xFFFFD701), // Placeholder बैकग्राउंड
                  backgroundImage: item.avatarUrl != null
                      ? NetworkImage(item.avatarUrl!) // अगर URL है तो इमेज दिखाओ
                      : null, // अगर URL नहीं है तो कुछ नहीं दिखाओ (placeholder)
                  child: item.avatarUrl == null
                      ? Icon(Icons.person, color: Colors.black87, size: 30.0) // Placeholder आइकॉन
                      : null,
                ),
                const SizedBox(width: 12.0),
                // Name and Message
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        item.name,
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 5.0),
                      Text(
                        item.message,
                        style: const TextStyle(
                          fontSize: 12,
                          color: Colors.black87,
                        ),
                        // मैसेज को केवल 2 लाइनों तक सीमित करें
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis, // text hide & show
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 5.0),
                // Time
                Text(
                  item.time,
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.grey[500],
                  ),
                ),
              ],
            ),

            // replay button
            if (showReplyButton)
              Padding(
                padding: const EdgeInsets.only(top: 6.0, bottom: 1.0),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    ElevatedButton.icon(
                      onPressed: () {
                        // जवाब भेजने का लॉजिक यहाँ आएगा
                        debugPrint('Replying to ${item.name}');
                      },
                      icon: const Icon(
                        Icons.send,
                        size: 15,
                        color: Colors.black87,
                      ),
                      label: const Text(
                        'Send Reply', // जवाब भेजें
                        style: TextStyle(
                          color: Colors.black87,
                          fontWeight: FontWeight.bold,
                          fontSize: 13,
                        ),
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Color(0xFFFFD701),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(20.0),
                        ),
                        padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 10.0),
                        elevation: 2,
                      ),
                    ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}