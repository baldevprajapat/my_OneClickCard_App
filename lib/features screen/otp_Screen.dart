import 'package:flutter/material.dart';
import 'package:flutter/services.dart'; // Required for TextInputFormatter
import 'package:shared_preferences/shared_preferences.dart';
import 'package:visiting_card/SnackbarPro/app_snackbar.dart';
import 'dart:async';
import 'package:visiting_card/screens/storage_service.dart';
import 'package:visiting_card/services/api_service.dart'; // --- Added: Required for the Timer

class OTPVerificationScreen extends StatefulWidget {
  // We accept the mobile number to display it in the subtitle
  final String mobileNumber;

  const OTPVerificationScreen({
    super.key,
    this.mobileNumber = '1234567890', // Default number for testing
  });

  @override
  State<OTPVerificationScreen> createState() => _OTPVerificationScreenState();
}

class _OTPVerificationScreenState extends State<OTPVerificationScreen> {
  // Key to validate the form
  final _formKey = GlobalKey<FormState>();
  // Controller for the OTP input field
  final TextEditingController _otpController = TextEditingController();

  // ✅ NEW: API Service aur Loading State
  final ApiService _apiService = ApiService();
  final StorageService _storageService = StorageService();
  bool _isLoading = false;

  // --- Added: Timer state variables ---
  Timer? _timer; // The timer object
  int _start = 60; // The countdown duration (e.g., 30 seconds)
  bool _isTimerActive = false; // To track if the timer is running
  // -------------------------------------

  // ✅ Updated function to handle the OTP verification (No changes here)..........
  void _verifyOtp() async {
    // First validate the form
    if (_formKey.currentState!.validate()) {
      // Keyboard chupao
      FocusScope.of(context).unfocus();

      // Loading Start
      setState(() {
        _isLoading = true;
      });

      // ✅ API Call: Verify OTP
      final response =
          await _apiService.verifyOtp(widget.mobileNumber, _otpController.text);

      // Loading Stop
      setState(() {
        _isLoading = false;
      });

      // ✅ Response Check
      if (response['status'] == true) {
        // Data nikalo
        final data = response['data'];
        SharedPreferences prefs = await SharedPreferences.getInstance();
        // ✅ Local Storage mein save karo (Session Maintain karne ke liye)
        String token = data['token'];
        await _storageService.setLoginSuccess(token);
        String userId = data['user_id'].toString();
        //int isSetupCompleted = data['is_setup_completed'];
        await prefs.setString('auth_token', token);
        await prefs.setString('user_id', userId);
        await prefs.setBool('is_logged_in', true);

        if (!mounted) return;

        AppSnackBar.show(
          context,
          message: 'Verification Successful!',
          type: ContentType.success,
        );

        // Check user type logic
        int isSetupCompleted = data['is_setup_completed'];
        if (isSetupCompleted == 1) {
          // ✅ Agar setup complete hai, iska matlab PIN bhi set hai
          await prefs.setBool('is_pin_set', true);
          Navigator.pushNamedAndRemoveUntil(context, '/home', (route) => false);
        } else {
          await prefs.setBool('is_pin_set', false);
          Navigator.pushReplacementNamed(context, '/setpin');
        }
      } else {
        if (!mounted) return;
        AppSnackBar.show(
          context,
          message: response['message'] ?? 'Invalid OTP',
          type: ContentType.failure,
        );
      }
      // ✅ If OTP is valid (6 digits entered)
      AppSnackBar.show(
        context,
        message: 'Verifying OTP: ${_otpController.text}...',
        type: ContentType.info,
      );
    }
  }

