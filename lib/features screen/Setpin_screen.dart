import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:visiting_card/SnackbarPro/app_snackbar.dart';
import 'package:visiting_card/pinScreen/encryptionPin.dart';
import 'package:visiting_card/services/api_service.dart';

class CreatePinScreen extends StatefulWidget {
  const CreatePinScreen({super.key});

  @override
  State<CreatePinScreen> createState() => _CreatePinScreenState();
}

class _CreatePinScreenState extends State<CreatePinScreen> {
  // Key to validate the form
  final _formKey = GlobalKey<FormState>();

  // Controllers for the two input fields
  final TextEditingController _pinController = TextEditingController();
  final TextEditingController _confirmPinController = TextEditingController();

  // Create an instance of the PinService
  final PinService _pinService = PinService(); // <--- NEW INSTANCE

  // ✅ NEW: API Service aur Loading State
  final ApiService _apiService = ApiService();
  bool _isLoading = false;

  // Function to handle PIN creation and validation
  void _continue() async {
    // 1. Validation
    if (!_formKey.currentState!.validate()) return;

    // Check Matching
    if (_pinController.text != _confirmPinController.text) {
      AppSnackBar.show(
        context,
        message: 'PINs do not match.',
        type: ContentType.failure,
      );

      return;
    }

    // Keyboard Hide
    FocusScope.of(context).unfocus();

    // Loading Start
    setState(() { _isLoading = true; });

    // 2. Get Token from Storage
    SharedPreferences prefs = await SharedPreferences.getInstance();
    String? token = prefs.getString('auth_token');

    // 🛑 PRINT KARKE CHECK KAREIN
    print("MY TOKEN FOR PIN: $token");

    if (token == null || token.isEmpty) {
      setState(() { _isLoading = false; });
      AppSnackBar.show(
        context,
        message: 'Authentication Error: Token not found',
        type: ContentType.failure,
      );
      return;
    }

    // 3. API Call
    final response = await _apiService.createPin(
        token, // Ye token ab Header mein jayega
        _pinController.text,
        _confirmPinController.text
    );

    // Loading Stop
    setState(() { _isLoading = false; });

    // 4. Response Check
    if (response['status'] == true) {

      // ✅ NEW: Save ki PIN ban chuka hai
      SharedPreferences prefs = await SharedPreferences.getInstance();
      await prefs.setBool('is_pin_set', true); // YE LINE BAHUT ZAROORI HAI
      await prefs.setString('user_pin', _pinController.text);

      AppSnackBar.show(
        context,
        message: 'Pin created successfully!',
        type: ContentType.success,
      );
      // Navigate to Next Screen (e.g., Profile Form)
      Navigator.pushReplacementNamed(context, '/form');
    } else {
      // ❌ Error
      AppSnackBar.show(
        context,
        message: response['message'] ?? 'Error saving PIN',
        type: ContentType.failure,
      );
    }
  }

