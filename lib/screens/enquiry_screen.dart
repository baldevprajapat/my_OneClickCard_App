import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:visiting_card/services/api_service.dart';
import 'package:lottie/lottie.dart'; // Dropdown animation ke liye
import 'package:easy_localization/easy_localization.dart'; // Date formatting ke liye

// 💕 CHANGE: Updated Model to handle API Data
class QueryItem {
  final String id;
  final String name;
  final String message;
  final String time;
  final String? mobile;
  final String? email;
  final String? rating; // For feedback

  QueryItem({
    required this.id,
    required this.name,
    required this.message,
    required this.time,
    this.mobile,
    this.email,
    this.rating,
  });

  // Factory for Enquiry API
  factory QueryItem.fromEnquiryJson(Map<String, dynamic> json) {
    return QueryItem(
      id: json['id'].toString(),
      name: json['name'] ?? 'Unknown',
      message: json['message'] ?? '',
      time: json['created_at'] ?? '',
      mobile: json['phone'], // API key: phone
      email: json['email'], // API key: email
    );
  }

  // Factory for Feedback API
  factory QueryItem.fromFeedbackJson(Map<String, dynamic> json) {
    return QueryItem(
      id: json['id'].toString(),
      name: json['name'] ?? 'Unknown',
      message: json['feedback'] ?? '', // API key: feedback maps to message
      time: json['created_at'] ?? '',
      rating: json['rating']?.toString(), // API key: rating
    );
  }
}

// 💕 CHANGE: Card Model for Dropdown
class CardItem {
  final String id;
  final String title;
  final String lottiePath;

  CardItem({required this.id, required this.title, required this.lottiePath});

  factory CardItem.fromJson(Map<String, dynamic> json) {
    return CardItem(
      id: json['id'].toString(),
      title: json['business_name'] ?? 'Untitled Card',
      lottiePath: 'assets/icons/Talent Search.json', // Your existing asset
    );
  }
}

class EnquiryFeedbackScreen extends StatefulWidget {
  const EnquiryFeedbackScreen({super.key});

  @override
  State<EnquiryFeedbackScreen> createState() => _EnquiryFeedbackScreenState();
}

