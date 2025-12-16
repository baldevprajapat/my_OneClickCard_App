import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:visiting_card/pinScreen/encryptionPin.dart';
import 'package:visiting_card/pinScreen/optService.dart';
import 'package:visiting_card/screens/home_screen.dart';

class ForgotPinFlow extends StatefulWidget {
 // final Function(Locale) onChangeLanguage;

  const ForgotPinFlow({super.key});

  @override
  State<ForgotPinFlow> createState() => _ForgotPinFlowState();
}

class _ForgotPinFlowState extends State<ForgotPinFlow> {
  // Services
  final PinService _pinService = PinService();
  final OtpService _otpService = OtpService();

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

  @override
  void dispose() {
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
      _message = 'Verifying number...';
    });

    SharedPreferences prefs = await SharedPreferences.getInstance();
    String? registeredNumber = prefs.getString('registered_number');
    String enteredNumber = _mobileController.text;

    // ✅ Check if entered number matches saved one
    if (registeredNumber == null || enteredNumber != registeredNumber) {
      setState(() {
        _isLoading = false;
        _message = 'Invalid number. Please enter your registered mobile number.';
      });
      return;
    }

    // If valid, simulate sending OTP
    final success = await _otpService.sendOtp(enteredNumber);

    setState(() {
      _isLoading = false;
      if (success) {
        _currentStep = 1;
        _message = 'OTP sent successfully (Demo OTP: 123456)';
      } else {
        _message = 'Failed to send OTP. Try again.';
      }
    });
  }

  // Step 1: Verify OTP
  Future<void> _verifyOtp() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _isLoading = true;
      _message = 'Verifying OTP...';
    });

    final mobileNumber = _mobileController.text;
    final otp = _otpController.text;
    final success = await _otpService.verifyOtp(mobileNumber, otp);

    setState(() {
      _isLoading = false;
    });

    if (success) {
      setState(() {
        _currentStep = 2; // New PIN स्टेप पर जाएँ
        _message = 'OTP Verified. Now set your new PIN.';
      });
    } else {
      setState(() {
        _message = 'Invalid OTP. Please try again.';
      });
    }
  }

  // --- Step 2: Set New PIN ---
  Future<void> _setNewPin() async {
    if (!_formKey.currentState!.validate()) return;

    final newPin = _newPinController.text;
    final confirmPin = _confirmPinController.text;

    if (newPin != confirmPin) {
      setState(() {
        _message = 'New PIN and Confirm PIN do not match.';
      });
      return;
    }

    setState(() {
      _isLoading = true;
      _message = 'Setting new PIN...';
    });

    // PIN सर्विस का उपयोग करके PIN को सीधे ओवरराइट करें (Reset)
    await _pinService.savePin(newPin);

    setState(() {
      _isLoading = false;
    });

    // Define message and color for SnackBar
    final String message = 'PIN reset successfully!';
    final Color color = Colors.green;

    // Success message and navigate back
    // ignore: use_build_context_synchronously
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            Icon(Icons.check_circle_outline_rounded, color: Colors.white),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                message,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
        backgroundColor: color.withOpacity(0.9),
        elevation: 1,
        behavior: SnackBarBehavior.floating,
        margin: const EdgeInsets.symmetric(horizontal: 15, vertical: 10),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(10),
        ),
        duration: const Duration(seconds: 1),
      ),
    );
    // pin reset hote hi navigate karni hain screen
    // Wait for the SnackBar to be visible before navigating
    await Future.delayed(const Duration(seconds: 2));
    // ignore: use_build_context_synchronously
    if (!context.mounted) return;
    Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute(builder: (context) => HomeScreen()),
        (Route<dynamic> route) => false);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // appbar code
      // appBar: AppBar(
      //   flexibleSpace: Image.asset(
      //   'assets/background-bg.jpg', // Replace with your image path
      //   fit: BoxFit.cover,
      // ),
      //   title: const Text('Forgot PIN'),
      //   backgroundColor: const Color(0xFFFFDB1D),
      //   foregroundColor: Colors.black87,
      //   elevation: 0,
      // ),
      body: Container(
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
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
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
                        Text(_message, style: TextStyle(color: _message.contains('Success') ? Colors.green[700] : Colors.red, fontWeight: FontWeight.bold)),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildHeader() {
    String title = '';
    String subtitle = '';
    IconData icon;
    switch(_currentStep) {
      case 0:
        title = 'Reset From Mobile';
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
        Text(title, style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
        const SizedBox(height: 5),
        Text(subtitle, textAlign: TextAlign.center, style: TextStyle(color: Colors.grey[600])),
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
      inputFormatters: [FilteringTextInputFormatter.digitsOnly, LengthLimitingTextInputFormatter(10)],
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
    return TextFormField(
      controller: _otpController,
      keyboardType: TextInputType.number,
      textAlign: TextAlign.start,
      inputFormatters: [FilteringTextInputFormatter.digitsOnly, LengthLimitingTextInputFormatter(6)],
      decoration: _buildInputDecoration('6-Digit OTP', Icons.sms_rounded).copyWith(
        contentPadding: const EdgeInsets.symmetric(vertical: 10, horizontal: 12),
      ),
      validator: (value) {
        if (value == null || value.length != 6) {
          return 'Please enter the 6-digit OTP';
        }
        return null;
      },
      style: const TextStyle(fontSize: 20, letterSpacing: 8),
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
      return const Center(child: CircularProgressIndicator(color: Color(0xFFFFDB1D)));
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
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
          elevation: 1,
        ),
        child: Text(
          buttonText,
          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
      ),
    );
  }

  InputDecoration _buildInputDecoration(String label, IconData icon, ) {
    return InputDecoration(
      labelText: label,
      labelStyle: TextStyle(color: Colors.black54,),
      prefixIcon: Icon(icon, color: Colors.black87),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: Colors.yellow.shade700),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color:  Color(0xFFFFDB1D), width: 1),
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
