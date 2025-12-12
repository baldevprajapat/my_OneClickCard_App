import 'package:flutter/material.dart';
import 'package:visiting_card/services/api_service.dart';
import 'otp_Screen.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:easy_localization/easy_localization.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  // Key to validate the form
  final _formKey = GlobalKey<FormState>();
  final ApiService _apiService = ApiService(); // Instance banao

  // 🔴 Loading State (Spinner dikhane ke liye)
  bool _isLoading = false;

  // Controller for the mobile number input field
  final TextEditingController _mobileController = TextEditingController();

  // Function to handle the OTP request
  // Login Screen ke andar sendOtp function ko replace karein:

  Future<void> sendOtp() async {
    // 1. Validation
    if (!_formKey.currentState!.validate()) return;

    FocusScope.of(context).unfocus();

    setState(() {
      _isLoading = true;
    });

    String mobileNumber = _mobileController.text.trim();

    // 2. API Call
    final response = await _apiService.sendOtp(mobileNumber);

    setState(() {
      _isLoading = false;
    });

    // ✅ CHANGE 3: PHP boolean true return kar raha hai, string "success" nahi
    if (response['status'] == true) {

      // Success
      SharedPreferences prefs = await SharedPreferences.getInstance();
      await prefs.setString('registered_number', mobileNumber);

      // Debugging ke liye OTP print kar sakte hain (Production mein hata dein)
      print("OTP Debug: ${response['debug']?['otp']}");

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          // PHP success mein 'message' bhej raha hai
          content: Text(response['message'] ?? 'OTP Sent Successfully!'),
          backgroundColor: Colors.green,
        ),
      );

      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => OTPVerificationScreen(
            mobileNumber: mobileNumber,
          ),
        ),
      );

    } else {
      // ❌ Error Handling
      if (!mounted) return;

      // ✅ CHANGE 4: PHP error message 'error' key mein bhej raha hai
      String errorMessage = response['error'] ?? 'Failed to send OTP';

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(errorMessage),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  @override
  void dispose() {
    _mobileController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Get screen size for responsive padding/layout adjustments
    final size = MediaQuery.of(context).size;

    return Scaffold(
      //backgroundColor: Colors.white,
      body: Container(
        decoration: const BoxDecoration(
          image: DecorationImage(
            image: AssetImage('assets/background-bg.jpg'),
            fit: BoxFit.cover,
          ),
        ),
        child: Center(
          child: SingleChildScrollView(
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: size.width * 0.05),
              child: Form(
                key: _formKey,
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    // Rounded White Card Container
                    Container(
                      width: double.infinity,
                      constraints: BoxConstraints(
                        maxWidth: 400, // Max width for tablet/desktop views
                        minHeight: size.height * 0.5,
                      ),
                      padding: const EdgeInsets.all(25.0),
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          colors: [
                            Color(0xFFFFFCF4),
                            Color(0xFFFDE4BB),
                          ],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                          stops: [0.2, 1.0],
                        ),
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(20),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.grey.withOpacity(0.5),
                            spreadRadius: 1,
                            blurRadius: 5.0,
                            offset: const Offset(0, 0), // subtle shadow
                          ),
                        ],
                      ),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          // Icon/ Logo Section
                          Container(
                            width: 80,
                            height: 80,
                            decoration: BoxDecoration(
                              color: Color(0xFFFFDB1D),
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(
                              Icons.login_rounded, // Using a simple grid icon to simulate the image's icon
                              color: Colors.black87,
                              size: 36,
                            ),
                          ),
                          const SizedBox(height: 15),
                          Text(
                            'Welcome to DigiCard'.tr(),
                            style: TextStyle(
                              fontSize: 25,
                              fontWeight: FontWeight.bold,
                              color: Colors.black87,
                            ),
                          ),
                          const SizedBox(height: 12,),

                          const Text(
                            'OTP Verification',
                            style: TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.w600,
                              color: Colors.black87,
                            ),
                          ),
                          const SizedBox(height: 2),

                          Text(
                            'We will send you a one-time password to this mobile number',
                            style: TextStyle(
                              fontSize: 12.0,
                              color: Colors.grey[600],
                            ),
                            textAlign: TextAlign.center,
                          ),
                          const SizedBox(height: 25.0),

                          // Mobile Number Label
                          const Align(
                            alignment: Alignment.centerLeft,
                            child: Text(
                              'Mobile Number',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w500,
                                color: Colors.black87,
                              ),
                            ),
                          ),
                          const SizedBox(height: 8),

                          TextFormField(
                            controller: _mobileController,
                            keyboardType: TextInputType.phone,
                            // Input styling to match the flat/rounded design
                            decoration: InputDecoration(
                              hintText: '98765 43210',
                              filled: true,
                              fillColor: Colors.white70,
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(10),
                                borderSide: BorderSide.none,
                              ),
                              enabledBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(10),
                                //borderSide: BorderSide.none,
                              ),
                              focusedBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(10),
                                borderSide: BorderSide(color: Color(0xFFFFDB1D), width: 1.5),
                              ),
                              contentPadding: const EdgeInsets.symmetric(horizontal: 12.0, vertical: 12.0),
                              prefixIcon: Padding(
                                padding: const EdgeInsets.symmetric(horizontal: 8.0),
                                child: Text(
                                  '+91',
                                  style: TextStyle(
                                    fontSize: 16,
                                    color: Colors.grey[800],
                                  ),
                                ),
                              ),
                              prefixIconConstraints: const BoxConstraints(minWidth: 0, minHeight: 0),
                            ),
                            // Validation Logic
                            validator: (value) {
                              if (value == null || value.isEmpty) {
                                return 'Please enter your mobile number';
                              }
                              // Basic validation for 10 digits
                              if (value.length != 10 || !RegExp(r'^[0-9]+$').hasMatch(value)) {
                                return 'Mobile number must be 10 digits';
                              }
                              return null;
                            },
                            // Limit input to 10 characters
                            maxLength: 10,
                            style: const TextStyle(fontSize: 16),
                          ),
                          const SizedBox(height: 25),

                          // Send OTP Button
                          SizedBox(
                            width: double.infinity,
                            height: 50,
                            child: ElevatedButton(
                              // 🔄 CHANGED: Agar loading hai, toh button click mat hone do (null)
                              onPressed: _isLoading ? null : sendOtp,
                              style: ElevatedButton.styleFrom(
                                backgroundColor:Color(0xFFFFDA14), // Yellow background color
                                foregroundColor: Colors.black87, // Text color
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                elevation: 1, // Remove elevation to match flat design
                              ),
                              // 🔄 CHANGED: Agar loading hai toh Spinner dikhao, nahi toh Text
                              child: _isLoading
                                  ? const SizedBox(
                                height: 20,
                                width: 20,
                                child: CircularProgressIndicator(strokeWidth: 2, color: Colors.black),
                              )
                                  : const Text(
                                'Get OTP',
                                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}