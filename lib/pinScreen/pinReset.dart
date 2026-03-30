import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:visiting_card/features%20screen/update_pin.dart';
import 'package:visiting_card/pinScreen/encryptionPin.dart';
import 'package:visiting_card/pinScreen/otpService.dart';
import 'package:visiting_card/screens/home_screen.dart';
import 'package:visiting_card/screens/storage_service.dart';
import 'package:visiting_card/services/api_service.dart';
import 'dart:async';

class ForgotPinFlow extends StatefulWidget {
  // final Function(Locale) onChangeLanguage;

  const ForgotPinFlow({super.key});

  @override
  State<ForgotPinFlow> createState() => _ForgotPinFlowState();
}

class _ForgotPinFlowState extends State<ForgotPinFlow> {
  // Services
  // final PinService _pinService = PinService();
  // final OtpService _otpService = OtpService();

  final ApiService _apiService = ApiService();
  final PinService _pinService = PinService();
  final StorageService _storageService = StorageService(); // 🎉 NEW INSTANCE

  // Form Keys & Controllers
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _mobileController = TextEditingController();
  final TextEditingController _otpController = TextEditingController();
  final TextEditingController _newPinController = TextEditingController();
  final TextEditingController _confirmPinController = TextEditingController();

  // State Variables
  int _currentStep = 0; // 0: Mobile, 1: OTP, 2: New PIN
  bool _isLoading = false;
  String _message = '';

  int _start = 59;
  bool _isTimerActive = false;
  Timer? _timer;

