import 'dart:io';

import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:easy_localization/easy_localization.dart';
import 'dart:ui';
import 'package:lottie/lottie.dart';
import 'package:visiting_card/insights/check_view.dart';
import 'package:visiting_card/services/api_service.dart';

// --- MODELS ---

class CardItem {
  final String id;
  final String title;
  final String lottiePath;

  CardItem({required this.id, required this.title, required this.lottiePath});

  factory CardItem.fromJson(Map<String, dynamic> json) {
    return CardItem(
      id: json['id'].toString(),
      title: json['business_name'] ?? 'Untitled Card',
      lottiePath: 'assets/icons/Talent Search.json',
    );
  }
}

class ActivityItem {
  final String type;
  final String details;
  final String time;
  final String? visitorName;
  final String? visitorPhone;

  ActivityItem({
    required this.type,
    required this.details,
    required this.time,
    this.visitorName,
    this.visitorPhone,
  });

  factory ActivityItem.fromJson(Map<String, dynamic> json) {
    return ActivityItem(
      type: json['activity_type'] ?? 'Unknown',
      details: json['details'] ?? '',
      time: json['created_at'] ?? '',
      visitorName: json['visitor_name'],
      visitorPhone: json['visitor_phone'],
    );
  }
}

class InsightMetric {
  final String title;
  final IconData icon;
  final String value;
  final Color iconColor;
  final Color iconBackgroundColor;
  final bool isRating;

  InsightMetric({
    required this.title,
    required this.icon,
    required this.value,
    required this.iconColor,
    required this.iconBackgroundColor,
    this.isRating = false,
  });
}

class BreakdownItem {
  final String title;
  final String value;
  final IconData icon;
  final Color color;

  BreakdownItem(this.title, this.value, this.icon, this.color);
}

// --- SCREEN ---

class InsightsScreen extends StatefulWidget {
  const InsightsScreen({super.key});

  @override
  State<InsightsScreen> createState() => _InsightsScreenState();
}

class _InsightsScreenState extends State<InsightsScreen> {
  // Dropdown State
  List<CardItem> _cards = [];
  CardItem? _selectedCard;
  bool _isDropdownOpen = false;
  bool _isLoadingCards = true;

  // Data State
  bool _isLoadingData = false;


  bool _hasInternet = true;
  bool _noCardsFound = false;


  List<InsightMetric> _overviewMetrics = [];
  List<BreakdownItem> _breakdownMetrics = [];
  List<ActivityItem> _recentActivities = [];

  @override
  void initState() {
    super.initState();
    _fetchCards();
  }

  Future<void> _fetchCards() async {
    setState(() {
      _isLoadingCards = true;
      _hasInternet = true;
      _noCardsFound = false;
    });

    // 🔴 FIXED: API call se pehle Real Internet Check karein
    try {
      final result = await InternetAddress.lookup('google.com');
      if (result.isNotEmpty && result[0].rawAddress.isNotEmpty) {
        // Internet Connected hai -> Ab API Call karein
        _callCardsApi();
      }
    } on SocketException catch (_) {
      // 🔴 FIXED: Internet nahi hai to yahi pakad lein
      if (!mounted) return;
      setState(() {
        _isLoadingCards = false;
        _hasInternet = false; // Ab ye No Internet Screen dikhayega
        _noCardsFound = false;
      });
    }
  }

  Future<void> _callCardsApi() async {
    try {
      final response = await ApiService.fetchUserCards();

      if (!mounted) return;

      setState(() {
        _isLoadingCards = false;

        if (response['status'] == true && response['data'] != null) {
          List<dynamic> data = response['data'];
          _cards = data.map((json) => CardItem.fromJson(json)).toList();

          if (_cards.isEmpty) {
            _noCardsFound = true;
          } else {
            _selectedCard = _cards.first;
            _fetchInsightsData();
          }
        } else {
          // Agar API fail hui lekin Internet on tha, to No Cards ya Error dikhayen
          _noCardsFound = true;
        }
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _isLoadingCards = false;
        // Agar yahan error aaya to hum maan lete hain ki data load nahi hua
        _noCardsFound = true;
      });
    }
  }


