import 'package:flutter/material.dart';
import 'package:flutter_cashfree_pg_sdk/api/cferrorresponse/cferrorresponse.dart';
import 'package:flutter_cashfree_pg_sdk/api/cfpayment/cfwebcheckoutpayment.dart';
import 'package:flutter_cashfree_pg_sdk/api/cfpaymentgateway/cfpaymentgatewayservice.dart';
import 'package:flutter_cashfree_pg_sdk/api/cfsession/cfsession.dart';
import 'package:flutter_cashfree_pg_sdk/utils/cfenums.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:lottie/lottie.dart';
import 'package:visiting_card/profile/order_success_screen.dart';
import 'package:visiting_card/services/api_service.dart';

// Card Model
class CardItem {
  final int id;
  final String title;
  final String lottiePath;

  CardItem({required this.id, required this.title, required this.lottiePath});

  factory CardItem.fromJson(Map<String, dynamic> json) {
    return CardItem(
      id: int.parse(json['id'].toString()),
      title: json['business_name'] ?? 'Untitled Card',
      lottiePath: 'assets/icons/Talent Search.json',
    );
  }
}

class NfcOrderScreen extends StatefulWidget {
  final String userToken;
  final String? initialName;
  final String? initialPhone;
  final String? initialAddress;

  const NfcOrderScreen({
    Key? key,
    required this.userToken,
    this.initialName,
    this.initialPhone,
    this.initialAddress,
  }) : super(key: key);

  @override
  State<NfcOrderScreen> createState() => _NfcOrderScreenState();
}

class _NfcOrderScreenState extends State<NfcOrderScreen> {
  final _formKey = GlobalKey<FormState>();

  late TextEditingController _nameController;
  late TextEditingController _phoneController;
  late TextEditingController _addressController;

  bool _isLoading = false;

  // Dropdown Variables
  List<CardItem> _cards = [];
  CardItem? _selectedCard;
  bool _isDropdownOpen = false;

  // Price Variables
  double _nfcPrice = 499.00;
  String _currencySymbol = "₹";

  // Tracking State
  bool _hasActiveOrder = false;
  Map<String, dynamic>? _trackingData;

  // 🔥 MARK: MASTER LOADING STATE
  // Jab tak Cards + First Card Status load na ho jaye, tab tak screen loading rahegi.
  bool _isScreenLoading = true;
  bool _isCheckingStatus = false; // Secondary loader for dropdown change