  @override
  void dispose() {
    _pinController.dispose();
    _confirmPinController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Get screen size for responsive layout adjustments
    final size = MediaQuery.of(context).size;

    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          image: DecorationImage(
            image: AssetImage('assets/background-bg.jpg'),
            fit: BoxFit.cover,
          ),
        ),
        child: Center(
          child: SingleChildScrollView(
            padding: EdgeInsets.symmetric(horizontal: size.width * 0.05),
            child: Form(
              key: _formKey,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  // Rounded White Card container
                  Container(
                    width: double.infinity,
                    constraints: const BoxConstraints(
                      maxWidth: 400, // Max width for responsiveness
                    ),
                    padding: const EdgeInsets.all(28.0),
                    decoration: BoxDecoration(
                      //color: Colors.white,
                      borderRadius: BorderRadius.circular(25),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.grey.withOpacity(0.5),
                          spreadRadius: 1,
                          blurRadius: 5.0,
                          offset: const Offset(0, 0), // subtle shadow
                        ),
                      ],
                      gradient: const LinearGradient(
                        colors: [
                          Color(0xFFFFFCF4),
                          Color(0xFFFDE4BB),
                        ],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        stops: [0.2, 1.0],
                      ),
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        //  Icon Section
                        Container(
                          width: 80,
                          height: 80,
                          decoration: const BoxDecoration(
                            color:  Color(0xFFFFDB1D),
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(
                            Icons.lock_person_rounded,
                            color: Colors.black87,
                            size: 40,
                          ),
                        ),
                        const SizedBox(height: 20),

                        // Title Text
                        const Text(
                          'Create PIN',
                          style: TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                            color: Colors.black87,
                          ),
                        ),
                        const SizedBox(height: 8),

                        //  Subtitle Text
                        Text(
                          'Set up a 4-digit PIN for secure access',
                          style: TextStyle(
                            fontSize: 15,
                            color: Colors.grey[600],
                          ),
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 20),

                        //  Enter PIN Label
                        const Align(
                          alignment: Alignment.centerLeft,
                          child: Text(
                            'Enter PIN',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w500,
                              color: Colors.black87,
                            ),
                          ),
                        ),
                        const SizedBox(height: 8),

                        // Enter PIN Input Field
                        _buildPinField(
                          controller: _pinController,
                          hintText: '....',
                        ),
                        const SizedBox(height: 15),

                        // Confirm PIN Label
                        const Align(
                          alignment: Alignment.centerLeft,
                          child: Text(
                            'Confirm PIN',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w500,
                              color: Colors.black87,
                            ),
                          ),
                        ),
                        const SizedBox(height: 8),

                        // Confirm PIN Input Field
                        _buildPinField(
                          controller: _confirmPinController,
                          hintText: '....',
                          // Pass the primary PIN controller for immediate cross-validation
                          matchController: _pinController,
                        ),
                        const SizedBox(height: 30),

                        // Continue Button
                        SizedBox(
                          width: double.infinity,
                          height: 45,
                          child: ElevatedButton(
                            onPressed: _isLoading ? null : _continue, // 🔄 CHANGED: Disable if loading
                            style: ElevatedButton.styleFrom(
                              backgroundColor:const Color(0xFFFFDB1D),
                              foregroundColor: Colors.black87,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(10),
                              ),
                              elevation: 1,
                            ),
                            child: _isLoading
                                ? const SizedBox(
                              height: 24, width: 24,
                              child: CircularProgressIndicator(strokeWidth: 2, color: Colors.black),
                            ) // ✅ NEW: Loader
                                : const Text(
                              'Continue',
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
    );
  }

  // Reusable widget for PIN input field
  Widget _buildPinField({
    required TextEditingController controller,
    required String hintText,
    TextEditingController? matchController, // Optional for cross-validation
  }) {
    return TextFormField(
      controller: controller,
      keyboardType: TextInputType.number,
      textAlign: TextAlign.center,
      // PIN ko hide karein (dots mein)
      obscureText: true,
      inputFormatters: [
        FilteringTextInputFormatter.digitsOnly, // Sirf numbers allowed
        LengthLimitingTextInputFormatter(4),    // Sirf 4 digits allowed
      ],
      decoration: InputDecoration(
        hintText: hintText,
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
          borderSide: const BorderSide(color: Color(0xFFFFDB1D), width: 1.5),
        ),
        contentPadding: const EdgeInsets.symmetric(horizontal: 15, vertical: 5),
      ),
      // **Validation Logic for 4 Digits**
      validator: (value) {
        if (value == null || value.isEmpty) {
          return 'Please enter the 4-digit PIN';
        }
        if (value.length != 4) {
          return 'PIN must be 4 digits';
        }
        // Check if this is the confirm field and if it matches the other field
        if (matchController != null && value != matchController.text) {
          return 'PINs do not match';
        }
        return null;
      },
      style: const TextStyle(
        fontSize: 24,
        letterSpacing: 8, // Dots mein spacing ke liye
      ),
    );
  }
}
