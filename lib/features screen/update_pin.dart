import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:visiting_card/SnackbarPro/app_snackbar.dart';
import 'package:visiting_card/pinScreen/encryptionPin.dart';
import 'package:visiting_card/pinScreen/pinReset.dart';
import 'package:visiting_card/profile/profile_screeen.dart';
import 'package:visiting_card/screens/home_screen.dart';

class ChangePinScreen extends StatefulWidget {
  const ChangePinScreen({super.key});

  @override
  _ChangePinScreenState createState() => _ChangePinScreenState();
}

class _ChangePinScreenState extends State<ChangePinScreen>
    with SingleTickerProviderStateMixin {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _currentPinController = TextEditingController();
  final TextEditingController _newPinController = TextEditingController();
  final TextEditingController _confirmPinController = TextEditingController();

  // Create an instance of the PinService
  final PinService _pinService = PinService(); // <--- NEW INSTANCE

  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 800),
      vsync: this,
    );
    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeIn),
    );
    _animationController.forward();
  }

  @override
  void dispose() {
    _currentPinController.dispose();
    _newPinController.dispose();
    _confirmPinController.dispose();
    _animationController.dispose();
    super.dispose();
  }

  void _updatePin() async {
    // <--- ASYNC function
    if (_formKey.currentState!.validate()) {
      final currentPin = _currentPinController.text;
      final newPin = _newPinController.text;

      // PIN update logic: Verify current PIN and update the stored PIN
      try {
        final success = await _pinService.updatePin(
          currentPin: currentPin,
          newPin: newPin,
        );

        if (success) {
          AppSnackBar.show(
            context,
            message: "PIN updated successfully!",
            type: ContentType.success,
          );
          _currentPinController.clear();
          _newPinController.clear();
          _confirmPinController.clear();
        } else {
          AppSnackBar.show(
            context,
            message: "Failed to update PIN. Current PIN is incorrect.",
            type: ContentType.failure,
          );
        }
      } catch (e) {
        AppSnackBar.show(
          context,
          message: "An unexpected error occurred.",
          type: ContentType.failure,
        );
        print("Error updating PIN: $e");
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(children: [
        Container(
          height: double.infinity, // Taki background poori screen par aaye
          decoration: const BoxDecoration(
            image: DecorationImage(
              image: AssetImage('assets/background-bg.jpg'),
              fit: BoxFit.cover,
            ),
          ),
          child: Padding(
            padding: const EdgeInsets.all(12.0),
            child: Center(
              child: FadeTransition(
                opacity: _fadeAnimation,
                child: Card(
                  elevation: 2,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(18),
                  ),
                  child: Container(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(18),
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
                    padding: const EdgeInsets.all(25.0),
                    child: Form(
                      key: _formKey,
                      child: SingleChildScrollView(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const CircleAvatar(
                              radius: 40,
                              backgroundColor: Color(0xFFFFD700),
                              child: Icon(
                                Icons.lock_person_rounded,
                                size: 45,
                                color: Colors.black87,
                              ),
                            ),
                            const SizedBox(height: 20),
                            const Text(
                              'Update Your PIN',
                              style: TextStyle(
                                fontSize: 28,
                                fontWeight: FontWeight.w700,
                                color: Colors.black87,
                                shadows: [
                                  Shadow(
                                    blurRadius: 8.0,
                                    color: Color(0xBE9E9E9E),
                                    offset: Offset(0.1, 0.1),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: 15.0),

                            const SizedBox(height: 15),
                            _buildPinField(
                              controller: _currentPinController,
                              label: 'Current PIN',
                              icon: Icons.vpn_key_rounded,
                            ),
                            const SizedBox(height: 18),
                            _buildPinField(
                              controller: _newPinController,
                              label: 'New PIN',
                              icon: Icons.lock_outline_rounded,
                            ),
                            const SizedBox(height: 18),
                            _buildPinField(
                              controller: _confirmPinController,
                              label: 'Confirm New PIN',
                              icon: Icons.lock_reset_rounded,
                              matchController: _newPinController,
                            ),

                            // New "Forgot PIN" Button
                            const SizedBox(height: 10),
                            Align(
                              alignment: Alignment.centerRight,
                              child: TextButton.icon(
                                onPressed: () {
                                  Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                          builder: (context) =>
                                              ForgotPinFlow()));
                                },
                                icon: const Icon(
                                  Icons.help_outline_rounded,
                                  color: Color(0xFF9C7400),
                                  size: 18,
                                ),
                                label: const Text(
                                  "Forgot PIN?",
                                  style: TextStyle(
                                    color: Color(0xFF9C7400),
                                    fontSize: 13,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                style: TextButton.styleFrom(
                                  padding: EdgeInsets.zero,
                                  minimumSize: const Size(0, 0),
                                  tapTargetSize:
                                      MaterialTapTargetSize.shrinkWrap,
                                  alignment: Alignment.centerRight,
                                  overlayColor:
                                      const Color(0xFFFFE066).withOpacity(0.2),
                                ),
                              ),
                            ),
                            const SizedBox(height: 25),

                            ElevatedButton(
                              onPressed: _updatePin,
                              style: ElevatedButton.styleFrom(
                                backgroundColor: const Color(0xFFFFDB1D),
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 90.0, vertical: 12.0),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                elevation: 1,
                              ),
                              child: const Text(
                                'Update PIN',
                                style: TextStyle(
                                  fontSize: 15,
                                  fontWeight: FontWeight.w700,
                                  color: Colors.black87,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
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
                Navigator.pushAndRemoveUntil(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const HomeScreen(initialIndex: 4),
                  ),
                      (route) => false, // Ye pichli saari screens memory se hata dega taaki app heavy na ho
                );
              },
            ),
          ),
        ),
      ]),
    );
  }

  // Reusable widget for PIN input field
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
      decoration: InputDecoration(
        labelText: label,
        labelStyle: TextStyle(color: Colors.black54),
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
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 15, vertical: 10),
      ),
      validator: (value) {
        if (value == null || value.isEmpty) {
          return 'Please enter $label';
        }
        if (value.length != 4) {
          return 'PIN must be 4 digits';
        }
        if (matchController != null && value != matchController.text) {
          return 'New PINs do not match';
        }
        return null;
      },
    );
  }
}