  var cfPaymentGatewayService = CFPaymentGatewayService();

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.initialName ?? '');
    _phoneController = TextEditingController(text: widget.initialPhone ?? '');
    _addressController = TextEditingController(text: widget.initialAddress ?? '');

    cfPaymentGatewayService.setCallback(verifyPayment, onError);

    // 🔥 MARK: CALL MASTER LOAD FUNCTION
    _loadAllData();
  }

  // 🔥 MARK: MASTER LOAD FUNCTION (Fixes the Flash Issue)
  Future<void> _loadAllData() async {
    try {
      // 1. Parallel Fetch: Price & Cards
      // Hum dono ko ek sath mangvayenge time bachane ke liye
      await Future.wait([
        _fetchPrice(),
        _fetchUserCardsInternal(),
      ]);

      // 2. Agar Card Select ho gaya hai, to uska status check karo
      if (_selectedCard != null) {
        await _checkCardStatus(_selectedCard!.id.toString(), isInitialLoad: true);
      }

    } catch (e) {
      debugPrint("Init Error: $e");
    } finally {
      // 3. Sab kuch set hone ke baad hi UI dikhao
      if (mounted) {
        setState(() {
          _isScreenLoading = false;
        });
      }
    }
  }

  Future<void> _fetchPrice() async {
    final res = await ApiService.getNfcPrice();
    if (mounted && res['status'] == true) {
      _nfcPrice = double.tryParse(res['nfc_price'].toString()) ?? 499.00;
      _currencySymbol = res['symbol'] ?? "₹";
    }
  }

  // Internal function for Master Load
  Future<void> _fetchUserCardsInternal() async {
    try {
      final response = await ApiService.fetchUserCards();
      if (response['status'] == true && response['data'] != null) {
        List<dynamic> data = response['data'];
        _cards = data.map((json) => CardItem.fromJson(json)).toList();

        if (_cards.isNotEmpty) {
          _selectedCard = _cards.first;
          if (_nameController.text.isEmpty) {
            _nameController.text = _selectedCard!.title;
          }
        }
      }
    } catch (e) {
      debugPrint("Card Fetch Error: $e");
    }
  }

  // 🔥 MARK: MODIFIED STATUS CHECK
  Future<void> _checkCardStatus(String cardId, {bool isInitialLoad = false}) async {
    if (!isInitialLoad) {
      // Agar ye dropdown change par call hua hai, to local loader dikhao
      setState(() {
        _isCheckingStatus = true;
        _hasActiveOrder = false;
        _trackingData = null;
      });
    }

    try {
      final response = await ApiService.getNfcStatus(widget.userToken, cardId);

      if (mounted) {
        // NOTE: setState hum tabhi karenge agar ye initial load nahi hai
        // Kyunki initial load ka setState finally block mein hoga
        if (!isInitialLoad) {
          setState(() {
            _isCheckingStatus = false;
            if (response['status'] == true && response['has_ordered'] == true) {
              _hasActiveOrder = true;
              _trackingData = response['data'];
            }
          });
        } else {
          // Initial load ke liye bas values update karo, UI render mat karo abhi
          if (response['status'] == true && response['has_ordered'] == true) {
            _hasActiveOrder = true;
            _trackingData = response['data'];
          }
        }
      }
    } catch (e) {
      if (mounted && !isInitialLoad) setState(() => _isCheckingStatus = false);
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _addressController.dispose();
    super.dispose();
  }

  // --- CASHFREE & ORDER LOGIC ---
  void onError(CFErrorResponse errorResponse, String orderId) {
    setState(() => _isLoading = false);
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("Payment Failed: ${errorResponse.getMessage()}"), backgroundColor: Colors.red));
  }

  void verifyPayment(String orderId) async {
    setState(() => _isLoading = true);
    try {
      final res = await ApiService.verifyNfcPayment(orderId);
      setState(() => _isLoading = false);
      if (res['status'] == true) {
        Navigator.pushReplacement(context, MaterialPageRoute(builder: (context) => const OrderSuccessScreen()));
      } else {
        Fluttertoast.showToast(msg: res['message'] ?? "Verification Failed");
      }
    } catch (e) {
      setState(() => _isLoading = false);
      Fluttertoast.showToast(msg: "Verification Error: $e");
    }
  }

  Future<void> _initiateOrder() async {
    if (_selectedCard == null) return;
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);
    try {
      final response = await ApiService.createNfcOrder(
        token: widget.userToken,
        cardId: _selectedCard!.id.toString(),
        fullName: _nameController.text.trim(),
        phone: _phoneController.text.trim(),
        address: _addressController.text.trim(),
      );

      if (response['status'] == true && response['data'] != null) {
        String sessionId = response['data']['payment_session_id'];
        String orderId = response['data']['order_id'];
        _startPayment(sessionId, orderId);
      } else {
        throw Exception(response['message'] ?? "Invalid Data");
      }
    } catch (e) {
      setState(() => _isLoading = false);
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("Error: ${e.toString()}"), backgroundColor: Colors.red));
    }
  }

  void _startPayment(String sessionId, String orderId) {
    try {
      var session = CFSessionBuilder().setEnvironment(CFEnvironment.SANDBOX).setOrderId(orderId).setPaymentSessionId(sessionId).build();
      var cfWebCheckout = CFWebCheckoutPaymentBuilder().setSession(session).build();
      cfPaymentGatewayService.doPayment(cfWebCheckout);
    } catch (e) {
      setState(() => _isLoading = false);
      Fluttertoast.showToast(msg: "SDK Error: $e");
    }
  }

  // --- UI WIDGETS ---
  Widget _buildCardDropdown() {
    if (_cards.isEmpty) return const SizedBox.shrink();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text("Select Card", style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: Colors.grey)),
        const SizedBox(height: 5),
        GestureDetector(
          onTap: () => setState(() => _isDropdownOpen = !_isDropdownOpen),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 250),
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: Colors.grey.shade300),
              boxShadow: [BoxShadow(color: Colors.grey.withOpacity(0.1), blurRadius: 4)],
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
                Icon(_isDropdownOpen ? Icons.keyboard_arrow_up : Icons.keyboard_arrow_down, color: Colors.grey),
              ],
            ),
          ),
        ),
        if (_isDropdownOpen)
          Container(
            margin: const EdgeInsets.only(top: 5),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: Colors.grey.shade300),
              boxShadow: [BoxShadow(color: Colors.grey.withOpacity(0.1), blurRadius: 4)],
            ),
            child: Column(
              children: _cards.map((card) {
                return ListTile(
                  dense: true,
                  leading: SizedBox(
                    height: 30, width: 30,
                    child: Lottie.asset(card.lottiePath, repeat: true, animate: true),
                  ),
                  title: Text(card.title, style: const TextStyle(fontSize: 14)),
                  onTap: () {
                    setState(() {
                      _selectedCard = card;
                      _isDropdownOpen = false;
                      _nameController.text = card.title;
                    });
                    // Change detection
                    _checkCardStatus(card.id.toString());
                  },
                );
              }).toList(),
            ),
          ),
      ],
    );
  }

  Widget _buildTrackingUI() {
    if (_trackingData == null) return const SizedBox.shrink();

    String status = _trackingData!['delivery_status'] ?? 'processing';
    String orderId = _trackingData!['order_id'] ?? 'N/A';
    String date = _trackingData!['order_date'] ?? '';

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
        border: Border.all(color: Colors.green.withOpacity(0.3)),
        boxShadow: [BoxShadow(color: Colors.green.withOpacity(0.05), blurRadius: 10)],
      ),
      child: Column(
        children: [
          Lottie.network(
            'https://lottie.host/2405fc91-14fe-48e7-943a-8044547976f8/r2Zvu8e8tN.json',
            width: 80,
            height: 80,
            repeat: false,
            errorBuilder: (context, error, stackTrace) {
              return const Icon(
                Icons.check_circle,
                color: Colors.green,
                size: 100,
              );
            },
          ),
          const SizedBox(height: 8.0),
          const Text("Already Booked!", style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.green)),
          const SizedBox(height: 5),
          Text("Order #$orderId", style: TextStyle(color: Colors.grey[600], fontSize: 14)),
          const SizedBox(height: 5),
          Text("Placed on: $date", style: TextStyle(color: Colors.grey[600], fontSize: 12)),

          const Divider(height: 30),

          _buildTimelineItem("Order Placed", true, true),
          _buildTimelineItem("Processing", true, status != 'pending'),
          _buildTimelineItem("Shipped", status == 'shipped' || status == 'delivered', status == 'shipped' || status == 'delivered'),
          _buildTimelineItem("Delivered", status == 'delivered', false),
        ],
      ),
    );
  }

  Widget _buildTimelineItem(String title, bool isActive, bool showLine) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Column(
          children: [
            Icon(Icons.check_circle, color: isActive ? Colors.green : Colors.grey[300], size: 20),
            if (showLine) Container(width: 1.5, height: 30, color: isActive ? Colors.green : Colors.grey[300]),
          ],
        ),
        const SizedBox(width: 10),
        Text(title, style: TextStyle(fontWeight: FontWeight.bold, color: isActive ? Colors.black : Colors.grey)),
      ],
    );
  }

  Widget _buildBookingForm() {
    // Local helper for consistent industrial input styling
    InputDecoration industrialInputDecoration({
      required String label,
      required IconData icon,
    }) {
      return InputDecoration(
        labelText: label,
        labelStyle: TextStyle(color: Colors.grey[600], fontWeight: FontWeight.w500, fontSize: 14),
        prefixIcon: Icon(icon, color: Colors.grey[800], size: 22),
        filled: true,
        fillColor: Colors.grey[50],
        contentPadding: const EdgeInsets.symmetric(vertical: 18, horizontal: 20),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: Colors.grey.shade200),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Colors.black87, width: 1.5),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: Colors.red.shade200),
        ),
      );
    }

    return Form(
      key: _formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header Section with Accent
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Container(
                height: 24,
                width: 4,
                decoration: BoxDecoration(
                  color: const Color(0xFFFFD701), // Keep your brand color
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              const SizedBox(width: 12),
              const Text(
                "Delivery Details",
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w800,
                  color: Colors.black87,
                  letterSpacing: -0.5,
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Padding(
            padding: const EdgeInsets.only(left: 16),
            child: Text(
              "Please provide accurate info for NFC card dispatch.",
              style: TextStyle(color: Colors.grey[500], fontSize: 13),
            ),
          ),
          const SizedBox(height: 25),

          // Name Field
          TextFormField(
            controller: _nameController,
            style: const TextStyle(fontWeight: FontWeight.w600, color: Colors.black87),
            decoration: industrialInputDecoration(
              label: "Full Name / Business",
              icon: Icons.person_rounded,
            ),
            validator: (v) => v!.isEmpty ? "Name is required" : null,
          ),
          const SizedBox(height: 16),

          // Phone Field
          TextFormField(
            controller: _phoneController,
            keyboardType: TextInputType.phone,
            style: const TextStyle(fontWeight: FontWeight.w600, color: Colors.black87),
            decoration: industrialInputDecoration(
              label: "Mobile Number",
              icon: Icons.smartphone_rounded,
            ),
            validator: (v) => v!.length < 10 ? "Invalid mobile number" : null,
          ),
          const SizedBox(height: 16),

          // Address Field
          TextFormField(
            controller: _addressController,
            maxLines: 3,
            style: const TextStyle(fontWeight: FontWeight.w600, color: Colors.black87),
            decoration: industrialInputDecoration(
              label: "Complete Address",
              icon: Icons.location_on_rounded,
            ).copyWith(
              // Properly align icon with the first line of text
              prefixIcon: Column(
                mainAxisAlignment: MainAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 18), // Matches contentPadding
                    child: Icon(Icons.location_on_rounded, color: Colors.grey[800], size: 22),
                  ),
                ],
              ),
            ),
            validator: (v) => v!.isEmpty ? "Address is required" : null,
          ),
          const SizedBox(height: 30),

          // Total Summary Card
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: Colors.grey.shade200),
              boxShadow: [
                BoxShadow(
                  color: Colors.grey.withOpacity(0.08),
                  blurRadius: 15,
                  offset: const Offset(0, 5),
                ),
              ],
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      "TOTAL PAYABLE",
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        color: Colors.grey[500],
                        letterSpacing: 1.0,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      "$_currencySymbol${_nfcPrice.toStringAsFixed(2)}",
                      style: TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.w800,
                        color: Colors.green[700], // Changed to Green
                      ),
                    ),
                  ],
                ),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.grey[50],
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(Icons.receipt_long_rounded, color: Colors.black54),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),

          // Pay Button
          SizedBox(
            width: double.infinity,
            height: 56,
            child: ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFFFD701),
                foregroundColor: Colors.black,
                elevation: 0,
                shadowColor: Colors.transparent,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
              onPressed: _isLoading ? null : _initiateOrder,
              child: _isLoading
                  ? const SizedBox(
                width: 24,
                height: 24,
                child: CircularProgressIndicator(
                  color: Colors.black,
                  strokeWidth: 2.5,
                ),
              )
                  : Row(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.center, // Ensure vertical center alignment
                children: [
                  Text(
                    "Confirm & Pay" ,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 0.5,
                    ),
                  ),
                  const SizedBox(width: 8),
                  const Icon(Icons.arrow_forward_rounded, size: 20),
                ],
              ),
            ),
          ),
          // Add spacing to lift button from bottom
          const SizedBox(height: 30),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    // Form tabhi dikhega jab hum sure honge ki order nahi hai.
    if (_isScreenLoading) {
      return Scaffold(
        backgroundColor: Colors.white,
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Lottie.asset(
                'assets/icons/Loading.json',
                width: 120,
                height: 120,
                fit: BoxFit.contain,
              ),
              const SizedBox(height: 15),
              const Text(
                "Fetching Details...",
                style: TextStyle(color: Colors.grey),
              ),
            ],
          ),
        ),
      );
    }

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: const Text("Order NFC Card", style: TextStyle(color: Colors.black, fontWeight: FontWeight.w500)),
        backgroundColor: Colors.white,
        elevation: 1,
        iconTheme: const IconThemeData(color: Colors.black),
          leading: IconButton(
            icon: const Icon(Icons.arrow_back_rounded),
            onPressed: () => Navigator.pop(context),
          ),
          titleSpacing: -5),
      body: Stack(
        children: [
          SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildCardDropdown(),
                const SizedBox(height: 20),
                const Divider(),
                const SizedBox(height: 20),

                // 🔥 MARK: CONDITIONAL RENDERING
                // Yahan logic bilkul clear hai:
                // 1. Agar dropdown change hua hai -> Checking Loader
                if (_isCheckingStatus)
                  Padding(
                    padding: const EdgeInsets.all(40.0),
                    child: Center(
                        child: Column(
                          children: const [
                            CircularProgressIndicator(color: Color(0xFFFFD701)),
                            SizedBox(height: 10),
                            Text("Checking status...")
                          ],
                        )),
                  )
                // 2. Agar Order Confirm hai -> Tracking UI
                else if (_hasActiveOrder)
                  _buildTrackingUI()
                // 3. Agar Order Nahi hai -> Booking Form
                else
                  _buildBookingForm(),
              ],
            ),
          ),

          // Payment Overlay
          if (_isLoading)
            Container(
              color: Colors.white.withOpacity(0.6),
              child: const Center(child: CircularProgressIndicator(color: Color(0xFFFFD701))),
            ),
        ],
      ),
    );
  }
}