  // 2. Fetch Insights (API Call)
  Future<void> _fetchInsightsData() async {
    if (_selectedCard == null) return;

    setState(() => _isLoadingData = true);

    final response = await ApiService.fetchCardInsights(_selectedCard!.id);

    if (mounted) {
      setState(() {
        _isLoadingData = false;
        if (response['status'] == true && response['data'] != null) {
          final data = response['data'];
          final breakdown = data['breakdown'] ?? {};

          // A. Populate Overview Grid (Top 4 Metrics)
          _overviewMetrics = [
            InsightMetric(
              title: 'Total Views'.tr(),
              icon: Icons.remove_red_eye_rounded,
              value: data['views']?.toString() ?? '0',
              iconBackgroundColor: Colors.white,
              iconColor: const Color(0xFFFFD700),
            ),
            InsightMetric(
              title: 'Total Enquiries'.tr(),
              icon: FontAwesomeIcons.solidCommentDots,
              value: data['total_enquiries']?.toString() ?? '0',
              iconColor: const Color(0xFFFFD700),
              iconBackgroundColor: Colors.white,
            ),
            InsightMetric(
              title: 'Interactions'.tr(),
              icon: FontAwesomeIcons.handPointer,
              value: data['total_interactions']?.toString() ?? '0',
              iconColor: const Color(0xFFFFD701),
              iconBackgroundColor: Colors.white,
            ),
            InsightMetric(
              title: 'Avg Rating'.tr(),
              icon: Icons.star_border,
              value: data['avg_rating']?.toString() ?? '0.0',
              iconColor: const Color(0xFFFFD701),
              iconBackgroundColor: Colors.white,
              isRating: true,
            ),
          ];

          // B. Populate Interaction Breakdown
          _breakdownMetrics = [
            BreakdownItem('Phone Clicks', breakdown['phone']?.toString() ?? '0', Icons.phone, Colors.blue),
            BreakdownItem('WhatsApp', breakdown['whatsapp']?.toString() ?? '0', FontAwesomeIcons.whatsapp, Colors.green),
            BreakdownItem('Map/Directions', breakdown['maps']?.toString() ?? '0', Icons.map, Colors.orange),
            BreakdownItem('Email Clicks', breakdown['email']?.toString() ?? '0', Icons.email, Colors.redAccent),
            BreakdownItem('Card Shared', data['shares']?.toString() ?? '0', Icons.share, Colors.purple),
          ];

          // C. Populate Recent Activities
          if (data['recent_activities'] != null) {
            _recentActivities = (data['recent_activities'] as List)
                .map((json) => ActivityItem.fromJson(json))
                .toList();
          } else {
            _recentActivities = [];
          }
        }
      });
    }
  }