  // ✅ NEW: Helper function to start the timer visually
  void _startCountdown(int seconds) {
    setState(() {
      _isTimerActive = true;
      _start = seconds; // Server se jo time aaya wo set karo
    });

    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (Timer timer) {
      if (_start == 0) {
        setState(() {
          _isTimerActive = false;
          timer.cancel();
        });
      } else {
        setState(() {
          _start--;
        });
      }
    });
  }

  // --- Updated: Function to handle the Resend OTP action ---
  // 🔄 UPDATED: Resend OTP Logic in otp_screen.dart
  void _startResendTimer() async {
    // UI Feedback
    AppSnackBar.show(
      context,
      message: 'Requesting new OTP...',
      type: ContentType.info,
    );

    // ✅ CHANGE: Ab Resend API call hogi
    final response = await _apiService.resendOtp(widget.mobileNumber);

    if (response['status'] == true) {
      // ✅ Success: Timer Start karo
      AppSnackBar.show(
        context,
        message: response['message'] ?? 'OTP Resent!',
        type: ContentType.success,
      );

      // Default 60 seconds timer start karo
      _startCountdown(60);
    } else {
      // ERROR / RATE LIMIT CASE:
      String message = response['message'] ?? '';

      // ✅ NEW LOGIC: Check if message contains "wait" (Rate Limit)
      if (message.toLowerCase().contains("wait")) {
        // String se number nikalo (e.g. "Please wait 45 seconds" -> 45)
        RegExp regExp = RegExp(r'(\d+)');
        Match? match = regExp.firstMatch(message);

        if (match != null) {
          int remainingSeconds = int.parse(match.group(0)!);
          // Seedha button par timer chala denge.
          _startCountdown(remainingSeconds);

          // Optional: User ko batane ke liye chhota grey toast/snackbar
          AppSnackBar.show(
            context,
            message: "Please wait $remainingSeconds seconds",
            type: ContentType.warning,
          );
          return; // Function yahan khatam, niche wala red error nahi chalega
        }
      }

      // Agar koi aur Error hai (Server Fail, etc.), toh Red SnackBar dikhao
      AppSnackBar.show(
        context,
        message: message,
        type: ContentType.failure,
      );
    }
  }

  @override
  void dispose() {
    _otpController.dispose();
    _timer?.cancel(); // --- Added: Cancel the timer when the widget is disposed
    super.dispose();
  }

  @override
  void initState() {
    super.initState();
   // yourAsyncFunction();
  }

  // Future<void> yourAsyncFunction() async {
  //   await StorageService().setLoginSuccess();
  //
  // }

  @override
  Widget build(BuildContext context) {
    // Get screen size for responsive layout adjustments
    final size = MediaQuery.of(context).size;
// Phir navigate karein Create PIN screen par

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
                  //  Rounded White Card Container
                  Container(
                    width: double.infinity,
                    constraints: const BoxConstraints(
                      maxWidth: 400, // Max width for responsiveness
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
                      borderRadius: BorderRadius.circular(25),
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
                        // Icon Section
                        Container(
                          width: 80,
                          height: 80,
                          decoration: const BoxDecoration(
                            color: Color(0xFFFFDB1D),
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(
                            Icons.verified_user_rounded,
                            color: Colors.black87,
                            size: 45,
                          ),
                        ),
                        const SizedBox(height: 20),

                        // Title Text
                        const Text(
                          'Verify OTP',
                          style: TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                            color: Colors.black87,
                          ),
                        ),
                        const SizedBox(height: 8),

                        // Subtitle Text
                        RichText(
                          textAlign: TextAlign.center,
                          text: TextSpan(
                            style: TextStyle(
                              fontSize: 15,
                              color: Colors.grey[600],
                            ),
                            children: <TextSpan>[
                              const TextSpan(
                                  text: 'Enter the 6-digit code sent to\n'),
                              TextSpan(
                                text: widget.mobileNumber,
                                style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  color: Colors.grey[800],
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 25),

                        // OTP Code Label
                        const Align(
                          alignment: Alignment.centerLeft,
                          child: Text(
                            'OTP Code',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w500,
                              color: Colors.black87,
                            ),
                          ),
                        ),
                        const SizedBox(height: 5),

                        // OTP Input Field
                        TextFormField(
                          controller: _otpController,
                          keyboardType: TextInputType.number,
                          textAlign: TextAlign.center,
                          inputFormatters: [
                            FilteringTextInputFormatter.digitsOnly,
                            LengthLimitingTextInputFormatter(6),
                          ],
                          decoration: InputDecoration(
                            hintText: '000-000',
                            filled: true,
                            fillColor: Colors.white70,
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(10),
                              borderSide: BorderSide.none,
                            ),
                            enabledBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(10),
                            ),
                            focusedBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(10),
                              borderSide: const BorderSide(
                                  color: Color(0xFFFFDA14), width: 1.5),
                            ),
                            contentPadding: const EdgeInsets.symmetric(
                                horizontal: 15, vertical: 12),
                          ),
                          validator: (value) {
                            if (value == null || value.isEmpty) {
                              return 'Please enter the 6-digit code';
                            } else if (value.length != 6) {
                              return 'OTP must be 6 digits';
                            }
                            return null;
                          },
                          style:
                              const TextStyle(fontSize: 18, letterSpacing: 5),
                        ),
                        const SizedBox(height: 25),

                        // Verify OTP Button
                        SizedBox(
                          width: double.infinity,
                          height: 50,
                          child: ElevatedButton(
                            onPressed: _isLoading
                                ? null
                                : _verifyOtp, // 🔄 CHANGED: Disable if loading
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.yellow,
                              foregroundColor: Colors.black87,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(10),
                              ),
                              elevation: 1,
                            ),
                            child: _isLoading
                                ? const CircularProgressIndicator(
                                    color: Colors.black) // ✅ NEW: Loader
                                : const Text(
                                    'Verify OTP',
                                    style: TextStyle(
                                        fontSize: 18,
                                        fontWeight: FontWeight.bold),
                                  ),
                          ),
                        ),
                        const SizedBox(height: 15),

                        // --- Updated: Resend OTP Link ---
                        TextButton(
                          // Disable the button if the timer is active
                          onPressed: _isTimerActive ? null : _startResendTimer,
                          child: _isTimerActive
                              ? Text(
                                  // Show the countdown
                                  'Resend OTP in $_start seconds',
                                  style: TextStyle(
                                    fontSize: 15,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.grey[600], // Greyed out text
                                  ),
                                )
                              : Text(
                                  // Show the normal text
                                  'Resend OTP',
                                  style: TextStyle(
                                    fontSize: 15,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.yellow[800],
                                  ),
                                ),
                        ),
                        // ---------------------------------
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
}