  void _startTimer() {
    setState(() {
      _isTimerActive = true;
      _start = 59;
    });
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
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

  @override
  void dispose() {
    _timer?.cancel();
    _mobileController.dispose();
    _otpController.dispose();
    _newPinController.dispose();
    _confirmPinController.dispose();
    super.dispose();
  }

  // --- Step 0: Mobile Number Verification ---
  Future<void> _sendOtp() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _isLoading = true;
      _message = '';
    });

    SharedPreferences prefs = await SharedPreferences.getInstance();
    String? registeredNumber = prefs.getString('registered_number');
    String enteredNumber = _mobileController.text;

    // ✅ Check if entered number matches saved one
    if (registeredNumber == null || enteredNumber != registeredNumber) {
      setState(() {
        _isLoading = false;
        _message =
            'Invalid number. Please enter your registered mobile number.';
      });
      return;
    }

    // If valid, simulate sending OTP
    final response = await _apiService.sendOtp(enteredNumber, mode: 'forgot');

    // Debugging के लिए इसे कंसोल में देखें
    debugPrint("Response from Server: ${response.toString()}");

    setState(() {
      _isLoading = false;
      if (response['status'] == true) {
        _currentStep = 1;
        _message = response['message'] ?? 'OTP sent successfully';
        // ✅ CHANGED: Start timer immediately when OTP is sent first time
        _startTimer();
      } else {
        _message = response['message'] ?? 'Failed to send OTP. Try again.';
      }
    });
  }

  Future<void> _verifyOtp() async {
    if (!_formKey.currentState!.validate()) return;

    // ✅ CHANGED: No API call here anymore.
    // Just moving to the next step because the final API will verify the OTP.
    setState(() {
      _currentStep = 2;
      _message = 'OTP entered. Now set your new PIN.';
    });
  }

  //API INTEGRATION - Resend OTP Function
  Future<void> _handleResendOtp() async {
    if (_isTimerActive) return;

    setState(() {
      _isLoading = true;
      _message = '';
    });

    final response = await _apiService.resendOtp(_mobileController.text);

    setState(() {
      _isLoading = false;
    });

    if (response['status'] == true) {
      _startTimer(); // Success पर टाइमर शुरू करें
      setState(() {
        _message = response['message'] ?? 'OTP sent successfully again!';
      });
    } else {
      setState(() {
        _message = response['message'] ?? 'Failed to resend OTP.';
      });
    }
  }

  // --- Step 2: Set New PIN ---
  Future<void> _setNewPin() async {
    if (!_formKey.currentState!.validate()) return;

    final newPin = _newPinController.text;
    final confirmPin = _confirmPinController.text;
    final otp = _otpController.text; // ✅ ADDED: Getting OTP from controller
    final phone = _mobileController.text; // ✅ ADDED: Getting Phone

    if (newPin != confirmPin) {
      setState(() {
        _message = 'New PIN and Confirm PIN do not match.';
      });
      return;
    }

    setState(() {
      _isLoading = true;
      _message = 'Verifying OTP & Resetting PIN...'; // ✅ Update message
    });

    // ✅ CHANGED: Calling resetPin API instead of just local storage
    final response = await _apiService.resetPin(
      phone: phone,
      otp: otp,
      newPin: newPin,
      confirmPin: confirmPin,
    );

    setState(() {
      _isLoading = false;
    });

    if (response['status'] == true) {
      // 🎉 UPDATE START: Handling New Token from PHP
      String newToken = response['token'];

      // 1. StorageService use karke naya token save karein (is-se logout nahi hoga)
      await _storageService.setLoginSuccess(newToken);

      // 2. Local PIN update karein
      await _pinService.savePin(newPin);

      // 3. Optional: Profile data bhi update kar sakte hain jo API ne bheja hai
      SharedPreferences prefs = await SharedPreferences.getInstance();
      await prefs.setBool('is_pin_set', true);
      // 🎉 UPDATE END

      setState(() { _isLoading = false; });

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('PIN reset and Login successful!'),
          backgroundColor: Colors.green,
          behavior: SnackBarBehavior.floating,
        ),
      );

      await Future.delayed(const Duration(seconds: 1));

      // Navigation to Home (Ab naya token prefs mein hai, isliye Profile 401 nahi aayega)
      Navigator.of(context).pushAndRemoveUntil(
          MaterialPageRoute(builder: (context) => const HomeScreen()),
              (Route<dynamic> route) => false);
    } else {
      setState(() {
        _isLoading = false;
        _message = response['error'] ?? response['message'] ?? 'Failed to reset PIN';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          Container(
          decoration: const BoxDecoration(
            image: DecorationImage(
              image: AssetImage('assets/background-bg.jpg'),
              fit: BoxFit.cover,
            ),
          ),
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(15.0),
              child: Card(
                elevation: 2,
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(18)),
                child: Container(
                  padding: const EdgeInsets.all(25.0),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(18),
                    gradient: const LinearGradient(
                      colors: [Color(0xFFFFFCF4), Color(0xFFFDE4BB)],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                  ),
                  child: Form(
                    key: _formKey,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        _buildHeader(),
                        const SizedBox(height: 25),
                        _buildCurrentStepWidget(),
                        const SizedBox(height: 25),
                        _buildActionButtons(),
                        const SizedBox(height: 20),
                        if (_message.isNotEmpty)
                          Text(_message,
                              style: TextStyle(
                                  color: _message.contains('Success')
                                      ? Colors.green[700]
                                      : Colors.red,
                                  fontWeight: FontWeight.bold)),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.only(top: 10.0, left: 10.0),
              child: IconButton(
                icon: const Icon(Icons.arrow_back_rounded, color: Colors.black87),
                onPressed: () {
                  Navigator.pop(
                    context,
                    MaterialPageRoute(
                      builder: (context) => const ChangePinScreen(),
                    ),
                  );
                },
              ),
            ),
          ),
    ]
      ),
    );
  }

  Widget _buildHeader() {
    String title = '';
    String subtitle = '';
    IconData icon;
    switch (_currentStep) {
      case 0:
        title = 'Reset via Mobile Number';
        subtitle = 'Enter your registered mobile number to receive OTP.';
        icon = Icons.phone_android_rounded;
        break;
      case 1:
        title = 'Enter OTP';
        subtitle = 'Code has been sent to ${_mobileController.text}.';
        icon = Icons.sms_rounded;
        break;
      case 2:
        title = 'Set New PIN';
        subtitle = 'Choose a secure 4-digit PIN.';
        icon = Icons.lock_open_rounded;
        break;
      default:
        title = '';
        subtitle = '';
        icon = Icons.error;
    }
    return Column(
      children: [
        CircleAvatar(
          radius: 35,
          backgroundColor: const Color(0xFFFFD700),
          child: Icon(
            icon,
            size: 35,
            color: Colors.black87,
          ),
        ),
        const SizedBox(height: 15),
        Text(title,
            style: const TextStyle(fontSize: 20.0, fontWeight: FontWeight.bold)),
        const SizedBox(height: 5),
        Text(subtitle,
            textAlign: TextAlign.center,
            style: TextStyle(color: Colors.grey[600], fontSize: 13)),
      ],
    );
  }

  Widget _buildCurrentStepWidget() {
    switch (_currentStep) {
      case 0:
        return _buildMobileInput();
      case 1:
        return _buildOtpInput();
      case 2:
        return _buildNewPinInputs();
      default:
        return Container();
    }
  }

  Widget _buildMobileInput() {
    return TextFormField(
      controller: _mobileController,
      keyboardType: TextInputType.phone,
      inputFormatters: [
        FilteringTextInputFormatter.digitsOnly,
        LengthLimitingTextInputFormatter(10)
      ],
      decoration: _buildInputDecoration('Mobile Number', Icons.phone_android),
      validator: (value) {
        if (value == null || value.length != 10) {
          return 'Please enter a valid 10-digit mobile number';
        }
        return null;
      },
    );
  }

  Widget _buildOtpInput() {
    return Column(
      children: [
        TextFormField(
          controller: _otpController,
          keyboardType: TextInputType.number,
          textAlign: TextAlign.start,
          inputFormatters: [
            FilteringTextInputFormatter.digitsOnly,
            LengthLimitingTextInputFormatter(6)
          ],
          decoration:
              _buildInputDecoration('6-Digit OTP', Icons.sms_rounded).copyWith(
            contentPadding:
                const EdgeInsets.symmetric(vertical: 10, horizontal: 12),
          ),
          validator: (value) {
            if (value == null || value.length != 6) {
              return 'Please enter the 6-digit OTP';
            }
            return null;
          },
          style: const TextStyle(fontSize: 20, letterSpacing: 8),
        ),
        //Resend OTP Button Design
        const SizedBox(height: 0),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            // Timer Display
            if (_isTimerActive)
              Padding(
                padding: const EdgeInsets.only(left: 8.0),
                child: Text(
                  "Resend in ${_start}s",
                  style: TextStyle(color: Colors.grey[700], fontSize: 13),
                ),
              )
            else
              const SizedBox.shrink(),

            // Resend Button
            TextButton(
              onPressed: _isTimerActive ? null : _handleResendOtp,
              style: TextButton.styleFrom(
                padding: const EdgeInsets.symmetric(horizontal: 10),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8)),
              ),
              child: Text(
                "Resend OTP?",
                style: TextStyle(
                  // ✅ CHANGED: Color feedback based on active state
                  color: _isTimerActive ? Colors.grey : const Color(0xFFE65100),
                  fontWeight: FontWeight.bold,
                  fontSize: 14,
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildNewPinInputs() {
    return Column(
      children: [
        _buildPinField(
          controller: _newPinController,
          label: 'New PIN',
          icon: Icons.lock_outline,
        ),
        const SizedBox(height: 15),
        _buildPinField(
          controller: _confirmPinController,
          label: 'Confirm New PIN',
          icon: Icons.lock_reset,
          matchController: _newPinController,
        ),
      ],
    );
  }

  Widget _buildActionButtons() {
    if (_isLoading) {
      return const Center(
          child: CircularProgressIndicator(color: Color(0xFFFFDB1D)));
    }

    String buttonText;
    VoidCallback onPressed;
    if (_currentStep == 0) {
      buttonText = 'Send OTP';
      onPressed = _sendOtp;
    } else if (_currentStep == 1) {
      buttonText = 'Verify OTP';
      onPressed = _verifyOtp;
    } else {
      buttonText = 'Reset PIN';
      onPressed = _setNewPin;
    }

    return SizedBox(
      width: double.infinity,
      height: 45,
      child: ElevatedButton(
        onPressed: onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: const Color(0xFFFFDB1D),
          foregroundColor: Colors.black87,
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
          elevation: 1,
        ),
        child: Text(
          buttonText,
          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
      ),
    );
  }

  InputDecoration _buildInputDecoration(
    String label,
    IconData icon,
  ) {
    return InputDecoration(
      labelText: label,
      labelStyle: TextStyle(
        color: Colors.black54,
      ),
      prefixIcon: Icon(icon, color: Colors.black87),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: Colors.yellow.shade700),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: Color(0xFFFFDB1D), width: 1),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: Colors.grey.shade400),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: Colors.red, width: 1),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: Colors.red, width: 1),
      ),
      filled: true,
      fillColor: Colors.white.withOpacity(0.8),
      counterText: '',
      contentPadding: const EdgeInsets.symmetric(horizontal: 15, vertical: 15),
    );
  }

  Widget _buildPinField({
    required TextEditingController controller,
    required String label,
    required IconData icon,
    TextEditingController? matchController,
  }) {
    return TextFormField(
      controller: controller,
      obscureText: true,
      keyboardType: TextInputType.number,
      maxLength: 4,
      inputFormatters: [
        FilteringTextInputFormatter.digitsOnly,
        LengthLimitingTextInputFormatter(4),
      ],
      decoration: _buildInputDecoration(label, icon).copyWith(counterText: ''),
      validator: (value) {
        if (value == null || value.length != 4) {
          return 'PIN must be 4 digits';
        }
        if (matchController != null && value != matchController.text) {
          return 'PINs do not match';
        }
        return null;
      },
    );
  }
}
