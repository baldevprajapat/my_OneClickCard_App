import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:easy_localization/easy_localization.dart';
import 'dart:async';
import 'dart:ui';


// यह मॉडल API से प्राप्त होने वाले पूरे डेटा को दर्शाता है।
class InsightsData {
  final List<InsightMetric> metrics;
  // आप यहां अन्य API डेटा (जैसे Recent Activities List) भी जोड़ सकते हैं।

  InsightsData({required this.metrics});
}

// Data Model for an Insight Item
class InsightMetric {
  final String title;
  final IconData icon;
  final String value;
  final double changePercentage;
  final Color iconColor;
  final Color iconBackgroundColor;
  final bool isRating;

  InsightMetric({
    required this.title,
    required this.icon,
    required this.value,
    required this.changePercentage,
    required this.iconColor,
    required this.iconBackgroundColor,
    this.isRating = false,
  });
}

class InsightsScreen extends StatefulWidget {
  const InsightsScreen({super.key});

  @override
  State<InsightsScreen> createState() => _InsightsScreenState();
}

class _InsightsScreenState extends State<InsightsScreen> {

  late Future<InsightsData> _insightsFuture;

  @override
  void initState() {
    super.initState();
    _insightsFuture = _fetchData();
  }

  // 2. REAL-TIME/API FETCHING FUNCTION (replace with your actual API or Firestore logic)
  // यह फ़ंक्शन API से डेटा लाएगा।
  Future<InsightsData> _fetchData() async {
    // API Call: Simulate a network delay
    await Future.delayed(const Duration(seconds: 2));

    // जिसे आपको वास्तविक API डेटा से बदलना होगा।
    final metrics = [
      InsightMetric(
        title: 'Total Views'.tr(),
        icon: Icons.remove_red_eye_rounded,
        value: '360', // API data
        changePercentage: 12.5,
        iconBackgroundColor: Colors.white,
        iconColor: const Color(0xFFFFD700),
      ),
      InsightMetric(
        title: 'Total Shares'.tr(),
        icon: Icons.share_outlined,
        value: '80', // API data
        changePercentage: 8.3,
        iconColor: const Color(0xFFFFD700),
        iconBackgroundColor: Colors.white,
      ),
      InsightMetric(
        title: 'QR Scans'.tr(),
        icon: FontAwesomeIcons.chartBar,
        value: '150', // API data
        changePercentage: 15.2,
        iconColor: const Color(0xFFFFD701),
        iconBackgroundColor: Colors.white,
      ),
      InsightMetric(
        title: 'Avg Rating'.tr(),
        icon: Icons.star_border,
        value: '4.6', // API data
        changePercentage: 0.0,
        iconColor: const Color(0xFFFFD701),
        iconBackgroundColor: Colors.white,
        isRating: true,
      ),
    ];

    return InsightsData(metrics: metrics);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Insights1'.tr(),
          style: TextStyle(fontSize: 24, fontWeight: FontWeight.w600),
        ),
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
        child: RefreshIndicator( // Added Refresh Indicator for better UX
          onRefresh: () async {
            setState(() {
              _insightsFuture = _fetchData();
            });
          },
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Performance Overview'.tr(),
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600, color: Colors.grey[700]),
                ),
                const SizedBox(height: 15),

                // D A T A  G R I D  (using FutureBuilder for API call)
                FutureBuilder<InsightsData>(
                  future: _insightsFuture,
                  builder: (context, snapshot) {
                    if (snapshot.connectionState == ConnectionState.waiting) {
                      return SizedBox(
                        height: 200,
                        child: const Center(child: CircularProgressIndicator(color: Color(0xFFFFD701))),
                      );
                    }
                    if (snapshot.hasError) {
                      return Center(child: Text('Error loading data: ${snapshot.error}'.tr()));
                    }
                    if (!snapshot.hasData || snapshot.data!.metrics.isEmpty) {
                      return Center(child: Text('No insights data available.'.tr()));
                    }

                    final metrics = snapshot.data!.metrics;

                    return GridView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: MediaQuery.of(context).size.width > 600 ? 4 : 2,
                        crossAxisSpacing: 16.0,
                        mainAxisSpacing: 16.0,
                        childAspectRatio: 1.0,
                      ),
                      itemCount: metrics.length,
                      itemBuilder: (context, index) {
                        return _buildInsightCard(metrics[index]);
                      },
                    );
                  },
                ),

                const SizedBox(height: 25.0),

                // extra Detailed Breakdown Section
                _buildDetailedBreakdown(),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // Helper Widget for the main Insight Cards
  Widget _buildInsightCard(InsightMetric metric) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
        boxShadow: [
          BoxShadow(
            color: Colors.orangeAccent.withOpacity(0.25),
            spreadRadius: 0.5,
            blurRadius: 5,
            offset: const Offset(0, 0),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: metric.iconColor.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(metric.icon, color: metric.iconColor, size: 25,),
              ),
              // Value (Large Text)
              Text(
                metric.value,
                style: const TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.w700,
                  color: Colors.black87,
                ),
              ),
            ],
          ),

          const SizedBox(height: 20),

          // Title
          Text(
            metric.title,
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w500,
              color: Colors.grey[600],
            ),
          ),

          // Percentage Change or Rating Stars
          if (metric.isRating)
            _buildRatingStars(double.tryParse(metric.value) ?? 0.0)
          else
            Row(
              children: [
                Icon(
                  Icons.trending_up,
                  color: Colors.green[700],
                  size: 18,
                ),
                const SizedBox(width: 5),
                Text(
                  '+${metric.changePercentage.toStringAsFixed(1)}%',
                  style: TextStyle(
                    color: Colors.green[700],
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
        ],
      ),
    );
  }

  // Helper Widget for Rating Stars
  Widget _buildRatingStars(double rating) {
    final List<Widget> stars = [];
    int fullStars = rating.floor();
    bool HalfStar = (rating - fullStars) >= 0.5;

    for (int i = 0; i < 5; i++) {
      if (i < fullStars) {
        stars.add(const Icon(Icons.star, color: Color(0xFFFFD700), size: 18));
      } else if (i == fullStars && HalfStar) {
        stars.add(const Icon(Icons.star_half, color: Color(0xFFFFD700), size: 18));
      } else {
        stars.add(Icon(Icons.star_border, color: Colors.grey[300], size: 18));
      }
    }
    return Row(children: stars);
  }

  // extra Detailed Breakdown
  Widget _buildDetailedBreakdown() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20.0),
        border: Border.all(color: const Color(0xFFFFDB1D), width: 1.1),
        gradient: const LinearGradient(
          colors: [
            Color(0xFFFFFCF4),
            Color(0xFFFDE4BB),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          stops: [0.2, 1.0],
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.2),
            spreadRadius: 2,
            blurRadius: 8,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Recent Activities'.tr(),
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const Divider(height: 20),
          _buildActivityItem(
            'Shared via WhatsApp'.tr(),
            'Card shared with +91-98xxxxxx at 10:30 AM'.tr(),
            FontAwesomeIcons.whatsapp,
          ),
          _buildActivityItem(
            'QR Code Scanned'.tr(),
            'Scanned in Mumbai, India (Android 13)'.tr(),
            Icons.qr_code_scanner,
          ),
          _buildActivityItem(
            'New Rating Received'.tr(),
            'Received 5-star rating from a recent viewer.'.tr(),
            Icons.star,
          ),
        ],
      ),
    );
  }

  Widget _buildActivityItem(String title, String subtitle, IconData icon) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: const Color(0xFFFFD701), size: 24),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 15)),
                const SizedBox(height: 2),
                Text(subtitle, style: TextStyle(fontSize: 13, color: Colors.grey[600])),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
