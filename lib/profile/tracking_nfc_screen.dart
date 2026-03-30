import 'package:flutter/material.dart';
import 'package:lottie/lottie.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:visiting_card/services/api_service.dart';

class NfcTrackingScreen extends StatefulWidget {
  final String cardId;   // Needed for API
  final String cardName; // Display Name

  const NfcTrackingScreen({
    super.key,
    required this.cardId,
    required this.cardName,
  });

  @override
  State<NfcTrackingScreen> createState() => _NfcTrackingScreenState();
}

class _NfcTrackingScreenState extends State<NfcTrackingScreen> {
  bool _isLoading = true;
  Map<String, dynamic>? _orderData;
  String _errorMessage = '';

  @override
  void initState() {
    super.initState();
    _fetchOrderDetails();
  }

  // 🔥 FETCH DATA FROM API
  Future<void> _fetchOrderDetails() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    String? token = prefs.getString('auth_token');

    if (token != null) {
      final response = await ApiService.getNfcStatus(token, widget.cardId);

      if (mounted) {
        setState(() {
          _isLoading = false;
          if (response['status'] == true && response['has_ordered'] == true) {
            _orderData = response['data'];
          } else {
            _errorMessage = response['message'] ?? "No active order found.";
          }
        });
      }
    } else {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: const Text("Order Status", style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold)),
        backgroundColor: Colors.white,
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.black),
      ),
      body: _isLoading
          ? Center(child: Lottie.asset('assets/icons/Loading.json', width: 150))
          : _orderData == null
          ? _buildErrorView()
          : _buildTrackingContent(),
    );
  }

  Widget _buildErrorView() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.error_outline, size: 60, color: Colors.grey),
          SizedBox(height: 10),
          Text(_errorMessage, style: TextStyle(color: Colors.grey)),
        ],
      ),
    );
  }

  Widget _buildTrackingContent() {
    // Extract Data from API
    String status = _orderData!['delivery_status'] ?? 'processing';
    String orderId = _orderData!['order_id'] ?? 'N/A';
    String date = _orderData!['order_date'] ?? '';
    String address = _orderData!['shipping_address'] ?? '';
    double amount = double.tryParse(_orderData!['amount'].toString()) ?? 0.0;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        children: [
          // 1. Top Order Summary Card
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: const Color(0xFFF9F9F9),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: Colors.grey.shade200),
            ),
            child: Column(
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(color: Colors.green.withOpacity(0.1), shape: BoxShape.circle),
                      child: const Icon(Icons.check_circle, color: Colors.green, size: 30),
                    ),
                    const SizedBox(width: 15),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text("Order #$orderId", style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                          const SizedBox(height: 4),
                          Text("Placed on $date", style: const TextStyle(color: Colors.grey, fontSize: 12)),
                        ],
                      ),
                    ),
                    Text("₹${amount.toStringAsFixed(0)}", style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18, color: Colors.black)),
                  ],
                ),
                const SizedBox(height: 15),
                const Divider(),
                const SizedBox(height: 10),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Icon(Icons.location_on, size: 18, color: Colors.grey),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(address, style: const TextStyle(color: Colors.black87, fontSize: 13, height: 1.4)),
                    ),
                  ],
                )
              ],
            ),
          ),

          const SizedBox(height: 30),

          // 2. Status Animation
          Center(
            child: Lottie.asset(
              _getLottieForStatus(status),
              height: 160,
              errorBuilder: (c, e, s) => Icon(Icons.local_shipping, size: 100, color: Colors.amber[700]),
            ),
          ),

          const SizedBox(height: 30),
          const Align(
            alignment: Alignment.centerLeft,
            child: Text("Delivery Timeline", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          ),
          const SizedBox(height: 20),

          // 3. Dynamic Timeline UI
          _buildTimelineStep("Order Placed", "Your order has been received.", true, true),
          _buildTimelineStep("Processing", "We are printing your NFC card.", true, status != 'pending'),
          _buildTimelineStep("Shipped", "Out for delivery.", status == 'shipped' || status == 'delivered', status == 'shipped' || status == 'delivered'),
          _buildTimelineStep("Delivered", "Package delivered to your address.", status == 'delivered', false),
        ],
      ),
    );
  }

  // Helper: Animation Choice
  String _getLottieForStatus(String status) {
    if (status == 'delivered') return 'assets/icons/Success.json'; // Green Check
    if (status == 'shipped') return 'assets/icons/Delivery.json'; // Truck
    return 'assets/icons/Processing.json'; // Processing/Box
  }

  // Helper: Timeline Row
  Widget _buildTimelineStep(String title, String subtitle, bool isActive, bool showLine) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Column(
          children: [
            Container(
              margin: const EdgeInsets.only(top: 4),
              width: 20,
              height: 20,
              decoration: BoxDecoration(
                  color: isActive ? Colors.green : Colors.grey.shade300,
                  shape: BoxShape.circle,
                  border: Border.all(color: Colors.white, width: 2),
                  boxShadow: [BoxShadow(color: Colors.grey.withOpacity(0.3), blurRadius: 4)]
              ),
            ),
            if (showLine)
              Container(
                width: 2,
                height: 50,
                color: isActive ? Colors.green : Colors.grey.shade300,
              ),
          ],
        ),
        const SizedBox(width: 15),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 16,
                color: isActive ? Colors.black : Colors.grey,
              )),
              const SizedBox(height: 4),
              Text(subtitle, style: TextStyle(color: Colors.grey.shade600, fontSize: 13)),
              const SizedBox(height: 30),
            ],
          ),
        )
      ],
    );
  }
}