  // UI BUILDER METHODS
  Widget _buildCardDropdown() {
    if (_cards.isEmpty) return const SizedBox.shrink();

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 0.0, vertical: 8.0),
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
                boxShadow: [BoxShadow(color: Colors.grey.withOpacity(0.1), blurRadius: 4, offset: const Offset(0, 2))],
              ),
              child: Row(
                children: [
                  SizedBox(
                    height: 30, width: 30,
                    child: _selectedCard != null
                        ? Lottie.asset(_selectedCard!.lottiePath, repeat: true, animate: true)
                        : const Icon(Icons.credit_card),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      _selectedCard?.title ?? 'Select Card',
                      style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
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
                      height: 35, width: 35,
                      child: Lottie.asset(card.lottiePath, repeat: true, animate: true),
                    ),
                    title: Text(card.title),
                    onTap: () {
                      setState(() {
                        _selectedCard = card;
                        _isDropdownOpen = false;
                        _fetchInsightsData(); // Fetch when changed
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

  // 💕 CHANGE: Updated Card Design with Watermark and Large Numbers
  Widget _buildInsightCard(InsightMetric metric) {
    return Container(
      // Ensure the watermark doesn't bleed outside the rounded corners
      clipBehavior: Clip.hardEdge,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
        boxShadow: [
          BoxShadow(
            color: Colors.orangeAccent.withOpacity(0.30),
            spreadRadius: 0.5,
            blurRadius: 5,
            offset: const Offset(0, 0),
          ),
        ],
      ),
      child: Stack(
        children: [
          Positioned(
            right: -15,
            bottom: -15,
            child: Icon(
              metric.icon,
              size: 90.0, // Large size for watermark effect
              color: metric.iconColor.withOpacity(0.12), // Very light opacity
            ),
          ),

          // 2. Main Content
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
             // mainAxisAlignment: MainAxisAlignment.start,
              children: [
                // Top: Icon
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      padding: const EdgeInsets.all(12.0),
                      decoration: BoxDecoration(
                        color: metric.iconColor.withOpacity(0.2),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Icon(metric.icon, color: metric.iconColor, size: 30.0),
                    ),

                    // Middle: Big Value
                    const SizedBox(width: 8),

                    // Right: Value (Big Number)
                    Flexible(
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          alignment: Alignment.centerRight, // Align to Right
                          child: Text(
                            metric.value,
                            style: const TextStyle(
                              fontSize: 32.0,
                              fontWeight: FontWeight.w800,
                              color: Color(0xF22D2D2D),
                              height: 1.0,
                            ),
                          ),
                        ),
                    ),
                  ],
                ),

                const Spacer(),

                if (metric.isRating)
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        metric.title,
                        style: TextStyle(
                          fontSize: 14.0,
                          fontWeight: FontWeight.w700,
                          color: Colors.grey[600],
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 4),
                      // Stars
                      FittedBox(
                        fit: BoxFit.scaleDown,
                        alignment: Alignment.centerLeft,
                        child:  _buildRatingStars(double.tryParse(metric.value) ?? 0.0),
                      ),
                    ],
                  )
                else
                  Text(
                    metric.title,
                    style: TextStyle(
                      fontSize: 14.0,
                      fontWeight: FontWeight.w700,
                      color: Colors.grey[600],
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRatingStars(double rating) {
    final List<Widget> stars = [];
    int fullStars = rating.floor();
    bool halfStar = (rating - fullStars) >= 0.5;

    for (int i = 0; i < 5; i++) {
      if (i < fullStars) {
        stars.add(const Icon(Icons.star, color: Color(0xFFFFD700), size: 16));
      } else if (i == fullStars && halfStar) {
        stars.add(const Icon(Icons.star_half, color: Color(0xFFFFD700), size: 16));
      } else {
        stars.add(Icon(Icons.star_border, color: Colors.grey[300], size: 16));
      }
    }
    return Row(children: stars);
  }

  Widget _buildBreakdownSection() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
        boxShadow: [
          BoxShadow(
            color: Colors.orangeAccent.withOpacity(0.30),
            spreadRadius: 0.5,
            blurRadius: 5,
            offset: const Offset(0, 0),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Interactions Breakdown'.tr(), style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          const SizedBox(height: 15),
          ..._breakdownMetrics.map((item) => Padding(
            padding: const EdgeInsets.symmetric(vertical: 8.0),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(color: item.color.withOpacity(0.1), borderRadius: BorderRadius.circular(8)),
                  child: Icon(item.icon, color: item.color, size: 20),
                ),
                const SizedBox(width: 15),
                Text(item.title, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w500)),
                const Spacer(),
                Text(item.value, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
              ],
            ),
          )),
        ],
      ),
    );
  }

  Widget _buildRecentActivities() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20.0),
        border: Border.all(color: const Color(0xFFFFDB1D), width: 1.1),
        gradient: const LinearGradient(
          colors: [Color(0xFFFFFCF4), Color(0xFFFDE4BB)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          stops: [0.2, 1.0],
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Recent Activities'.tr(), style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          const Divider(height: 20),
          if (_recentActivities.isEmpty)
            const Padding(
              padding: EdgeInsets.all(20.0),
              child: Center(child: Text("No recent activity found.")),
            )
          else
            ListView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: _recentActivities.length,
              itemBuilder: (context, index) {
                final activity = _recentActivities[index];

                IconData icon = FontAwesomeIcons.bolt;
                if (activity.type.contains('whatsapp')) icon = FontAwesomeIcons.whatsapp;
                else if (activity.type.contains('phone')) icon = FontAwesomeIcons.phone;
                else if (activity.type.contains('email')) icon = Icons.email;
                else if (activity.type.contains('share')) icon = Icons.share;

                String formattedDate = activity.time;
                try {
                  DateTime dt = DateTime.parse(activity.time);
                  formattedDate = DateFormat('MMM d, h:mm a').format(dt);
                } catch (e) {
                  // Keep original
                }

                return Padding(
                  padding: const EdgeInsets.symmetric(vertical: 8.0),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Icon(icon, color: const Color(0xFFFFD701), size: 20),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              activity.visitorName != null && activity.visitorName!.isNotEmpty
                                  ? activity.visitorName!
                                  : activity.type.toUpperCase(),
                              style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 15),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              "${activity.details} • $formattedDate",
                              style: TextStyle(fontSize: 12, color: Colors.grey[700]),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Insights'.tr(), style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w600)),
        automaticallyImplyLeading: false,
        flexibleSpace: ClipRRect(
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 10, sigmaY: 20),
            child: Container(color: Colors.white.withOpacity(0.1)),
          ),
        ),
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
        elevation: 0.1,
      ),
      body: SafeArea(
        child: _isLoadingCards
        // 🔄 Loading state
            ? Center(
          child: Lottie.asset(
            'assets/icons/Loading.json',
            width: 120,
          ),
        )
            : !_hasInternet
            ? Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              StatusView(
                lottie: 'assets/icons/Animation Andras 2.json', // Ensure path is correct
                title: 'No Internet Connection',
                subtitle: 'Please check your connection and try again.',
              ),
              const SizedBox(height: 0),
              ElevatedButton(
                onPressed: _fetchCards, // 🔴 RETRY FUNCTION
                style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFFFFDB1D),
                    foregroundColor: Colors.black
                ),
                child: const Text("Try Again"),
              )
            ],
          ),
        )
            : _noCardsFound
            ? StatusView(
          lottie: 'assets/icons/Animation Andras 2.json',
          title: 'No cards available',
          subtitle: 'Create your first card to start tracking insights.',
        )
            :RefreshIndicator(
          color: const Color(0xFFFFD927),
          backgroundColor: Colors.white,
          onRefresh: () async {
            await _fetchInsightsData();
          },
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildCardDropdown(),

                if (_selectedCard != null) ...[
                  const SizedBox(height: 8.0),
                  Text(
                    'Performance Overview'.tr(),
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600, color: Colors.grey[700]),
                  ),
                  const SizedBox(height: 15),

                  if (_isLoadingData)
                    Center(child: Lottie.asset('assets/icons/Loading.json', width: 120, height: 120))
                  else if (_overviewMetrics.isEmpty)
                    const Center(child: Text("No data available for this card."))
                  else ...[
                      // A. Overview Grid
                      GridView.builder(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: MediaQuery.of(context).size.width > 600 ? 4 : 2,
                          crossAxisSpacing: 16.0,
                          mainAxisSpacing: 16.0,
                          childAspectRatio: 1.0,
                        ),
                        itemCount: _overviewMetrics.length,
                        itemBuilder: (context, index) {
                          return _buildInsightCard(_overviewMetrics[index]);
                        },
                      ),

                      const SizedBox(height: 25.0),

                      // B. Breakdown Section
                      if (_breakdownMetrics.isNotEmpty)
                        _buildBreakdownSection(),
                      const SizedBox(height: 25.0),
                      _buildRecentActivities(),
                    ],
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}