class _EnquiryFeedbackScreenState extends State<EnquiryFeedbackScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  String _searchQuery = '';

  // 💕 CHANGE: State variables for API Data
  List<CardItem> _cards = [];
  CardItem? _selectedCard;
  bool _isDropdownOpen = false;
  bool _isLoadingCards = true;
  bool _isLoadingData = false;

  List<QueryItem> _enquiries = [];
  List<QueryItem> _feedbacks = [];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    _fetchCards(); // 💕 CHANGE: Initial Load
  }

  // 💕 CHANGE: Fetch Cards List First
  Future<void> _fetchCards() async {
    final response = await ApiService.fetchUserCards();
    if (mounted) {
      setState(() {
        _isLoadingCards = false;
        if (response['status'] == true && response['data'] != null) {
          List<dynamic> data = response['data'];
          _cards = data.map((json) => CardItem.fromJson(json)).toList();

          if (_cards.isNotEmpty) {
            _selectedCard = _cards[0];
            _fetchDataForSelectedCard(); // Auto fetch data for first card
          }
        }
      });
    }
  }

  // 💕 CHANGE: Fetch Enquiries & Feedback for current card
  Future<void> _fetchDataForSelectedCard() async {
    if (_selectedCard == null) return;

    setState(() => _isLoadingData = true);

    // Fetch both in parallel
    final enquiryRes = await ApiService.fetchEnquiries(_selectedCard!.id);
    final feedbackRes = await ApiService.fetchFeedbacks(_selectedCard!.id);

    if (mounted) {
      setState(() {
        _isLoadingData = false;

        // Parse Enquiries
        if (enquiryRes['status'] == true && enquiryRes['data'] != null) {
          _enquiries = (enquiryRes['data'] as List)
              .map((e) => QueryItem.fromEnquiryJson(e))
              .toList();
        } else {
          _enquiries = [];
        }

        // Parse Feedbacks
        if (feedbackRes['status'] == true && feedbackRes['data'] != null) {
          _feedbacks = (feedbackRes['data'] as List)
              .map((e) => QueryItem.fromFeedbackJson(e))
              .toList();
        } else {
          _feedbacks = [];
        }
      });
    }
  }

  List<QueryItem> _getFilteredList(List<QueryItem> originalList) {
    if (_searchQuery.isEmpty) return originalList;
    final query = _searchQuery.toLowerCase();
    return originalList.where((item) {
      return item.name.toLowerCase().contains(query) ||
          item.message.toLowerCase().contains(query);
    }).toList();
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  // ... (Search Bar code same as before) ...
  Widget _buildSearchBar() {
    return Container(
      padding: const EdgeInsets.only(left: 12.0, right: 12.0, bottom: 8.0),
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 2.0),
        child: TextField(
          onChanged: (value) => setState(() => _searchQuery = value),
          decoration: InputDecoration(
            hintText: 'Search...',
            hintStyle: TextStyle(color: Colors.grey[600]),
            prefixIcon: Icon(Icons.search, color: Colors.grey[600]),
            contentPadding: const EdgeInsets.symmetric(vertical: 12.0),
            filled: true,
            fillColor: Colors.grey[200],
            border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide.none),
            enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide:
                    const BorderSide(color: Colors.black26, width: 0.8)),
            focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide:
                    const BorderSide(color: Color(0xFFFFD700), width: 0.8)),
          ),
        ),
      ),
    );
  }

  // 💕 CHANGE: Card Dropdown UI (Reused logic)
  Widget _buildCardDropdown() {
    //if (_isLoadingCards) return CircularProgressIndicator(color: Color(0xFFFFD700));
    if (_cards.isEmpty) return const SizedBox.shrink();

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
      child: Column(
        children: [
          GestureDetector(
            onTap: () => setState(() => _isDropdownOpen = !_isDropdownOpen),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 250),
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.black26),
                boxShadow: [
                  BoxShadow(
                      color: Colors.grey.withOpacity(0.1),
                      blurRadius: 4,
                      offset: const Offset(0, 2))
                ],
              ),
              child: Row(
                children: [
                  SizedBox(
                    height: 30,
                    width: 30,
                    child: _selectedCard != null
                        ? Lottie.asset(_selectedCard!.lottiePath,
                            repeat: true, animate: true)
                        : const Icon(Icons.credit_card),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      _selectedCard?.title ?? 'Select Card',
                      style: const TextStyle(
                          fontSize: 14, fontWeight: FontWeight.w600),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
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
            duration: const Duration(milliseconds: 250),
            curve: Curves.easeInOut,
            child: _isDropdownOpen
                ? Container(
                    margin: const EdgeInsets.only(top: 6),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: Colors.black26),
                    ),
                    child: Column(
                      children: _cards.map((card) {
                        return ListTile(
                          leading: SizedBox(
                            height: 35,
                            width: 35,
                            child: Lottie.asset(card.lottiePath,
                                repeat: true, animate: true),
                          ),
                          title: Text(card.title),
                          onTap: () {
                            setState(() {
                              _selectedCard = card;
                              _isDropdownOpen = false;
                              _fetchDataForSelectedCard(); // Fetch data when card changes
                            });
                          },
                        );
                      }).toList(),
                    ),
                  )
                : const SizedBox(),
          ),
        ],
      ),
    );
  }

  // ... (TabBar code same) ...
  Widget _buildTabBar() {
    Widget _buildTabLabel(String title, int count) {
      return Tab(
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(title, style: const TextStyle(fontWeight: FontWeight.w600)),
            const SizedBox(width: 6.0),
            Container(
              padding:
                  const EdgeInsets.symmetric(horizontal: 7.0, vertical: 2.0),
              decoration: BoxDecoration(
                color: const Color(0xFFFFD701),
                borderRadius: BorderRadius.circular(10.0),
              ),
              child: Text(
                count.toString(),
                style: const TextStyle(
                    color: Colors.black87,
                    fontSize: 12,
                    fontWeight: FontWeight.bold),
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
        controller: _tabController,
        dividerColor: Colors.transparent,
        indicator: BoxDecoration(
          color: Colors.white.withOpacity(0.70),
          borderRadius: BorderRadius.circular(22.0),
          boxShadow: [
            BoxShadow(
                color: Colors.black.withOpacity(0.05),
                blurRadius: 3,
                spreadRadius: 0.2,
                offset: const Offset(1, 1))
          ],
        ),
        labelColor: Colors.black,
        unselectedLabelColor: Colors.grey[500],
        labelPadding: EdgeInsets.zero,
        tabs: [
          _buildTabLabel(
              'Enquiries', _enquiries.length), // 💕 CHANGE: Dynamic Count
          _buildTabLabel(
              'Feedback', _feedbacks.length), // 💕 CHANGE: Dynamic Count
        ],
      ),
    );
  }

  Widget _buildQueryList(List<QueryItem> items,
      {required bool showReplyButton}) {
    if (_selectedCard == null && !_isLoadingCards) {
      return const Center(
          child: Text("No card. Please create a card to get started"));
    }

    final filteredItems = _getFilteredList(items);

    if (filteredItems.isEmpty) {
      // 💎 CHANGE: Loader ke dauran "No Data" flash hone se rokne ke liye check add kiya
      if (_isLoadingData || _isLoadingCards) return const SizedBox();

      return Center(
        child: Text(
          _searchQuery.isNotEmpty
              ? 'No results for "$_searchQuery"'
              : 'No data available',
          style: const TextStyle(color: Colors.grey),
        ),
      );
    }

    return RefreshIndicator(
      color: const Color(0xFFFFD701),
      backgroundColor: Colors.white,
      onRefresh: _fetchDataForSelectedCard, // API Call function
      child: ListView.builder(
        padding: const EdgeInsets.only(top: 16.0),
        physics:
            const AlwaysScrollableScrollPhysics(), // Ensures scrolling even with few items
        itemCount: filteredItems.length,
        itemBuilder: (context, index) {
          return _QueryItem(
            item: filteredItems[index],
            showReplyButton: showReplyButton,
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    // 💎 CHANGE: Combined loading state check
    bool isPageLoading = _isLoadingCards || _isLoadingData;

    return Container(
      margin: const EdgeInsets.all(0.0),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 700),
        child: Scaffold(
          backgroundColor: const Color(0xFFF5F5F5),
          appBar: AppBar(
              automaticallyImplyLeading: false,
              backgroundColor: const Color(0xFFF5F5F5),
              elevation: 0,
              title: const Text(
                'Enquiry & Feedback',
                style: TextStyle(
                    color: Colors.black,
                    fontWeight: FontWeight.bold,
                    fontSize: 22),
              ),
              bottom: PreferredSize(
                preferredSize: const Size.fromHeight(50.0),
                child: _buildSearchBar(),
              ),
              //leadingWidth: 26.0,
              leading: IconButton(
                icon: const Icon(Icons.arrow_back_rounded),
                onPressed: () => Navigator.pop(context),
              ),
              titleSpacing: -5),
          body: Stack(
            children: [
              Column(
                children: [
                  // 💕 CHANGE: Added Dropdown at top
                  _buildCardDropdown(),
                  const SizedBox(height: 5.0),
                  _buildTabBar(),
                  const SizedBox(height: 5.0),
                  Expanded(
                    child: TabBarView(
                      controller: _tabController,
                      children: [
                        _buildQueryList(_enquiries,
                            showReplyButton: true), // API data
                        _buildQueryList(_feedbacks,
                            showReplyButton: false), // API data
                      ],
                    ),
                  ),
                  const SizedBox(height: 45.0),
                ],
              ),
              // 💎 CHANGE: Full Screen Loader Overlay
              if (isPageLoading)
                Container(
                  color: Colors.white.withOpacity(
                      0.8), // Thoda transparent background smooth feel ke liye
                  child: Center(
                    child: Lottie.asset(
                      'assets/icons/Loading.json',
                      width: 120,
                      height: 120,
                      repeat: true,
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _QueryItem extends StatelessWidget {
  final QueryItem item;
  final bool showReplyButton;

  const _QueryItem({
    super.key,
    required this.item,
    required this.showReplyButton,
  });

  Future<void> _makePhoneCall(String phoneNumber) async {
    final Uri launchUri = Uri(scheme: 'tel', path: phoneNumber);
    if (await canLaunchUrl(launchUri)) await launchUrl(launchUri);
  }

  // 🎉 CHANGE: Fixed Email Launch Logic
  Future<void> _sendEmail(String email, BuildContext context) async {
    final Uri emailLaunchUri = Uri(
      scheme: 'mailto',
      path: email,
      queryParameters: {
        'subject': 'Reply to Enquiry',
      },
    );

    try {
      if (await canLaunchUrl(emailLaunchUri)) {
        await launchUrl(emailLaunchUri);
      } else {
        // Fallback for some android versions or if no email app
        await launchUrl(emailLaunchUri, mode: LaunchMode.externalApplication);
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Could not open email app')),
        );
      }
    }
  }

  void _showDetailDialog(BuildContext context, QueryItem item) {
    // Format date properly if needed. Assuming API returns YYYY-MM-DD HH:MM:SS
    // You can use EasyLocalization or DateFormat here.

    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          backgroundColor: Colors.white,
          title: Text(item.name,
              style: const TextStyle(fontWeight: FontWeight.bold)),
          content: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'Received on: ${item.time}',
                  style: TextStyle(color: Colors.grey[600], fontSize: 13),
                ),
                const SizedBox(height: 10),
                if (item.mobile != null)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 5.0),
                    child: GestureDetector(
                      onTap: () => _makePhoneCall(item.mobile!),
                      child: Row(
                        children: [
                          const Icon(Icons.phone, size: 16, color: Colors.blue),
                          const SizedBox(width: 5),
                          Text(item.mobile!,
                              style: const TextStyle(
                                  color: Colors.blue,
                                  fontWeight: FontWeight.bold)),
                        ],
                      ),
                    ),
                  ),

                // Email Row
                if (item.email != null && item.email!.isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 8.0),
                    child: GestureDetector(
                      onTap: () => _sendEmail(item.email!, context),
                      child: Row(
                        children: [
                          const Icon(Icons.email, size: 16, color: Colors.blue),
                          const SizedBox(width: 5),
                          Expanded(
                            child: Text(
                              item.email!,
                              style: const TextStyle(
                                  color: Colors.blue,
                                  fontWeight: FontWeight.bold),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),

                // 💕 CHANGE: Show Rating in Dialog if available
                if (item.rating != null)
                  Padding(
                    padding: const EdgeInsets.only(top: 8.0),
                    child: Row(
                      children: [
                        const Icon(Icons.star, size: 16, color: Colors.orange),
                        const SizedBox(width: 5),
                        Text("Rating: ${item.rating}",
                            style:
                                const TextStyle(fontWeight: FontWeight.bold)),
                      ],
                    ),
                  ),
                const Divider(),
                Text(
                  item.message,
                  style: const TextStyle(fontSize: 15, height: 1.4),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Close'),
            ),
          ],
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(15.0)),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final isTablet = MediaQuery.of(context).size.width > 600;

    // 💕 CHANGE: Logic to extract First Letter for Avatar
    String avatarLetter = "?";
    if (item.name.trim().isNotEmpty) {
      avatarLetter = item.name.trim()[0].toUpperCase();
    }
    return GestureDetector(
      onTap: () => _showDetailDialog(context, item),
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
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // 💕 CHANGE: Avatar with First Letter
                CircleAvatar(
                  radius: 22.0,
                  backgroundColor: const Color(0xFFFFD701),
                  child: Text(
                    avatarLetter,
                    style: const TextStyle(
                      color: Colors.black87,
                      fontWeight: FontWeight.bold,
                      fontSize: 18,
                    ),
                  ),
                ),
                const SizedBox(width: 12.0),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                            child: Text(
                              item.name,
                              style: const TextStyle(
                                  fontWeight: FontWeight.bold, fontSize: 16),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          // 💕 CHANGE: Show Rating Star if Feedback
                          if (item.rating != null)
                            Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 6, vertical: 2),
                              decoration: BoxDecoration(
                                  color: Colors.orange[50],
                                  borderRadius: BorderRadius.circular(8)),
                              child: Row(
                                children: [
                                  const Icon(Icons.star,
                                      size: 14, color: Colors.orange),
                                  const SizedBox(width: 2),
                                  Text(item.rating!,
                                      style: const TextStyle(
                                          fontSize: 12,
                                          fontWeight: FontWeight.bold)),
                                ],
                              ),
                            ),
                        ],
                      ),
                      if (item.mobile != null)
                        Padding(
                          padding: const EdgeInsets.only(top: 6.0, bottom: 6.0),
                          child: InkWell(
                            onTap: () => _makePhoneCall(item.mobile!),
                            borderRadius: BorderRadius.circular(8.0),
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 10.0, vertical: 4.0),
                              decoration: BoxDecoration(
                                color: Colors.yellow.shade100.withOpacity(0.6),
                                borderRadius: BorderRadius.circular(8.0),
                                border: Border.all(
                                    color: Colors.orange.withOpacity(0.1)),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  const Icon(Icons.phone_in_talk,
                                      size: 14, color: Colors.green),
                                  const SizedBox(width: 6),
                                  Flexible(
                                    child: Text(
                                      item.mobile!,
                                      style: const TextStyle(
                                          fontSize: 13,
                                          color: Colors.black87,
                                          fontWeight: FontWeight.w600),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      const SizedBox(height: 2.0),
                      Text(
                        item.message,
                        style: const TextStyle(
                            fontSize: 12, color: Colors.black87),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
              ],
            ),

            // Show date at bottom right or keep in row?
            // Original code had it on right of Name. Let's keep it clean.
            // Adding date below:
            Padding(
              padding: const EdgeInsets.only(left: 56), // Align with text
              child: Text(
                // Simple formatting. You can use DateFormat from intl package for "Oct 12, 9:15 AM"
                item.time.split(' ')[0], // Shows just date part for now
                style: TextStyle(fontSize: 11, color: Colors.grey[500]),
              ),
            ),

            if (showReplyButton)
              Padding(
                padding: const EdgeInsets.only(top: 6.0, bottom: 1.0),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    ElevatedButton.icon(
                      onPressed: () {
                        if (item.email != null && item.email!.isNotEmpty) {
                          _sendEmail(item.email!, context);
                        } else {
                          ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                  content: Text('No email available')));
                        }
                      },
                      icon: const Icon(Icons.send,
                          size: 15, color: Colors.black87),
                      label: const Text('Send Reply',
                          style: TextStyle(
                              color: Colors.black87,
                              fontWeight: FontWeight.bold,
                              fontSize: 13)),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFFFFD701),
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(20.0)),
                        padding: const EdgeInsets.symmetric(
                            horizontal: 16.0, vertical: 10.0),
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
